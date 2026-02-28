import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'shell_page.dart';
import 'features/home/presentation/home_page.dart';
import 'features/home/presentation/add_car_screen.dart';
import 'features/home/presentation/add_service_screen.dart';
import 'features/reminders/presentation/reminders_page.dart';
import 'features/reminders/presentation/add_reminder_screen.dart';
import 'features/records/presentation/records_page.dart';
import 'features/voice_recording/presentation/voice_recording_screen.dart';

// Senior Tip: Provider logic for Router is good as it allows listening to Auth state later.
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    debugLogDiagnostics: true, // Senior Tip: Helpful for debugging nav issues
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashScreen(),
      ),
      // Senior Tip: ShellRoute keeps the BottomNav persistent.
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return ShellPage(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/home', builder: (context, state) => const HomePage()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/reminders', builder: (context, state) => const RemindersPage()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/records', builder: (context, state) => const RecordsPage()),
            ],
          ),
        ],
      ),
      // Full screen modals/pages
      GoRoute(path: '/voice-recording', builder: (context, state) => const VoiceRecordingScreen()),
      GoRoute(path: '/add-car', builder: (context, state) => const AddCarScreen()),
            GoRoute(
        path: '/add-service',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return AddServiceScreen(initialData: extra);
        },
      ),
      GoRoute(path: '/add-reminder', builder: (context, state) => const AddReminderScreen()),
    ],
  );
});

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Senior Tip: In a real app, await your async initialization here (DB, Auth, etc)
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) context.go('/home');
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Senior Tip: Use a proper logo asset or Icon
            Icon(Icons.directions_car_filled, size: 80, color: Color(0xFF304FFE)),
            SizedBox(height: 20),
            CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
