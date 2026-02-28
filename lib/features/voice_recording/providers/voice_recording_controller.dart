import 'package:carminder/core/providers/services_providers.dart';
import 'package:carminder/core/services/ai_parsing_service.dart';
import 'package:carminder/core/services/voice_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'voice_recording_state.dart';

final voiceRecordingControllerProvider =
    StateNotifierProvider.autoDispose<VoiceRecordingController,
        VoiceRecordingState>((ref) {
  return VoiceRecordingController(
    ref.watch(voiceServiceProvider),
    ref.watch(aiParsingServiceProvider),
  );
});

class VoiceRecordingController extends StateNotifier<VoiceRecordingState> {
  final VoiceService _voiceService;
  final AIParsingService _aiService;

  int _sessionId = 0;
  bool _hasTriggeredProcessing = false;
  String _latestTranscript = '';

  VoiceRecordingController(this._voiceService, this._aiService)
      : super(const VoiceRecordingState());

  @override
  void dispose() {
    _stopAndCancel();
    super.dispose();
  }

  void _stopAndCancel() {
    _sessionId++;
    _hasTriggeredProcessing = false;
    _latestTranscript = '';
    _voiceService.cancel();
    // In a real production app, we would also cancel the AI request via CancelToken
  }

  Future<void> toggleRecording() async {
    if (state.status == VoiceStatus.listening) {
      await _stopListening();
    } else if (state.status == VoiceStatus.idle ||
        state.status == VoiceStatus.error ||
        state.status == VoiceStatus.success) {
      await _startListening();
    }
  }

  Future<void> _startListening() async {
    print('Controller: Starting listening...');
    _sessionId++;
    _hasTriggeredProcessing = false;
    _latestTranscript = '';
    final currentSessionId = _sessionId;

    state = const VoiceRecordingState(status: VoiceStatus.listening);

    final hasPermission = await _voiceService.requestMicrophonePermission();
    if (!hasPermission) {
      print('Controller: Permission denied');
      if (mounted) {
        state = state.copyWith(
          status: VoiceStatus.error,
          errorMessage: 'Microphone permission denied',
        );
      }
      return;
    }

    await _voiceService.startListening(
      onResult: (text) {
        if (!mounted || currentSessionId != _sessionId) {
          return;
        }

        print('Controller: Got text: "$text"');
        _latestTranscript = text;
        state = state.copyWith(recognizedText: text);
      },
      onComplete: () {
        if (!mounted || currentSessionId != _sessionId) {
          return;
        }

        print('Controller: Voice service complete, finalizing...');
        _finalizeAndProcess(currentSessionId);
      },
    );
  }

  Future<void> _stopListening() async {
    print('Controller: Stopping listening manually...');
    final currentSessionId = _sessionId;

    await _voiceService.stopListening(onComplete: () {
      if (!mounted || currentSessionId != _sessionId) {
        return;
      }

      _finalizeAndProcess(currentSessionId);
    });

    // Fallback in case platform callback is delayed/missed.
    await _finalizeAndProcess(currentSessionId);
  }

  Future<void> _finalizeAndProcess(int sessionId) async {
    if (!mounted || sessionId != _sessionId || _hasTriggeredProcessing) {
      return;
    }
    _hasTriggeredProcessing = true;

    // Allow speech_to_text to flush the final words before processing.
    await Future.delayed(const Duration(milliseconds: 250));

    final finalizedText = _resolveFinalTranscript();
    if (!mounted || sessionId != _sessionId) {
      return;
    }

    state = state.copyWith(
      status: VoiceStatus.processing,
      recognizedText: finalizedText,
    );

    await _processVoiceInput(finalizedText);
  }

  String _resolveFinalTranscript() {
    final serviceText = _voiceService.recognizedText.trim();
    if (serviceText.isNotEmpty) {
      return serviceText;
    }

    final cachedText = _latestTranscript.trim();
    if (cachedText.isNotEmpty) {
      return cachedText;
    }

    return state.recognizedText.trim();
  }

  Future<void> _processVoiceInput(String text) async {
    print('Controller: Processing input...');
    if (!mounted) return;

    print('Controller: Text to process: "$text"');

    // Don't send empty/noise-only input to Gemini.
    if (text.isEmpty || text.length < 3) {
      print('Controller: Text too short or empty');
      state = state.copyWith(
        status: VoiceStatus.error,
        errorMessage: 'No speech detected. Please speak clearly.',
      );
      return;
    }

    try {
      final parsedData = await _aiService.parseVoiceInput(text).timeout(
        const Duration(seconds: 15),
        onTimeout: () => throw Exception('AI request timed out'),
      );

      if (mounted) {
        state = state.copyWith(
          status: VoiceStatus.success,
          parsedData: parsedData,
        );
      }
    } catch (e) {
      if (mounted) {
        state = state.copyWith(
          status: VoiceStatus.error,
          errorMessage: 'Failed to process: $e',
        );
      }
    }
  }

  void reset() {
    if (mounted) {
      _stopAndCancel();
      state = const VoiceRecordingState(status: VoiceStatus.idle);
    }
  }
}
