# Voice AI Integration - Complete Guide

## 🎤 What You Built

A feature that lets users record voice notes like:
> *"Today I changed the oil at 100,000 km for my Camry"*

And the app automatically:
1. **Converts speech to text** using `speech_to_text`
2. **Parses it with AI** using Google Generative AI
3. **Extracts structured data** (service type, mileage, cost, etc.)
4. **Saves to database** automatically

---

## 🏗️ Architecture

```
┌─────────────┐
│  User speaks│
└──────┬──────┘
       │
       ▼
┌────────────────────────────────────┐
│ VoiceRecordingScreen               │
│ (UI for recording)                 │
└──────┬─────────────────────────────┘
       │
       ▼ (start listening)
┌────────────────────────────────────┐
│ VoiceService                       │
│ (speech_to_text package)           │
│ Converts speech → text             │
└──────┬─────────────────────────────┘
       │ (text transcription)
       ▼
┌────────────────────────────────────┐
│ AIParsingService                   │
│ (Google Generative AI - Gemini)    │
│ Sends: "Changed oil at 100k km"    │
│ Returns: {serviceType, mileage...} │
└──────┬─────────────────────────────┘
       │ (structured data)
       ▼
┌────────────────────────────────────┐
│ Service Repository / Database      │
│ Saves to SQLite                    │
└────────────────────────────────────┘
```

---

## 📱 Step-by-Step How It Works

### 1. User Taps Microphone
**File**: `lib/features/voice_recording/presentation/voice_recording_screen.dart`

```dart
Future<void> _startListening() async {
  final voiceService = ref.read(voiceServiceProvider);
  
  await voiceService.startListening(
    onResult: (result) {
      setState(() {
        _recognizedText = result;  // Shows live transcription
      });
    },
  );
}
```

### 2. Audio Recorded → Text
**File**: `lib/core/services/voice_service.dart`

Uses `speech_to_text` package:
```dart
_speechToText.listen(
  onResult: (result) {
    _recognizedText = result.recognizedWords;  // "Changed oil..."
  },
);
```

### 3. AI Parses the Text
**File**: `lib/core/services/ai_parsing_service.dart`

Sends to Google Gemini:
```dart
Future<Map<String, dynamic>> parseVoiceInput(String voiceText) async {
  const prompt = '''
    Parse: "$voiceText"
    
    Extract:
    - serviceType (Oil Change, Tire Rotation, etc.)
    - mileage (if mentioned)
    - carModel (if mentioned)
    - partsCost, labourCost (if mentioned)
    - date (if mentioned, else today)
    - notes
    
    Return JSON...
  ''';
  
  final response = await _model.generateContent([Content.text(prompt)]);
  return parseJson(response.text);
}
```

### 4. Display & Save Results
**File**: `lib/features/voice_recording/presentation/voice_recording_screen.dart`

Show parsed data to user, let them review:
```dart
// Show dialog with parsed data
// User taps "Save Service"
// Calls: ref.read(addServiceProvider(parsedService))
// Saved to database automatically via Riverpod
```

---

## 🔑 Setting Up the AI

### Get Google API Key

1. **Go to**: https://aistudio.google.com/app/apikey
2. **Click**: "Create API key"
3. **Copy** the key
4. **Paste** into your app:

**File**: `lib/main.dart`
```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Add this line:
  await AIParsingService().initialize('YOUR_API_KEY_HERE');
  
  runApp(const ProviderScope(child: MyApp()));
}
```

### ⚠️ Security Note

**NEVER commit your API key to GitHub!**

Instead, use environment variables:

```bash
# Create .env file (add to .gitignore)
GOOGLE_API_KEY=sk-1234567890...
```

Then load in code:
```dart
import 'package:flutter_dotenv/flutter_dotenv.dart';

await AIParsingService().initialize(dotenv.env['GOOGLE_API_KEY']!);
```

---

## 📝 How to Extend/Modify

### Change AI Parsing Logic

Edit **`lib/core/services/ai_parsing_service.dart`**:

```dart
// Change the prompt to extract different fields
const prompt = '''
  Parse: "$voiceText"
  
  ALSO extract:
  - warranty information
  - mechanic name
  - replacement parts
  
  Return JSON...
''';
```

### Add Multiple AI Providers

Instead of just Gemini, add Claude or OpenAI:

```dart
// Create new file: lib/core/services/ai_claude_service.dart
class ClaudeAIService extends AIParsingService {
  Future<Map<String, dynamic>> parseVoiceInput(String voiceText) async {
    // Use Claude API instead of Gemini
  }
}

// In providers, let user choose:
final aiProviderSelection = StateProvider<String>((ref) => 'gemini');

// Switch between them
final aiService = ref.watch(aiProviderSelection).when(
  data: (provider) => provider == 'gemini' 
    ? AIParsingService()
    : ClaudeAIService(),
);
```

### Improve Voice Recognition

Add acoustic model for car-specific terms:

```dart
// In VoiceService
_speechToText.listen(
  onResult: (result) {
    // Add post-processing
    final text = result.recognizedWords;
    final enhanced = _enhanceCarTerms(text);
    // "oil chenge" → "oil change"
  },
);

String _enhanceCarTerms(String text) {
  return text
    .replaceAll(RegExp('chenge'), 'change')
    .replaceAll(RegExp('brakes'), 'breaks')
    .replaceAll(RegExp('tiers'), 'tires');
}
```

### Add Cost Estimation

Let AI estimate costs:

```dart
// In AIParsingService, add to prompt:
const prompt = '''
  ...
  Also estimate cost:
  - If "oil change" and user didn't mention cost, suggest $50-100
  - If "tire replacement" and user didn't mention, suggest $400-800
  
  Return both actual and estimated costs
''';
```

---

## 🧪 Testing the Voice Feature

### Test Without Microphone (Simulation)

In `lib/features/voice_recording/presentation/voice_recording_screen.dart`:

```dart
// Add test mode
Future<void> _testVoiceSimulation() async {
  // Simulate user speaking
  _recognizedText = 'I changed the oil at 150000 km for my Toyota Camry';
  
  // Directly call parsing
  _parseVoiceInput();
}
```

### Test AI Parsing

```dart
void testAIParsing() async {
  final aiService = AIParsingService();
  await aiService.initialize('YOUR_API_KEY');
  
  final result = await aiService.parseVoiceInput(
    'Changed oil at 100000 km for Camry'
  );
  
  print(result);  // Should show parsed data
  assert(result['serviceType'] == 'Oil Change');
  assert(result['mileage'] == 100000);
}
```

### Test Voice on Different Devices

| Device | How to Test |
|--------|------------|
| Android Emulator | Settings → Accessibility → Microphone simulator |
| iOS Simulator | Cannot test (no mic) |
| Physical Phone | Real microphone works automatically |

---

## 🔧 Troubleshooting

### "AI response is null"

**Cause**: API key invalid or network issue

```dart
try {
  final response = await _model.generateContent([...]);
  debugPrint('Response: ${response.text}');
} catch (e) {
  debugPrint('API Error: $e');  // Check console
}
```

### "Speech recognition not working"

**Cause**: Microphone not initialized or permission denied

```dart
// In initState:
final hasPermission = await VoiceService().requestMicrophonePermission();
if (!hasPermission) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('Microphone permission denied')),
  );
}
```

### "Can't parse voice into service"

**Better prompt design**:

```dart
// Bad prompt
"Extract service info"

// Good prompt
'''
From this voice note: "$voiceText"

ONLY extract these fields:
1. Service Type: Must be one of [Oil Change, Tire Rotation, Battery, ...]
2. Mileage: Integer number only
3. Cost: Only if explicitly mentioned, else 0
4. Date: ISO format (YYYY-MM-DD), or today

Return ONLY valid JSON, no extra text.
'''
```

---

## 📊 Example Voice Inputs & Parsing

| Voice Input | Parsed Output |
|------------|---------------|
| "Oil change at 50k" | `{serviceType: "Oil Change", mileage: 50000, cost: 0}` |
| "Replaced tires, cost me $400" | `{serviceType: "Tire Replacement", cost: 400}` |
| "Battery died, replaced today" | `{serviceType: "Battery", date: "2024-01-19"}` |
| "Got it inspected for insurance" | `{serviceType: "Inspection", notes: "For insurance"}` |

---

## 🚀 Advanced: Real-time Dashboard

Show user a dashboard of what AI understood:

```dart
// After parsing, show:
┌─────────────────────────────────┐
│ ✓ Service Type: Oil Change      │
│ ✓ Mileage: 100,000 km           │
│ ✓ Cost: $85.00                  │
│ ✓ Date: Today                   │
│                                 │
│ [Edit] [Save]                  │
└─────────────────────────────────┘
```

---

## 🎓 Learning More

- **Speech-to-Text**: https://pub.dev/packages/speech_to_text
- **Google Generative AI**: https://ai.google.dev
- **Prompt Engineering**: https://platform.openai.com/docs/guides/prompt-engineering
- **AI Concepts**: https://www.ibm.com/cloud/learn/natural-language-processing

---

## 💡 Fun Ideas to Build On This

1. **Voice Reports**: "Summarize my services this month"
2. **Voice Alerts**: "I'm getting low on oil"
3. **Multi-language**: Recognize Spanish, Chinese, etc.
4. **Voice Reminders**: "Remind me about oil change in 5000 km"
5. **Mechanic Integration**: Send voice notes to mechanic

---

**Now you're a voice AI expert!** 🎉
