import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:carminder/core/constants/app_colors.dart';
import 'package:carminder/core/constants/app_strings.dart';
import 'package:carminder/database/database.dart' as db;
import 'package:carminder/features/home/providers/car_providers.dart';
import 'package:carminder/features/home/providers/service_providers.dart';
import '../providers/voice_recording_state.dart';
import '../providers/voice_recording_controller.dart';

class VoiceRecordingScreen extends ConsumerStatefulWidget {
  const VoiceRecordingScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<VoiceRecordingScreen> createState() =>
      _VoiceRecordingScreenState();
}

class _VoiceRecordingScreenState extends ConsumerState<VoiceRecordingScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _setupAnimation();
    
    // Auto-start listening when screen opens
    // Using Future.microtask to ensure provider is ready
    Future.microtask(() {
      ref.read(voiceRecordingControllerProvider.notifier).toggleRecording();
    });
  }

  void _setupAnimation() {
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Watch the full state object
    final voiceState = ref.watch(voiceRecordingControllerProvider);
    
    // React to state changes (Side Effects)
    ref.listen<VoiceRecordingState>(voiceRecordingControllerProvider, (previous, next) {
      // 1. Handle Animation
      if (next.status == VoiceStatus.listening) {
        if (!_pulseController.isAnimating) _pulseController.repeat(reverse: true);
      } else {
        if (_pulseController.isAnimating) _pulseController.stop();
      }

      // 2. Handle Success (Show Sheet)
      if (next.status == VoiceStatus.success && next.parsedData != null) {
        _showConfirmationSheet(next.parsedData!);
      }

      // 3. Handle Errors
      if (next.status == VoiceStatus.error && next.errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.errorMessage!),
            backgroundColor: AppColors.error,
          ),
        );
      }
    });

    final isListening = voiceState.status == VoiceStatus.listening;
    final isProcessing = voiceState.status == VoiceStatus.processing;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Voice Assistant'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () {
            // Controller will auto-dispose/cancel due to autoDispose provider
            if (context.canPop()) {
              context.pop();
            }
          },
        ),
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Spacer(),
          // Animated Microphone
          ScaleTransition(
            scale: isListening ? _pulseAnimation : const AlwaysStoppedAnimation(1.0),
            child: Container(
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isListening ? Colors.red.shade100 : Colors.blue.shade50,
              ),
              child: Icon(
                isListening ? Icons.mic : Icons.mic_none,
                size: 64,
                color: isListening ? Colors.red : AppColors.primary,
              ),
            ),
          ),
          const SizedBox(height: 40),
          // Status Text
          Text(
            isListening
                ? (voiceState.recognizedText.isEmpty ? '🎙 Listening...' : 'You said:')
                : (isProcessing ? 'Thinking...' : 'Tap to Speak'),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: isListening ? Colors.red : Colors.black,
                ),
          ),
          const SizedBox(height: 16),
          // Recognized Text Preview (Live Feedback)
          if (voiceState.recognizedText.isNotEmpty)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: SingleChildScrollView(
                  reverse: true,
                  child: Text(
                    '"${voiceState.recognizedText}"',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Colors.grey[800],
                          fontStyle: FontStyle.italic,
                          fontSize: 24,
                        ),
                  ),
                ),
              ),
            )
          else 
            const Spacer(),
          const SizedBox(height: 20),
          // Floating Action Button
          Padding(
            padding: const EdgeInsets.only(bottom: 40),
            child: FloatingActionButton.large(
              onPressed: isProcessing
                  ? null
                  : () => ref.read(voiceRecordingControllerProvider.notifier).toggleRecording(),
              backgroundColor: isListening ? Colors.red : AppColors.primary,
              child: isProcessing
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Icon(isListening ? Icons.stop : Icons.mic),
            ),
          ),
        ],
      ),
    );
  }

  void _showConfirmationSheet(Map<String, dynamic> data) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppStrings.parsedServiceRecord,
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            _buildInfoRow('Service', data['serviceType']),
            _buildInfoRow('Mileage', '${data['mileage']} km'),
            _buildInfoRow('Cost',
                '\$${(data['partsCost'] ?? 0) + (data['labourCost'] ?? 0)}'),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      // Navigate to AddServiceScreen with pre-filled data
                      context.push('/add-service', extra: {
                        'serviceType': data['serviceType'],
                        'mileage': data['mileage'].toString(),
                        'partsCost': data['partsCost'].toString(),
                        'labourCost': data['labourCost'].toString(),
                        'date': data['date'],
                        'notes': data['notes'],
                      });
                    },
                    child: const Text('Edit / Correct'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      _saveService(data);
                      Navigator.pop(context);
                    },
                    child: const Text(AppStrings.saveService),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
              width: 80,
              child: Text(label,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.grey))),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  void _saveService(Map<String, dynamic> data) {
    final selectedCar = ref.read(selectedCarProvider);
    // Note: In production, the button should be disabled if no car is selected
    if (selectedCar == null) return;

    DateTime serviceDate;
    try {
      serviceDate = DateTime.parse(data['date']);
    } catch (e) {
      serviceDate = DateTime.now();
    }

    final service = db.Service(
      id: 0,
      carId: selectedCar.id,
      serviceType: data['serviceType'] ?? 'Unknown',
      description: data['notes'] ?? 'Voice Entry',
      mileage: int.tryParse(data['mileage'].toString()) ?? 0,
      partsPrice: (data['partsCost'] ?? 0).toDouble(),
      labourPrice: (data['labourCost'] ?? 0).toDouble(),
      totalPrice:
          ((data['partsCost'] ?? 0) + (data['labourCost'] ?? 0)).toDouble(),
      notes: data['notes'] ?? '',
      imagePath: null,
      serviceDate: serviceDate,
      createdAt: DateTime.now(),
    );

    ref.read(addServiceProvider(service));
    context.go('/records');
  }
}