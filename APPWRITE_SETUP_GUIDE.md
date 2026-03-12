# Appwrite Setup Guide cho EasyTranslate

## 📋 Thay Đổi Gần Đây

Project đã được **migrate từ Firebase sang Appwrite hoàn toàn**:
- ✅ Xóa tất cả Firebase dependencies
- ✅ Thêm Appwrite 14.0.0
- ✅ Update Authentication system để dùng Appwrite
- ✅ Update Database layer để dùng Appwrite

## ✅ Setup Appwrite

### Step 1: Cài Đặt Appwrite Server

#### Option A: Sử Dụng Appwrite Cloud (Recommended)
1. Truy cập [https://cloud.appwrite.io](https://cloud.appwrite.io)
2. Tạo account mới
3. Tạo project mới
4. Copy **Project ID** và **Endpoint**

#### Option B: Self-Hosted Appwrite
```bash
# Cài đặt Docker + Docker Compose
# Chạy Appwrite
docker run -d \
  --name appwrite \
  -p 80:80 \
  -p 443:443 \
  --volume /var/run/docker.sock:/var/run/docker.sock \
  --volume appwrite_storage:/storage/uploads \
  --volume appwrite_config:/storage/config \
  --volume appwrite_certificates:/storage/certificates \
  appwrite/appwrite:latest
```

### Step 2: Cấu Hình Appwrite trong Flutter

Cập nhật file [lib/core/config/appwrite_config.dart](lib/core/config/appwrite_config.dart):

```dart
const String endpoint = 'https://cloud.appwrite.io/v1'; // hoặc endpoint tự host
const String projectId = 'YOUR_PROJECT_ID'; // Lấy từ Appwrite Console
```

### Step 3: Tạo Collections trong Appwrite

#### Users Collection
```
Database: default
Collection: users
Attributes:
  - email (String, Required)
  - name (String)
  - photoUrl (String)
  - provider (String, Default: "email")
  - isPremium (Boolean, Default: false)
  - premiumExpiryDate (DateTime)
  - deviceId (String)
  - createdAt (DateTime, Auto)
  - updatedAt (DateTime, Auto)
```

#### Translation History Collection
```
Database: default
Collection: translation_history
Attributes:
  - userId (String, Required)
  - sourceLanguage (String, Required)
  - targetLanguage (String, Required)
  - sourceText (String, Required)
  - translatedText (String, Required)
  - mode (String) // "text", "voice", "camera"
  - createdAt (DateTime, Auto)
```

#### Settings Collection
```
Database: default
Collection: settings
Attributes:
  - userId (String, Required)
  - language (String, Default: "en")
  - theme (String, Default: "dark")
  - speechRate (Float, Default: 1.0)
  - fontSize (Float, Default: 16.0)
  - createdAt (DateTime, Auto)
  - updatedAt (DateTime, Auto)
```

### Step 4: Enable Authentication

1. Vào **Authentication** → **Settings**
2. Enable các providers:
   - ✅ Email/Password
   - ✅ Google OAuth (tùy chọn)
   - ✅ Facebook OAuth (tùy chọn)
   - ✅ Apple OAuth (tùy chọn)

#### Cấu Hình Google OAuth
1. Vào [Google Cloud Console](https://console.cloud.google.com)
2. Tạo OAuth 2.0 Client ID (Credential type: OAuth client ID)
3. Lấy Client ID và Client Secret
4. Trong Appwrite Console → Authentication → Providers → Google:
   - Client ID: `YOUR_CLIENT_ID`
   - Client Secret: `YOUR_CLIENT_SECRET`
   - Redirect URI: `YOUR_APPWRITE_ENDPOINT/auth/oauth2/callback/google/YOUR_PROJECT_ID`

### Step 5: Update Android Configuration

**File: `android/app/build.gradle`**

```gradle
android {
    ...
    defaultConfig {
        ...
        minSdkVersion 21
        targetSdkVersion 34
        ...
    }
}
```

**File: `android/app/src/main/AndroidManifest.xml`**

```xml
<manifest>
    ...
    <uses-permission android:name="android.permission.INTERNET" />
    <uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
    ...
</manifest>
```

### Step 6: Update iOS Configuration

**File: `ios/Runner/Info.plist`**

```xml
<key>NSLocalNetworkUsageDescription</key>
<string>EasyTranslate needs to connect to Appwrite server</string>
<key>NSBonjourServices</key>
<array>
    <string>_appwrite._tcp</string>
</array>
```

## 🧪 Testing Appwrite Integration

### 1. Test Appwrite Initialization

Thêm vào `main.dart`:

```dart
import 'package:easy_translate/core/services/appwrite_service.dart';

void main() async {
  ...
  AppwriteService.debugPrintStatus();
}
```

Logs sẽ in ra:
```
=== Appwrite Status ===
Initialized: true
========================
```

### 2. Test Authentication

```dart
// Test getCurrentUser
final user = await AppwriteService.getCurrentUser();
print('Current user: ${user?.email}');

// Test isAuthenticated
final isAuth = await AppwriteService.isAuthenticated();
print('Is authenticated: $isAuth');
```

### 3. Test Database Operations

```dart
import 'package:easy_translate/core/services/appwrite_service.dart';

// Create a document
final doc = await AppwriteService.createDocument(
  databaseId: 'default',
  collectionId: 'users',
  documentId: 'unique_id',
  data: {
    'email': 'user@example.com',
    'name': 'John Doe',
    'provider': 'email',
  },
);

// Get a document
final user = await AppwriteService.getDocument(
  databaseId: 'default',
  collectionId: 'users',
  documentId: 'unique_id',
);

// List documents
final list = await AppwriteService.listDocuments(
  databaseId: 'default',
  collectionId: 'users',
  queries: [Query.equal('provider', 'email')],
  limit: 10,
);
```

## 🔄 OAuth 2.0 Implementation

### Step 1: Configure OAuth Providers in Appwrite Console

#### Google OAuth Setup

1. **Create Google OAuth Credentials:**
   - Go to [Google Cloud Console](https://console.cloud.google.com)
   - Create a new project or select existing
   - Enable Google+ API
   - Go to Credentials → Create OAuth 2.0 Client ID
   - Select "Web application"
   - Add authorized redirect URIs:
     ```
     https://cloud.appwrite.io/auth/oauth2/callback/google/YOUR_PROJECT_ID
     https://localhost/auth/oauth2/callback/google/YOUR_PROJECT_ID
     ```
   - Copy **Client ID** and **Client Secret**

2. **Configure in Appwrite Console:**
   - Go to Appwrite Console
   - Navigate to **Authentication** → **Providers** → **Google**
   - Enable the Google provider
   - Enter:
     - **Client ID:** `YOUR_GOOGLE_CLIENT_ID`
     - **Client Secret:** `YOUR_GOOGLE_CLIENT_SECRET`
   - Save changes

3. **Test Google Sign-In:**
   ```dart
   // User taps "Sign in with Google" button
   // App automatically redirects to OAuth consent screen
   final user = await authRemoteDataSource.signInWithGoogle();
   // Appwrite SDK handles session creation automatically
   ```

#### Apple OAuth Setup (iOS Only)

1. **Create Apple OAuth Credentials:**
   - Go to [Apple Developer](https://developer.apple.com)
   - Create App ID with Sign in with Apple capability
   - Create Service ID for your app
   - Create Private Key for Service ID
   - Download and save the `.p8` key file

2. **Configure in Appwrite Console:**
   - Go to Appwrite Console
   - Navigate to **Authentication** → **Providers** → **Apple**
   - Enable the Apple provider
   - Enter:
     - **Client ID:** `YOUR_APPLE_SERVICE_ID`
     - **Team ID:** `YOUR_APPLE_TEAM_ID`
     - **Key ID:** `YOUR_APPLE_KEY_ID`
     - **Private Key:** Contents of your `.p8` file
   - Save changes

3. **Configure URL Scheme in iOS:**
   - File: `ios/Runner/Info.plist`
   ```xml
   <key>CFBundleURLTypes</key>
   <array>
     <dict>
       <key>CFBundleTypeRole</key>
       <string>Editor</string>
       <key>CFBundleURLName</key>
       <string>com.vibestudio.easytranslate</string>
       <key>CFBundleURLSchemes</key>
       <array>
         <string>easytranslate</string>
       </array>
     </dict>
   </array>
   ```

4. **Test Apple Sign-In (iOS only):**
   ```dart
   // Only available on iOS
   if (Platform.isIOS) {
     final user = await authRemoteDataSource.signInWithApple();
   } else {
     // Show error: Apple Sign-In is not available on Android
   }
   ```

### Step 2: Implement OAuth in Your App

The OAuth implementation is already completed in:
- `lib/features/auth/data/datasources/auth_remote_datasource.dart`

Methods available:
- `signInWithGoogle()` - OAuth flow for Google (iOS & Android)
- `signInWithApple()` - OAuth flow for Apple (iOS only)

The Appwrite SDK handles:
- Opening the OAuth consent screen
- Handling the redirect URI
- Creating user session automatically
- Syncing user profile to database

### Step 3: OAuth Flow Diagram

```
User taps "Sign in with Google"
       ↓
App calls authRemoteDataSource.signInWithGoogle()
       ↓
Appwrite SDK opens OAuth consent screen
       ↓
User logs in and grants permissions
       ↓
Browser redirects to easytranslate://oauth2callback
       ↓
App receives callback and session is created
       ↓
_syncUserProfile() creates/updates user in database
       ↓
UserModel returned and cached
       ↓
User is logged in ✅
```

### Step 4: Test OAuth Implementation

```dart
// In your auth bloc or test
try {
  // This will open browser for OAuth flow
  final user = await authRemoteDataSource.signInWithGoogle();
  print('User signed in: ${user.email}');
  print('Provider: ${user.provider}');
  print('Premium: ${user.isPremium}');
} catch (e) {
  print('Sign-in failed: $e');
}
```

## 📝 Files Được Tạo/Sửa

### Authentication & Core
| File | Loại | Mô Tả |
|------|------|-------|
| `lib/core/config/appwrite_config.dart` | ✨ Tạo mới | Appwrite client initialization |
| `lib/core/services/appwrite_service.dart` | ✨ Tạo mới | Appwrite service wrapper |
| `lib/features/auth/data/datasources/auth_remote_datasource.dart` | 🔧 Sửa | Google/Apple OAuth 2.0 implementation |
| `lib/features/auth/data/datasources/user_profile_datasource.dart` | ✨ Tạo mới | User profile database CRUD operations |
| `lib/features/auth/data/datasources/user_preferences_datasource.dart` | ✨ Tạo mới | User preferences storage and retrieval |
| `lib/features/auth/domain/entities/user_entity.dart` | 🔧 Sửa | Extended with bio, avatarUrl, createdAt, updatedAt |
| `lib/features/auth/di/auth_injection.dart` | 🔧 Sửa | Added UserProfileDataSource & UserPreferencesDataSource |
| `lib/features/settings/presentation/pages/settings_page.dart` | 🔧 Sửa | Added logout button with confirmation dialog |

### Legacy
| File | Loại | Mô Tả |
|------|------|-------|
| `pubspec.yaml` | 🔧 Sửa | Xóa Firebase, thêm Appwrite |
| `lib/main.dart` | 🔧 Sửa | Khởi tạo Appwrite thay Firebase |
| `lib/features/forgot_password/di/forgot_password_injection.dart` | 🔧 Sửa | Update DI |
| `lib/features/forgot_password/data/datasources/forgot_password_remote_datasource.dart` | 🔧 Sửa | Sử dụng Appwrite |
| `FIREBASE_SETUP_GUIDE.md` | ❌ Lỗi thời | Firebase guide (không cần nữa) |

## ⚠️ Known Issues & TODOs

### OAuth Implementation
- [x] Google Sign-In with OAuth 2.0 ✅
- [ ] Facebook Sign-In with OAuth 2.0
- [x] Apple Sign-In with OAuth 2.0 ✅

### User Profile Management
- [x] User profile database operations ✅
- [x] User preferences storage ✅
- [x] Logout button in Settings ✅
- [ ] Custom avatar upload UI
- [ ] Profile editing UI

### Password Reset
- [ ] Implement password reset email (sendRecovery)
- [ ] Implement password reset update (recoveryUpdate)
- [ ] Implement email verification

### Real-time Features
- [ ] Implement authStateChanges using Appwrite Realtime
- [ ] Setup real-time database listeners
- [ ] Implement offline sync

## 🔗 References

- [Appwrite Documentation](https://appwrite.io/docs)
- [Appwrite Flutter SDK](https://pub.dev/packages/appwrite)
- [Appwrite Authentication](https://appwrite.io/docs/client-sdks/web)
- [Appwrite OAuth](https://appwrite.io/docs/client-sdks/web#oauth2)
- [Appwrite Realtime](https://appwrite.io/docs/client-sdks/web#realtime)

## 🚀 Next Steps

1. Setup Appwrite server (Cloud hoặc Self-hosted)
2. Cấu hình Appwrite credentials trong `appwrite_config.dart`
3. Tạo collections trong Appwrite Database
4. Test authentication flows
5. Implement OAuth 2.0 providers (nếu cần)
6. Setup email verification và password reset

## 💡 Tips

- Luôn check `AppwriteService.isInitialized` trước khi sử dụng Appwrite
- Dùng `AppwriteService.debugPrintStatus()` để debug
- Appwrite errors được wrap trong `AppwriteException`
- Tất cả datasources đã có Appwrite initialization check

