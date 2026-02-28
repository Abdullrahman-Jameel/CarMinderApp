import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:carminder/core/services/voice_service.dart';
import 'package:carminder/core/services/ai_parsing_service.dart';

// VoiceService singleton provider
final voiceServiceProvider = Provider<VoiceService>((ref) {
  return VoiceService();
});

// AIParsingService singleton provider
final aiParsingServiceProvider = Provider<AIParsingService>((ref) {
  return AIParsingService();
});
