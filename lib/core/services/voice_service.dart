import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:permission_handler/permission_handler.dart';

class VoiceService {
  static final VoiceService _instance = VoiceService._internal();

  factory VoiceService() {
    return _instance;
  }

  VoiceService._internal();

  stt.SpeechToText? _speechToText;
  bool _isListening = false;
  String _recognizedText = '';
  bool _isInitialized = false;
  Function()? _onCompleteCallback;

  Future<bool> initialize() async {
    // Skip initialization on Windows/Linux/macOS (desktop platforms don't have proper speech_to_text support)
    if (defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.linux ||
        defaultTargetPlatform == TargetPlatform.macOS) {
      print('Voice service: Skipping initialization on desktop platform');
      _isInitialized = false; // Explicitly false for desktop
      return false;
    }

    _speechToText = stt.SpeechToText();
    try {
      bool available = await _speechToText!.initialize(
        onError: (error) => print('Error: $error'),
        onStatus: (status) {
          print('Status: $status');
          if ((status == 'done' || status == 'notListening') && _isListening) {
            _isListening = false;
            final completion = _onCompleteCallback;
            _onCompleteCallback = null;
            completion?.call();
          }
        },
      );
      _isInitialized = available;
      return available;
    } catch (e) {
      print('Error initializing speech to text: $e');
      _isInitialized = false;
      return false;
    }
  }

  Future<bool> requestMicrophonePermission() async {
    // On desktop, we might not need runtime permission or cannot request it this way
    if (defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.linux ||
        defaultTargetPlatform == TargetPlatform.macOS) {
          return true; // Assume true for testing/dev, or return false if we want to block it.
    }
    final status = await Permission.microphone.request();
    return status.isGranted;
  }

  bool get isListening => _isListening;
  String get recognizedText => _recognizedText;

  Future<void> startListening({
    required Function(String) onResult,
    required Function() onComplete,
  }) async {
    if (!_isInitialized || _speechToText == null) {
      print('Voice service not initialized for this platform');
      // Mock behavior for testing on Windows
      if (defaultTargetPlatform == TargetPlatform.windows) {
         _onCompleteCallback = onComplete;
         _simulateRecording(onResult, onComplete);
      }
      return;
    }

    if (!_isListening && _speechToText!.isAvailable) {
      _isListening = true;
      _recognizedText = '';
      _onCompleteCallback = onComplete;

      await _speechToText!.listen(
        onResult: (result) {
          _recognizedText = result.recognizedWords;
          onResult(_recognizedText);
        },
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 3),
        onSoundLevelChange: (level) {
          // You can use this for visualizing sound level
        },
        listenOptions: stt.SpeechListenOptions(
          partialResults: true,
          cancelOnError: true,
          listenMode: stt.ListenMode.dictation,
        ),
      );
    }
  }

  Future<void> stopListening({required Function() onComplete}) async {
    if (_isListening) {
      _isListening = false;
      if (_speechToText != null && _isInitialized) {
        await _speechToText!.stop();
      }
      _onCompleteCallback = null;
      onComplete();
    }
  }

  void cancel() {
    _isListening = false;
    _onCompleteCallback = null;
    if (_speechToText != null && _isInitialized) {
      _speechToText!.cancel();
    }
  }

  // Helper to test UI on Windows without real voice
  void _simulateRecording(Function(String) onResult, Function() onComplete) async {
    _isListening = true;
    print('Simulating recording on Windows...');
    
    final phrases = [
      "I", "I changed", "I changed the", "I changed the oil", 
      "I changed the oil for", "I changed the oil for 50", 
      "I changed the oil for 50 dollars"
    ];

    for (var phrase in phrases) {
      if (!_isListening) return;
      await Future.delayed(const Duration(milliseconds: 500));
      if (!_isListening) return;
      onResult(phrase);
    }
    
    await Future.delayed(const Duration(seconds: 1));
    _isListening = false;
    onComplete();
  }
}
