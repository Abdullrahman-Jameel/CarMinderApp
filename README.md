# CarMinder - Modern Voice AI Car Maintenance App

A professional Flutter app for tracking car maintenance, reminders, and service history with **voice-powered AI features**.

## 🌟 Features

- **Multi-Car Management** - Track multiple vehicles
- **Service Records** - Log maintenance with costs and images
- **Smart Reminders** - Never miss maintenance again
- **Voice Recording** - Record services by speaking: *"Changed oil at 100k km"*
- **AI Parsing** - Automatically extract service details from voice
- **Service History** - Complete records with statistics
- **Notifications** - Local alerts for upcoming maintenance

## 🏗️ Modern Architecture

- **State Management**: Riverpod (type-safe)
- **Database**: SQLite with Drift (auto-generated queries)
- **Navigation**: GoRouter (unified routing)
- **Voice**: speech_to_text + Google Generative AI
- **Notifications**: flutter_local_notifications
- **Code**: Dart 3.0+, Feature-based structure

## 🚀 Quick Start

```bash
# Get dependencies
flutter pub get

# Generate database code
flutter pub run build_builder build

# Run the app
flutter run
```

See `QUICK_START.md` for detailed setup instructions.

## 📚 Documentation

- **[QUICK_START.md](QUICK_START.md)** - 5-minute setup guide
- **[REFACTOR_GUIDE.md](REFACTOR_GUIDE.md)** - Deep dive into architecture
- **[VOICE_AI_GUIDE.md](VOICE_AI_GUIDE.md)** - Master voice AI features

## 📁 Project Structure

```
lib/
├── core/              # Shared models, services, utils
├── features/          # Feature modules (home, reminders, records, voice)
├── database/          # Drift database
├── main.dart          # App entry
└── router.dart        # Navigation
```

## 🎯 What You Need to Do

### Priority 1 (Setup)
- [ ] Run `flutter pub get`
- [ ] Run `flutter pub run build_runner build`
- [ ] Add Android/iOS permissions
- [ ] Get Google API key

### Priority 2 (Implement)
- [ ] Create "Add Car" screen
- [ ] Create "Add Service" screen
- [ ] Create "Add Reminder" screen
- [ ] Test all features

### Priority 3 (Polish)
- [ ] Add image support
- [ ] Improve UI/UX
- [ ] Error handling

## 🔑 API Keys

Get your free Google API key:
1. Go to: https://aistudio.google.com/app/apikey
2. Create a new API key
3. Add to `lib/main.dart`:
   ```dart
   await AIParsingService().initialize('YOUR_API_KEY');
   ```

## 🛠️ Tech Stack

```yaml
- Flutter 3.0+
- Dart 3.0+
- Riverpod 2.4.0 (State Management)
- Drift 2.14.0 (SQLite)
- GoRouter 14.6.0 (Navigation)
- speech_to_text 6.6.0 (Voice)
- google_generative_ai 0.4.2 (AI)
- flutter_local_notifications 18.0.1 (Alerts)
```

## 📖 Learn More

- **Riverpod**: https://riverpod.dev
- **Drift**: https://drift.simonbinder.eu
- **Speech-to-Text**: https://pub.dev/packages/speech_to_text
- **Google Generative AI**: https://ai.google.dev

## 🚢 Deployment

Before shipping:
- [ ] Remove debug logs
- [ ] Test on physical devices
- [ ] Configure app permissions
- [ ] Write privacy policy
- [ ] Create app store assets

## 📝 Version

- **Current**: 2.0.0 (Modernized)
- **Previous**: 1.0.0 (Deprecated)

## 📄 License

Created with ❤️ for car maintenance tracking

---

**Ready to level up your car maintenance game?** Start with `QUICK_START.md`! 🚗

