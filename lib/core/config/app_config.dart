class AppConfig {
  static const String geminiApiKey = String.fromEnvironment('GEMINI_API_KEY');

  static void validate() {
    if (geminiApiKey.isEmpty) {
      throw Exception(
        'GEMINI_API_KEY is missing. '
        'Please build the app with: flutter run --dart-define=GEMINI_API_KEY=YOUR_KEY',
      );
    }
  }
}
