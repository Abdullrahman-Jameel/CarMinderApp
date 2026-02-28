import 'dart:convert';

import 'package:google_generative_ai/google_generative_ai.dart';

/// Service for parsing voice transcriptions into structured service data.
/// Uses Google Generative AI (Gemini) FREE TIER.
/// Get API key from: https://aistudio.google.com/apikey
class AIParsingService {
  static final AIParsingService _instance = AIParsingService._internal();

  factory AIParsingService() {
    return _instance;
  }

  AIParsingService._internal();

  late GenerativeModel _model;
  bool _isInitialized = false;

  // FREE TIER SETTINGS
  static const String _freeModelName = 'gemini-2.5-flash';
  static const int _maxRetries = 3;
  static const int _baseDelayMs = 2000;

  static const String _schema = '''
{
  "serviceType": "string",
  "serviceDate": "yyyy-MM-dd",
  "mileage": 120500,
  "parts": 150.0,
  "labour": 50.0,
  "total": 200.0,
  "description": "Changed oil and filter",
  "notes": "optional string or null"
}
''';

  /// Initialize with your Google API key from AI Studio (FREE TIER).
  Future<void> initialize(String apiKey) async {
    try {
      _model = GenerativeModel(
        model: _freeModelName,
        apiKey: apiKey,
        generationConfig: GenerationConfig(
          temperature: 0.3,
          topK: 40,
          topP: 0.95,
          maxOutputTokens: 1024,
        ),
        safetySettings: [
          SafetySetting(HarmCategory.harassment, HarmBlockThreshold.high),
          SafetySetting(HarmCategory.hateSpeech, HarmBlockThreshold.high),
        ],
      );
      _isInitialized = true;
      print('AI Service initialized with $_freeModelName');
    } catch (e) {
      print('Error initializing AI service: $e');
      rethrow;
    }
  }

  /// Parse voice transcription into structured service data.
  ///
  /// Output schema:
  /// - serviceType (String)
  /// - serviceDate (yyyy-MM-dd String)
  /// - mileage (int? nullable)
  /// - parts (double? nullable)
  /// - labour (double? nullable)
  /// - total (double? nullable)
  /// - description (String)
  /// - notes (String? nullable)
  Future<Map<String, dynamic>> parseVoiceInput(String voiceText) async {
    if (!_isInitialized) {
      throw Exception('AI Service not initialized. Call initialize() first.');
    }

    try {
      final today = _toIsoDate(DateTime.now());
      final prompt = '''
You are a car maintenance extraction engine.
SYSTEM INSTRUCTION: Return ONLY valid JSON matching this schema.
Today is $today (local date).

Schema:
$_schema

Rules:
- serviceType must be a string.
- serviceDate must be yyyy-MM-dd.
- Resolve relative dates like "today", "yesterday", "last Friday" using $today.
- mileage/parts/labour/total should be null when not mentioned.
- description should be a short summary of the service.
- notes should be null unless there are extra details.
- Return JSON only. No markdown, no commentary, no code fences.

Example input:
"Changed oil and filter at 120,500 km, parts 150, labour 50, total 200, yesterday"
Example output:
{"serviceType":"Oil Change","serviceDate":"$today","mileage":120500,"parts":150.0,"labour":50.0,"total":200.0,"description":"Changed oil and filter","notes":null}

Now parse:
"$voiceText"
''';

      final response = await _model.generateContent([Content.text(prompt)]);
      final rawText = response.text ?? '';

      final firstTry = _tryParseStructuredJson(rawText, voiceText);
      if (firstTry != null) {
        return firstTry;
      }

      // Retry once with a minimal "Fix JSON" prompt.
      final fixPrompt = '''
Fix this into valid JSON only.
Return ONLY valid JSON matching this schema:
$_schema

Text to fix:
$rawText
''';
      final fixedResponse =
          await _model.generateContent([Content.text(fixPrompt)]);
      final fixedText = fixedResponse.text ?? '';

      final secondTry = _tryParseStructuredJson(fixedText, voiceText);
      if (secondTry != null) {
        return secondTry;
      }

      return _failureResult(
        'Could not understand the voice note. Please edit manually.',
        voiceText,
      );
    } catch (e) {
      print('Error parsing voice input: $e');
      return _failureResult(
        'Could not parse service details right now. Please try again.',
        voiceText,
      );
    }
  }

  /// Identify car from voice with rate limit handling.
  Future<String?> identifyCarFromVoice(
    String voiceText,
    List<String> availableCars,
  ) async {
    if (!_isInitialized) {
      throw Exception('AI Service not initialized');
    }

    return await _retryWithBackoff(() async {
      final prompt = '''
Voice input: "$voiceText"
Available cars: ${availableCars.join(', ')}

Which car is mentioned? Return ONLY the exact car name from the list, or empty string.
No explanation, just the name.
''';

      final response = await _model.generateContent([Content.text(prompt)]);
      return response.text?.trim();
    });
  }

  /// Retry logic with exponential backoff for FREE TIER rate limits.
  Future<T> _retryWithBackoff<T>(Future<T> Function() operation) async {
    int attempt = 0;

    while (attempt < _maxRetries) {
      try {
        return await operation();
      } catch (e) {
        attempt++;

        final isRateLimitError = e.toString().contains('429') ||
            e.toString().contains('RESOURCE_EXHAUSTED') ||
            e.toString().contains('quota') ||
            e.toString().contains('503');

        if (isRateLimitError && attempt < _maxRetries) {
          final delayMs = _baseDelayMs * (1 << (attempt - 1));
          print(
              'Rate limit hit. Retrying in ${delayMs}ms... (Attempt $attempt/$_maxRetries)');
          await Future.delayed(Duration(milliseconds: delayMs));
        } else {
          print('Error after $attempt attempts: $e');
          rethrow;
        }
      }
    }

    throw Exception('Max retries ($attempt) exceeded');
  }

  String _extractJson(String text) {
    final cleaned = text.replaceAll('```json', '').replaceAll('```', '').trim();
    final jsonRegex = RegExp(r'\{[\s\S]*\}');
    final match = jsonRegex.firstMatch(cleaned);
    return match?.group(0) ?? '';
  }

  Map<String, dynamic>? _tryParseStructuredJson(
    String rawText,
    String fallbackDescription,
  ) {
    final jsonStr = _extractJson(rawText);
    if (jsonStr.isEmpty) {
      return null;
    }

    try {
      final parsed = jsonDecode(jsonStr) as Map<String, dynamic>;
      return _normalizeParsedData(parsed, fallbackDescription);
    } catch (e) {
      print('JSON parsing error: $e');
      return null;
    }
  }

  Map<String, dynamic> _normalizeParsedData(
    Map<String, dynamic> parsed,
    String fallbackDescription,
  ) {
    final serviceTypeRaw = parsed['serviceType']?.toString().trim();
    final serviceType = (serviceTypeRaw == null || serviceTypeRaw.isEmpty)
        ? 'General Service'
        : serviceTypeRaw;

    final serviceDate = _normalizeDate(parsed['serviceDate'] ?? parsed['date']);
    final mileage = _toNullableInt(parsed['mileage']);
    final parts = _toNullableDouble(parsed['parts'] ?? parsed['partsCost']);
    final labour =
        _toNullableDouble(parsed['labour'] ?? parsed['labourCost']);
    final parsedTotal = _toNullableDouble(parsed['total'] ?? parsed['totalCost']);
    final total = parsedTotal ??
        ((parts ?? 0) + (labour ?? 0) > 0 ? (parts ?? 0) + (labour ?? 0) : null);

    final descriptionRaw = parsed['description']?.toString().trim();
    final description = (descriptionRaw == null || descriptionRaw.isEmpty)
        ? fallbackDescription
        : descriptionRaw;

    final notesRaw = parsed['notes']?.toString().trim();
    final notes = (notesRaw == null || notesRaw.isEmpty) ? null : notesRaw;

    return {
      'serviceType': serviceType,
      'serviceDate': serviceDate,
      'mileage': mileage,
      'parts': parts,
      'labour': labour,
      'total': total,
      'description': description,
      'notes': notes,
    };
  }

  Map<String, dynamic> _failureResult(String message, String voiceText) {
    return {
      'serviceType': 'General Service',
      'serviceDate': _toIsoDate(DateTime.now()),
      'mileage': null,
      'parts': null,
      'labour': null,
      'total': null,
      'description':
          voiceText.trim().isEmpty ? 'Voice service entry' : voiceText.trim(),
      'notes': message,
    };
  }

  String _normalizeDate(dynamic rawDate) {
    if (rawDate == null) {
      return _toIsoDate(DateTime.now());
    }

    final raw = rawDate.toString().trim();
    if (raw.isEmpty) {
      return _toIsoDate(DateTime.now());
    }

    final lower = raw.toLowerCase();
    if (lower == 'today') {
      return _toIsoDate(DateTime.now());
    }
    if (lower == 'yesterday') {
      return _toIsoDate(DateTime.now().subtract(const Duration(days: 1)));
    }

    try {
      return _toIsoDate(DateTime.parse(raw));
    } catch (_) {
      return _toIsoDate(DateTime.now());
    }
  }

  String _toIsoDate(DateTime date) {
    final local = date.toLocal();
    final y = local.year.toString().padLeft(4, '0');
    final m = local.month.toString().padLeft(2, '0');
    final d = local.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  int? _toNullableInt(dynamic value) {
    if (value == null) {
      return null;
    }
    if (value is int) {
      return value;
    }
    if (value is double) {
      return value.round();
    }

    final cleaned = value.toString().replaceAll(RegExp(r'[^0-9\-]'), '');
    if (cleaned.isEmpty) {
      return null;
    }
    return int.tryParse(cleaned);
  }

  double? _toNullableDouble(dynamic value) {
    if (value == null) {
      return null;
    }
    if (value is double) {
      return value;
    }
    if (value is int) {
      return value.toDouble();
    }

    final cleaned = value
        .toString()
        .replaceAll(',', '')
        .replaceAll(RegExp(r'[^0-9.\-]'), '');
    if (cleaned.isEmpty) {
      return null;
    }
    return double.tryParse(cleaned);
  }

  bool get isInitialized => _isInitialized;

  String get modelName => _freeModelName;
}
