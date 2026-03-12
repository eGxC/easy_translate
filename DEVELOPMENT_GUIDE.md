# EasyTranslate AI - Development Guide

## 📋 Tổng quan Progress

### ✅ Đã hoàn thành (Phase 1)

#### 1. Core Infrastructure
- ✅ Clean Architecture setup với 3 layers
- ✅ Dependency Injection (GetIt + Injectable)
- ✅ Error handling (Failures & Exceptions)
- ✅ Base classes (UseCase, Failure)
- ✅ Theme system (Material 3 Dark)
- ✅ Router (GoRouter với 12 routes)
- ✅ Constants & Colors

#### 2. Text Translation Feature (COMPLETE)
**Domain Layer:**
- ✅ Translation entity
- ✅ TranslationRepository interface
- ✅ TranslateText UseCase

**Data Layer:**
- ✅ TranslationModel với Hive annotations
- ✅ TranslationRemoteDataSource (Google Translator API)
- ✅ TranslationLocalDataSource (Hive)
- ✅ TranslationRepositoryImpl

**Presentation Layer:**
- ✅ TranslationBloc với events & states
- ⚠️ UI cần update theo design

#### 3. Pages (Basic Structure)
- ✅ Onboarding (với animations)
- ✅ Login (form validation)
- ✅ Home (translation modes grid)
- ✅ Placeholder pages cho các features khác

### Dependencies Installed (179 packages)
```yaml
# State Management
flutter_bloc: ^8.1.6
equatable: ^2.0.7

# DI
get_it: ^8.0.3
injectable: ^2.5.0

# Translation & ML
translator: ^1.0.0
google_ml_kit: ^0.18.0

# Storage
hive: ^2.2.3
shared_preferences: ^2.3.4

# Utilities
dartz: ^0.10.1  # Functional programming
logger: ^2.5.0  # Logging
uuid: ^4.5.1    # ID generation
```

## 🚀 Next Steps - Code Generation

### Step 1: Generate Hive TypeAdapters & Injectable Code
```bash
cd /Users/vuquangthinh/Documents/vibestudio/easy_translate

# Run build_runner
flutter pub run build_runner build --delete-conflicting-outputs

# Hoặc watch mode (tự động generate khi file thay đổi)
flutter pub run build_runner watch --delete-conflicting-outputs
```

**Files sẽ được generate:**
- `lib/features/text_translation/data/models/translation_model.g.dart`
- `lib/core/di/injection.config.dart`

### Step 2: Initialize Hive trong main.dart
```dart
import 'package:hive_flutter/hive_flutter.dart';
import 'features/text_translation/data/models/translation_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await Hive.initFlutter();
  Hive.registerAdapter(TranslationModelAdapter());

  // Initialize DI
  await configureDependencies();

  // Rest of initialization...
  runApp(const MyApp());
}
```

### Step 3: Update Text Translation Page UI

**Theo design tại:** `design/dịch_văn_bản_1/screen.png`

**Features cần implement:**
- Language selector buttons
- Text input field với character count (0/5000)
- Translate button
- Translation output card với:
  - Translated text
  - Pronunciation (IPA)
  - Listen button (TTS)
  - Copy button
  - Share button
  - Fullscreen button
- Bottom navigation bar

**File cần update:**
- `lib/features/text_translation/presentation/pages/text_translation_page.dart`

## 📝 Implementation Checklist

### Phase 2: Complete Features

#### Voice Translation
- [ ] Setup speech_to_text service
- [ ] Setup flutter_tts service
- [ ] Create Voice BLoC
- [ ] Build UI theo design `dịch_giọng_nói_&_hội_thoại/screen.png`
- [ ] Implement conversation mode (split screen)
- [ ] Add microphone permissions

#### Camera Translation
- [ ] Setup Camera controller
- [ ] Integrate OCR (google_ml_kit)
- [ ] Create Camera BLoC
- [ ] Build UI theo design `dịch_ảnh_&_camera/screen.png`
- [ ] Implement gallery picker
- [ ] Add camera permissions

#### AR Subtitle Overlay
- [ ] Setup ARCore/ARKit
- [ ] Create subtitle overlay widget
- [ ] Implement live translation overlay
- [ ] Build UI theo design `ar_camera_translator_&_subtitle_1/screen.png`
- [ ] Add camera & AR permissions

#### History
- [ ] Create History BLoC
- [ ] Implement filter & search
- [ ] Build UI theo design `lịch_sử_dịch/screen.png`
- [ ] Add delete & clear functions
- [ ] Implement pagination

#### Phrasebook
- [ ] Create Phrasebook models
- [ ] Implement CRUD operations
- [ ] Create Phrasebook BLoC
- [ ] Build UI theo design `sổ_từ_(phrasebook)_easytranslate_ai/screen.png`
- [ ] Add categories
- [ ] Implement favorite/unfavorite

#### Settings
- [ ] Create Settings BLoC
- [ ] Implement preferences storage
- [ ] Build UI theo design `cài_đặt_easytranslate_ai/screen.png`
- [ ] Language downloads
- [ ] Theme toggle
- [ ] Account management

#### Premium
- [ ] Setup in_app_purchase
- [ ] Create Premium BLoC
- [ ] Build UI theo design `easytranslate_ai_premium/screen.png`
- [ ] Implement subscription tiers
- [ ] Add restore purchases

#### Auth
- [ ] Setup Firebase
- [ ] Implement FirebaseAuth
- [ ] Implement Google Sign-In
- [ ] Create Auth BLoC
- [ ] Update Login/Register UIs
- [ ] Add email verification

## 🏗️ Architecture Pattern Example

Mỗi feature theo structure này:

```
feature_name/
├── data/
│   ├── datasources/
│   │   ├── feature_remote_datasource.dart
│   │   └── feature_local_datasource.dart
│   ├── models/
│   │   └── feature_model.dart
│   └── repositories/
│       └── feature_repository_impl.dart
├── domain/
│   ├── entities/
│   │   └── feature_entity.dart
│   ├── repositories/
│   │   └── feature_repository.dart
│   └── usecases/
│       └── use_case_name.dart
└── presentation/
    ├── bloc/
    │   ├── feature_bloc.dart
    │   ├── feature_event.dart
    │   └── feature_state.dart
    ├── pages/
    │   └── feature_page.dart
    └── widgets/
        └── feature_widgets.dart
```

## 🎨 Common Widgets Cần Tạo

### Priority 1
- [ ] `LanguageSelectorButton` - Language selection
- [ ] `TranslationCard` - Display translated text
- [ ] `LoadingOverlay` - Fullscreen loading
- [ ] `ErrorDisplay` - Error messages
- [ ] `EmptyState` - Empty state illustrations

### Priority 2
- [ ] `ActionButton` - Listen, Copy, Share buttons
- [ ] `ModeCard` - Translation mode selection
- [ ] `HistoryListItem` - History entry
- [ ] `PhraseCard` - Phrasebook entry
- [ ] `SettingsTile` - Settings options

## 🐛 Common Issues & Solutions

### Issue 1: Hive TypeAdapter not registered
```dart
// Solution: Register trong main.dart
Hive.registerAdapter(TranslationModelAdapter());
```

### Issue 2: Injection not configured
```dart
// Solution: Call configureDependencies()
await configureDependencies();
```

### Issue 3: Permission denied
```dart
// Solution: Add permissions to platform files
// Android: AndroidManifest.xml
// iOS: Info.plist
```

## 📱 Testing Guide

### Run app
```bash
# iOS
flutter run -d ios

# Android
flutter run -d android

# Check for errors
flutter analyze

# Run tests
flutter test
```

### Test Features
1. Text Translation: Enter text → Translate → Check result
2. History: Check if saved to Hive
3. Language Selection: Switch languages
4. Swap Languages: Test swap button

## 🔧 Configuration Files

### Firebase Setup (Required for Auth)
1. Go to [Firebase Console](https://console.firebase.google.com)
2. Create new project
3. Add iOS & Android apps
4. Download config files:
   - `google-services.json` → `android/app/`
   - `GoogleService-Info.plist` → `ios/Runner/`

### Permissions

**Android (`android/app/src/main/AndroidManifest.xml`):**
```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.RECORD_AUDIO" />
```

**iOS (`ios/Runner/Info.plist`):**
```xml
<key>NSCameraUsageDescription</key>
<string>Cần quyền camera để dịch văn bản trong ảnh</string>
<key>NSMicrophoneUsageDescription</key>
<string>Cần quyền microphone để dịch giọng nói</string>
```

## 📊 Current Status

- **Total Dart Files:** 32
- **Lines of Code:** ~3000+ (estimated)
- **Features Complete:** 1/10 (Text Translation)
- **UI Complete:** 20% (Basic structure only)
- **Ready for Production:** ❌ (Dev phase)

## 🎯 Recommended Development Order

1. ✅ **Text Translation** (DONE - needs UI polish)
2. 🔄 **Run build_runner** (NEXT)
3. 🔄 **Update Text Translation UI** (NEXT)
4. ⏭️ **Voice Translation** (High priority)
5. ⏭️ **History** (Supports all features)
6. ⏭️ **Camera Translation**
7. ⏭️ **Phrasebook**
8. ⏭️ **Settings**
9. ⏭️ **Auth with Firebase**
10. ⏭️ **AR Subtitle** (Complex)
11. ⏭️ **Premium/Subscription** (Last)

---

**Last Updated:** 2025-12-18
**Developer:** Vũ Quang Thịnh
**Organization:** VIBEStudio
