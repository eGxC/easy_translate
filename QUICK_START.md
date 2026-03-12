# 🚀 Quick Start Guide - Easy Translate

## Prerequisites
- Flutter SDK 3.10.4 or higher
- iOS: Xcode 14+ and CocoaPods
- Android: Android Studio with SDK 21+

---

## 1. Install Dependencies

```bash
cd /Users/vuquangthinh/Documents/vibestudio/easy_translate

# Get Flutter packages
flutter pub get

# Install iOS pods (Mac only)
cd ios
pod install
cd ..
```

---

## 2. Generate Dependency Injection Code (CRITICAL)

**This step is REQUIRED before running the app:**

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

This command generates the `lib/core/di/injection.config.dart` file that registers all the new features (History, Voice Translation, Premium, AR Subtitle, Language Management, Document Translation).

**Expected output:**
```
[INFO] Generating build script...
[INFO] Generating build script completed
[INFO] Creating build script snapshot...
[INFO] Creating build script snapshot completed
[INFO] Building new asset graph...
[INFO] Building new asset graph completed
[INFO] Checking for unexpected pre-existing outputs
[INFO] Running build...
[INFO] Running build completed
[INFO] Caching finalized dependency graph
[INFO] Caching finalized dependency graph completed
[INFO] Succeeded after XXXms with XX outputs
```

---

## 3. Run the App

### iOS
```bash
# List available iOS simulators
flutter emulators

# Launch iOS simulator
open -a Simulator

# Run the app
flutter run
```

### Android
```bash
# List connected devices
flutter devices

# Run on connected device/emulator
flutter run
```

---

## 4. Build for Release

### iOS (Archive for App Store)
```bash
flutter build ios --release
```

Then open Xcode:
```bash
open ios/Runner.xcworkspace
```

In Xcode: Product → Archive → Distribute App

### Android (Generate APK)
```bash
flutter build apk --release
```

Output: `build/app/outputs/flutter-apk/app-release.apk`

### Android (Generate App Bundle)
```bash
flutter build appbundle --release
```

Output: `build/app/outputs/bundle/release/app-release.aab`

---

## 5. Configuration Checklist

### Before First Run
Open `lib/core/config/app_config.dart` and verify:

```dart
// These can stay as placeholders for development
static const String iosAppStoreId = 'YOUR_IOS_APP_ID'; // ⚠️ Update after App Store submission
static const String termsOfServiceUrl = 'https://vibestudio.com/easytranslate/terms';
static const String privacyPolicyUrl = 'https://vibestudio.com/easytranslate/privacy';

// Cloudflare Worker (optional - app works without it)
static const String cloudflareWorkerUrl = 'https://easy-translate-ai.your-subdomain.workers.dev';
```

### For Production
1. **App Store ID**: Update after creating app in App Store Connect
2. **Legal URLs**: Host terms and privacy policy, update URLs
3. **IAP Products**: Configure in App Store Connect / Play Console
4. **Cloudflare Worker**: Deploy and update URL (optional)

---

## 6. Test All Features

### Core Features ✅
- [x] Authentication (Google, Apple, Email)
- [x] Text Translation (online & offline)
- [x] Voice Translation (speech-to-speech)
- [x] AR Camera Translation (real-time)
- [x] Document Translation (PDF/images)
- [x] Translation History
- [x] Phrasebook
- [x] Language Management (offline downloads)
- [x] Premium/IAP
- [x] Settings

### Testing Checklist
```bash
# Run tests (once you add them)
flutter test

# Run code analysis
flutter analyze

# Check for outdated packages
flutter pub outdated
```

---

## 7. Common Issues & Solutions

### Issue: "command not found: flutter"
**Solution**: Install Flutter SDK and add to PATH
```bash
export PATH="$PATH:`pwd`/flutter/bin"
```

### Issue: "build_runner" errors
**Solution**: Clean and rebuild
```bash
flutter clean
flutter pub get
flutter pub run build_runner clean
flutter pub run build_runner build --delete-conflicting-outputs
```

### Issue: iOS pod install fails
**Solution**: Update CocoaPods
```bash
cd ios
pod repo update
pod install
cd ..
```

### Issue: Android build fails
**Solution**: Clean and rebuild
```bash
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
flutter run
```

### Issue: "No implementation found for method"
**Solution**: Rebuild native code
```bash
# iOS
cd ios
rm -rf Pods Podfile.lock
pod install
cd ..

# Android
cd android
./gradlew clean
cd ..
```

---

## 8. Feature-Specific Setup

### Voice Translation
**Permissions Required:**
- iOS: Add to `ios/Runner/Info.plist`:
  ```xml
  <key>NSMicrophoneUsageDescription</key>
  <string>We need microphone access for voice translation</string>
  <key>NSSpeechRecognitionUsageDescription</key>
  <string>We need speech recognition for voice translation</string>
  ```
- Android: Already configured in `android/app/src/main/AndroidManifest.xml`

### Camera Translation (AR Subtitle)
**Permissions Required:**
- iOS: Add to `ios/Runner/Info.plist`:
  ```xml
  <key>NSCameraUsageDescription</key>
  <string>We need camera access for AR translation</string>
  ```
- Android: Already configured

### Offline Translation
**First Run**: The app will download required language models (~50MB each)

---

## 9. Development Workflow

### Adding New Features
1. Follow the clean architecture pattern:
   ```
   lib/features/your_feature/
   ├── domain/        (entities, repositories, use cases)
   ├── data/          (models, datasources, repository impl)
   ├── presentation/  (bloc, pages, widgets)
   └── di/           (dependency injection module)
   ```

2. Add `@injectable` annotations to classes

3. Run build_runner:
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

### Hot Reload
During development, use hot reload for instant updates:
- Press `r` in terminal
- Or save file in VS Code/Android Studio

### Debug Mode
```bash
# Run with debug prints
flutter run --verbose

# Run with specific device
flutter run -d <device_id>
```

---

## 10. Deployment Preparation

### iOS App Store
1. Update version in `pubspec.yaml`:
   ```yaml
   version: 1.0.0+1  # version+build
   ```

2. Update `ios/Runner/Info.plist` CFBundleShortVersionString

3. Create App Store Connect app

4. Configure IAP products

5. Build and archive:
   ```bash
   flutter build ios --release
   ```

### Google Play Store
1. Update version in `pubspec.yaml`

2. Update `android/app/build.gradle.kts`:
   ```kotlin
   versionCode = 1
   versionName = "1.0.0"
   ```

3. Configure IAP products in Play Console

4. Generate signed bundle:
   ```bash
   flutter build appbundle --release
   ```

---

## 11. Performance Tips

### Reduce App Size
```bash
# Build with split APKs (Android)
flutter build apk --split-per-abi

# This generates 3 APKs: arm64-v8a, armeabi-v7a, x86_64
```

### Improve Build Time
```bash
# Use local engine (advanced)
flutter build --local-engine=<engine_path>

# Enable caching
flutter pub global activate flutter_gen
```

---

## 12. Useful Commands

```bash
# Check Flutter installation
flutter doctor -v

# List devices
flutter devices

# Clean build files
flutter clean

# Update packages
flutter pub upgrade

# Format code
flutter format .

# Analyze code
flutter analyze

# Run tests
flutter test

# Generate coverage
flutter test --coverage

# Profile app
flutter run --profile

# Build release
flutter build apk --release  # Android
flutter build ios --release  # iOS
```

---

## 🎉 You're All Set!

The app should now run successfully with all features working:

✅ Authentication
✅ Text Translation
✅ Voice Translation
✅ AR Camera Translation
✅ Document Translation
✅ History
✅ Phrasebook
✅ Language Management
✅ Premium Features
✅ Settings

### Need Help?
- Check `IMPLEMENTATION_COMPLETE.md` for architecture details
- Review individual feature documentation in `lib/features/*/`
- Run `flutter doctor` to diagnose issues

**Happy coding! 🚀**
