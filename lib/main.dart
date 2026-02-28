import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:carminder/core/constants/app_colors.dart';
import 'database/database.dart';
import 'core/services/notification_service.dart';
import 'core/services/voice_service.dart';
import 'core/services/ai_parsing_service.dart';
import 'core/config/app_config.dart';
import 'router.dart';

// Global providers for services
final databaseProvider = Provider<AppDatabase>((ref) {
  return AppDatabase();
});

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize notification service
  await NotificationService().initialize();

  // Initialize voice service
  await VoiceService().initialize();

  // Initialize AI service (requires API key from environment or config)
  AppConfig.validate();
  await AIParsingService().initialize(AppConfig.geminiApiKey);

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'CarMinder',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.light,
        ),
        textTheme: GoogleFonts.poppinsTextTheme(
          Theme.of(context).textTheme,
        ),
      ),
      routerConfig: router,
    );
  }
}
