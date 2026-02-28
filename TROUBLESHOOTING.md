# 🔧 CarMinder - Troubleshooting Guide

If you run into issues during setup or development, find your error here.

---

## Setup Issues

### Error: `flutter pub get` fails

**Symptoms:**
```
Could not find a version that matches...
resolver could not connect
```

**Solutions:**
```bash
# Option 1: Clear cache
flutter pub cache clean
flutter pub get

# Option 2: Get fresh dependencies
rm pubspec.lock
flutter pub get

# Option 3: Upgrade Flutter
flutter upgrade
flutter pub get
```

---

### Error: `build_runner` doesn't generate code

**Symptoms:**
```
lib/database/database.g.dart: No such file
```

**Solutions:**
```bash
# Clean and rebuild
flutter pub run build_runner clean
flutter pub run build_runner build

# If still fails, force delete conflicting
flutter pub run build_runner build --delete-conflicting-outputs

# If still fails, check for syntax errors in schema.dart
# Every table must have all fields defined
```

---

### Error: "Platform exception - RECORD_AUDIO permission"

**For Android:**
- Open `android/app/src/main/AndroidManifest.xml`
- Add inside `<manifest>` tag:
```xml
<uses-permission android:name="android.permission.RECORD_AUDIO" />
```

**For iOS:**
- Open `ios/Runner/Info.plist`
- Add inside root `<dict>`:
```xml
<key>NSMicrophoneUsageDescription</key>
<string>CarMinder needs microphone to record voice notes</string>
```

---

## Build Issues

### Error: "null safety issues"

**Symptoms:**
```
The parameter 'x' can't have a value of 'null'...
```

**Solution:** Add `?` to nullable types:
```dart
// Wrong
String title;

// Right
String? title;
```

---

### Error: "Duplicate class"

**Symptoms:**
```
error: duplicate class...
```

**Solution:**
```bash
flutter clean
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
flutter run
```

---

## Runtime Issues

### App crashes on startup

**Check these in order:**

1. **Logcat for error**:
```bash
flutter run -v  # See verbose logs
# Look for red text showing the actual error
```

2. **Common causes**:
   - Drift database not generated → Run `build_runner build`
   - Missing API key → Add to `main.dart`
   - Permission denied → Check `AndroidManifest.xml` / `Info.plist`
   - Missing assets → Check `pubspec.yaml` assets section

---

### Error: "Cannot open database"

**Symptoms:**
```
SqliteException: unable to open database file
```

**Solutions:**
```dart
// Make sure database is a singleton
final databaseProvider = Provider<AppDatabase>((ref) {
  return AppDatabase();  // Only one instance
});
```

---

### Error: "The instance of 'AppDatabase' was disposed"

**Cause:** Creating multiple database instances

**Fix:** Database is already a singleton - don't create new ones

---

## Voice Recording Issues

### Voice not recognized

**Check in order:**
1. Microphone permission granted? (App will ask on first use)
2. Microphone works? (Test with voice recorder app)
3. speech_to_text initialized? (Check in `VoiceService().initialize()`)

**Debug:**
```dart
// In VoiceRecordingScreen
Future<void> _testVoice() async {
  final service = VoiceService();
  final available = await service.initialize();
  
  if (!available) {
    print('Speech to text not available');
    return;
  }
  
  print('Voice service ready');
}
```

---

### Error: "Speech recognition is null"

**Cause:** `speech_to_text` not initialized

**Fix:**
```dart
// In main.dart, make sure to call:
@override
void initState() {
  super.initState();
  _initializeVoice();
}

Future<void> _initializeVoice() async {
  final voiceService = ref.read(voiceServiceProvider);
  await voiceService.initialize();  // Don't forget this!
}
```

---

## AI & API Issues

### Error: "google_generative_ai: Invalid API key"

**Symptoms:**
```
Permission denied: Invalid API key
```

**Fix:**
1. Go to https://aistudio.google.com/app/apikey
2. Verify key is correct (starts with `sk-...`)
3. Copy exactly (no spaces)
4. Add to `main.dart`:
```dart
await AIParsingService().initialize('YOUR_KEY_HERE');
```

---

### Error: "API quota exceeded"

**Symptoms:**
```
Resource has been exhausted (quota)
```

**Solutions:**
- Free tier has limits (~60 requests/minute)
- Wait a few minutes
- Switch to paid tier if needed
- Reduce API calls during testing

---

### Error: "Parse error - AI returned null"

**Cause:** Prompt too complex or API had error

**Fix:**
```dart
// Add error handling
try {
  final result = await aiService.parseVoiceInput(text);
  print('Result: $result');
} catch (e) {
  print('Error: $e');
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('Error: $e')),
  );
}
```

---

## State Management Issues

### Error: "ref is not available"

**Cause:** Accessing `ref` outside of Riverpod context

**Fix:** Use inside ConsumerWidget or ConsumerStatefulWidget:
```dart
// Wrong
class MyScreen extends StatefulWidget {
  final ref;  // ❌ Can't access ref here
}

// Right
class MyScreen extends ConsumerStatefulWidget {
  @override
  ConsumerState<MyScreen> createState() => _MyScreenState();
}

class _MyScreenState extends ConsumerState<MyScreen> {
  // ✅ ref available here
}
```

---

### Error: "Provider not rebuilding UI"

**Cause:** Didn't watch the provider

**Fix:**
```dart
// Wrong - UI won't update
final data = ref.read(carsProvider);

// Right - UI updates when data changes
final data = ref.watch(carsProvider);
```

---

### Error: "State not persisting"

**Cause:** Data in memory but not saved to database

**Fix:**
```dart
// After adding, call provider to save
ref.read(addCarProvider(newCar));

// Then invalidate to refresh UI
ref.invalidate(carsProvider);
```

---

## Database Issues

### Error: "Migration failed"

**Symptoms:**
```
Schema version mismatch...
```

**Fix:**
```bash
# Clear app data (emulator)
flutter clean

# On physical device:
# Settings → App Info → CarMinder → Clear Data

# Rebuild
flutter run
```

---

### Error: "Database locked"

**Cause:** Multiple database instances open

**Solution:** Database is a singleton, only access through:
```dart
final db = ref.watch(databaseProvider);
```

---

## Navigation Issues

### Error: "GoRoute not found"

**Symptoms:**
```
No route named '/add-car' registered
```

**Fix:** Add route to `router.dart`:
```dart
GoRoute(
  path: '/add-car',
  builder: (context, state) => const AddCarScreen(),
),
```

---

### Error: "Context.go throws error"

**Cause:** Using GoRouter before it's ready

**Fix:** Only use inside Flutter widgets:
```dart
// Wrong - might not have router yet
context.go('/home');

// Right - wait for router setup
GoRouter.of(context).go('/home');
```

---

## Permission Issues

### iOS app crashes on launch

**Fix:**
1. Open `ios/Runner/Info.plist`
2. Add privacy descriptions:
```xml
<key>NSMicrophoneUsageDescription</key>
<string>CarMinder needs microphone access</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>CarMinder needs photo library access</string>
```
3. Rebuild: `flutter run`

---

### Android app crashes on startup

**Fix:**
1. Open `android/app/src/main/AndroidManifest.xml`
2. Add permissions:
```xml
<uses-permission android:name="android.permission.RECORD_AUDIO" />
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
```
3. Rebuild: `flutter run`

---

## UI/Display Issues

### Widgets not showing

**Symptoms:**
```
Blank screen or empty list
```

**Debug:**
```dart
// Check if data exists
final data = ref.watch(provider);

data.when(
  data: (items) {
    print('Items: ${items.length}');  // Check count
    if (items.isEmpty) {
      return Center(child: Text('No data'));
    }
    return ListView(...);
  },
  loading: () => CircularProgressIndicator(),
  error: (error, stack) => Text('Error: $error'),
);
```

---

### AsyncValue showing loading forever

**Cause:** Provider never completes

**Fix:**
```dart
// Make sure provider returns Future that completes
final dataProvider = FutureProvider<List<Car>>((ref) async {
  final db = ref.watch(databaseProvider);
  return db.getAllCars();  // Must return completed Future
});
```

---

## Performance Issues

### App slow on startup

**Solutions:**
1. Don't initialize too much in `main.dart`
2. Use lazy providers:
```dart
final lazyProvider = FutureProvider.autoDispose<Data>((ref) async {
  // Only loads when accessed
});
```

---

### Too many rebuilds

**Debug:**
```dart
ref.listen(provider, (previous, next) {
  print('Provider changed: $next');
});
```

---

## Error Not Listed?

### How to debug

1. **Read the error message carefully**
   - 90% of Flutter errors tell you exactly what's wrong

2. **Check the stack trace**
   - Find the line in YOUR code that caused it
   - That's where to look

3. **Search the error online**
   - Most Flutter errors have solutions on Stack Overflow
   - Add "flutter" to your search

4. **Try the common fixes**:
   ```bash
   flutter clean
   flutter pub get
   flutter pub run build_runner build
   flutter run
   ```

5. **Still stuck?**
   - Share the full error message
   - Show the stack trace
   - Tell me what you were doing

---

## Quick Fix Commands

```bash
# Nuclear option - fixes 80% of issues
flutter clean
rm pubspec.lock
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
flutter run

# If app data corrupted
adb shell pm clear com.example.carminder  # Android
# iOS: Settings → App → CarMinder → Clear Data

# Rebuild database
# Delete build/ folder and rebuild
rm -rf build/
flutter run
```

---

## Still Need Help?

1. Check the main guides:
   - `QUICK_START.md` - Setup guidance
   - `REFACTOR_GUIDE.md` - Architecture Q&A
   - `VOICE_AI_GUIDE.md` - Voice troubleshooting

2. Try the debug tools:
   - DevTools: `flutter pub global activate devtools`
   - Logs: `flutter run -v`
   - Android Studio: Use built-in debugger

3. Ask in Flutter communities:
   - Flutter subreddit: r/Flutter
   - Stack Overflow: tag with [flutter]
   - Discord: Flutter Dev Community

---

**You've got this! Happy debugging! 🐛🔧**
