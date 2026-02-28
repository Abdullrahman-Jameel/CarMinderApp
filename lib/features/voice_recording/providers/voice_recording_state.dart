import 'package:equatable/equatable.dart';

enum VoiceStatus { idle, listening, processing, success, error }

class VoiceRecordingState extends Equatable {
  final VoiceStatus status;
  final String recognizedText;
  final Map<String, dynamic>? parsedData;
  final String? errorMessage;

  const VoiceRecordingState({
    this.status = VoiceStatus.idle,
    this.recognizedText = '',
    this.parsedData,
    this.errorMessage,
  });

  VoiceRecordingState copyWith({
    VoiceStatus? status,
    String? recognizedText,
    Map<String, dynamic>? parsedData,
    String? errorMessage,
  }) {
    return VoiceRecordingState(
      status: status ?? this.status,
      recognizedText: recognizedText ?? this.recognizedText,
      parsedData: parsedData ?? this.parsedData,
      errorMessage: errorMessage, // Error should clear if not provided (or explicit null)
    );
  }

  @override
  List<Object?> get props => [status, recognizedText, parsedData, errorMessage];
}
