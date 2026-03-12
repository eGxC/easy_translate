# Language Management Feature - Clean Architecture Implementation

## Overview
Complete clean architecture implementation for the Language Management (Offline Languages) feature in the Easy Translate app. This feature allows users to download and manage offline language packs using Google ML Kit.

## Architecture Layers

### 1. Domain Layer (`lib/features/language_management/domain/`)

#### Entities
- **`offline_language_entity.dart`**: Core domain entity representing an offline language pack
  - Properties: code, name, nativeName, sizeInMB, isDownloaded, isDownloading, downloadProgress, isBundled
  - Immutable with copyWith support
  - Extends Equatable for value comparison

- **`download_progress_entity.dart`**: Entity for tracking download progress
  - Properties: languageCode, progress, status, errorMessage
  - Status enum: idle, downloading, completed, failed
  - Immutable with copyWith support

#### Repository Interface
- **`language_management_repository.dart`**: Abstract repository defining the contract
  - `getAvailableLanguages()`: Get all available languages for offline translation
  - `getDownloadedLanguages()`: Get list of downloaded languages
  - `isLanguageDownloaded(String)`: Check if specific language is downloaded
  - `downloadLanguage(String)`: Stream download progress
  - `deleteLanguage(String)`: Delete downloaded language model
  - `getTotalStorageUsed()`: Get total storage in MB
  - `isLanguageSupported(String)`: Check if language is supported

#### Use Cases
- **`get_available_languages.dart`**: Retrieve all available languages
  - Input: NoParams
  - Output: Either<Failure, List<OfflineLanguageEntity>>

- **`get_downloaded_languages.dart`**: Retrieve downloaded languages only
  - Input: NoParams
  - Output: Either<Failure, List<OfflineLanguageEntity>>

- **`download_language.dart`**: Download a language model with progress tracking
  - Input: DownloadLanguageParams (languageCode)
  - Output: Stream<Either<Failure, DownloadProgressEntity>>
  - Handles auto-download of English for pivot translations

- **`delete_language.dart`**: Remove a downloaded language model
  - Input: DeleteLanguageParams (languageCode)
  - Output: Either<Failure, bool>
  - Prevents deletion of bundled languages

- **`check_download_status.dart`**: Check download status of a language
  - Input: CheckDownloadStatusParams (languageCode)
  - Output: Either<Failure, bool>

### 2. Data Layer (`lib/features/language_management/data/`)

#### Models
- **`offline_language_model.dart`**: Data model extending OfflineLanguageEntity
  - Includes fromEntity/toEntity conversions
  - JSON serialization support for caching
  - Extends domain entity (data models ARE entities)

- **`download_progress_model.dart`**: Data model extending DownloadProgressEntity
  - Includes fromEntity/toEntity conversions
  - JSON serialization support
  - Extends domain entity

#### Data Source
- **`language_management_datasource.dart`**: Abstract and concrete implementations
  - `LanguageManagementDataSourceImpl`: Wraps OfflineTranslationService
  - Integrates with LanguageData for language metadata
  - Handles code normalization (zh-CN -> zh)
  - Auto-downloads English for non-English language pairs
  - Prevents deletion of bundled languages (en, vi)

#### Repository Implementation
- **`language_management_repository_impl.dart`**: Concrete repository
  - Implements LanguageManagementRepository interface
  - Translates data source operations to domain entities
  - Handles error mapping to Failure types
  - Manages download progress streams
  - Calculates total storage from downloaded languages

### 3. Presentation Layer (`lib/features/language_management/presentation/`)

#### BLoC (Business Logic Component)

**Events (`language_management_event.dart`):**
- `LoadAvailableLanguages`: Initial load of all languages
- `LoadDownloadedLanguages`: Load only downloaded languages
- `DownloadLanguageEvent`: Start downloading a language
- `DeleteLanguageEvent`: Delete a language
- `CheckLanguageDownloadStatus`: Check download status
- `RefreshLanguages`: Reload language list
- `FilterLanguages`: Filter by search query

**States (`language_management_state.dart`):**
- `LanguageManagementInitial`: Initial state
- `LanguageManagementLoading`: Loading state
- `LanguageManagementLoaded`: Loaded with languages, search query, download progress
  - Computed properties: filteredLanguages, downloadedLanguages, availableLanguages
  - Storage tracking: downloadedCount, totalStorageUsedMB
- `LanguageDownloading`: Download in progress with progress
- `LanguageDownloadCompleted`: Download completed
- `LanguageDownloadFailed`: Download failed with error
- `LanguageDeleteCompleted`: Delete completed
- `LanguageManagementError`: Error state with message

**BLoC (`language_management_bloc.dart`):**
- Orchestrates all use cases
- Manages download subscriptions
- Handles real-time progress updates
- Auto-refreshes after downloads complete
- Cleans up subscriptions on close
- Supports search/filter functionality

#### UI (`pages/language_management_page.dart`)
- **BLoC Pattern**: Uses BlocProvider and BlocConsumer
- **Separation**: View logic separated from business logic
- **Features**:
  - Storage usage card with progress bar
  - Search functionality with real-time filtering
  - Downloaded vs Available sections
  - Download progress indicators
  - Delete confirmation dialogs
  - Bundled language protection
  - Error handling with retry
  - Loading states

### 4. Dependency Injection (`lib/features/language_management/di/`)

**`language_management_injection.dart`**: Injectable module
- Data Source: `LanguageManagementDataSource` (lazy singleton)
- Repository: `LanguageManagementRepository` (lazy singleton)
- Use Cases: All use cases (lazy singleton)
- BLoC: `LanguageManagementBloc` (injectable, not singleton)

**Dependencies:**
- Requires: `OfflineTranslationService` (from core services)
- Provides: All language management components

## Key Features

### 1. Download Management
- Progress tracking with real-time updates
- Stream-based download progress (0.0 to 1.0)
- Auto-download of English for pivot translations
- Concurrent download support
- Subscription cleanup on cancellation

### 2. Storage Management
- Real-time storage calculation
- Size display per language (in MB)
- Total storage tracking
- Visual progress indicators

### 3. Language Filtering
- Real-time search across:
  - Language name (e.g., "Vietnamese")
  - Native name (e.g., "Tiếng Việt")
  - Language code (e.g., "vi")
- Maintains download states during filtering

### 4. Bundled Language Protection
- English and Vietnamese pre-bundled
- Cannot delete bundled languages
- Visual indicators for bundled status

### 5. Error Handling
- Failure types: CacheFailure for local operations
- User-friendly error messages
- Retry functionality
- Download failure recovery

### 6. ML Kit Integration
- Supports 59 languages
- ~30MB per language model
- Pivot translation via English
- Auto-detection of downloaded models

## Data Flow

### Loading Languages
```
UI -> BLoC -> Use Case -> Repository -> Data Source -> ML Kit Service
                                                    -> LanguageData
```

### Downloading Language
```
UI -> BLoC -> Use Case -> Repository -> Data Source -> ML Kit Service
   <- Stream updates <- Stream progress <- Stream
```

### Deleting Language
```
UI -> BLoC -> Use Case -> Repository -> Data Source -> ML Kit Service
   <- Success/Failure <- Result <- Result <- Result
```

## Testing Considerations

### Unit Tests
- Domain entities: Test equality, copyWith
- Use cases: Test with mock repository
- Repository: Test with mock data source
- Data source: Test with mock service

### Integration Tests
- End-to-end download flow
- Error handling scenarios
- Storage calculations
- Filter functionality

### Widget Tests
- UI state rendering
- User interactions
- BLoC integration
- Error display

## Migration Notes

### From Old Implementation
The previous implementation in `language_management_page.dart` was a stateful widget with:
- Direct service calls
- Mixed business and UI logic
- No separation of concerns

The new implementation provides:
- Clean separation of layers
- Testable business logic
- Reactive state management
- Proper dependency injection

### Breaking Changes
- BLoC now provides state management
- GetIt.instance used for BLoC injection
- Domain entities replace old models in UI
- Download progress handled by BLoC streams

## File Structure

```
lib/features/language_management/
├── domain/
│   ├── entities/
│   │   ├── offline_language_entity.dart
│   │   └── download_progress_entity.dart
│   ├── repositories/
│   │   └── language_management_repository.dart
│   └── usecases/
│       ├── get_available_languages.dart
│       ├── get_downloaded_languages.dart
│       ├── download_language.dart
│       ├── delete_language.dart
│       └── check_download_status.dart
├── data/
│   ├── models/
│   │   ├── offline_language_model.dart
│   │   └── download_progress_model.dart
│   ├── datasources/
│   │   └── language_management_datasource.dart
│   └── repositories/
│       └── language_management_repository_impl.dart
├── presentation/
│   ├── bloc/
│   │   ├── language_management_bloc.dart
│   │   ├── language_management_event.dart
│   │   └── language_management_state.dart
│   └── pages/
│       └── language_management_page.dart
└── di/
    └── language_management_injection.dart
```

## Dependencies

### Required Packages
- `flutter_bloc`: State management
- `get_it`: Dependency injection
- `injectable`: Code generation for DI
- `dartz`: Functional programming (Either)
- `equatable`: Value equality
- `google_mlkit_translation`: ML Kit service

### Core Dependencies
- `OfflineTranslationService`: Handles ML Kit operations
- `LanguageData`: Language metadata and configurations

## Usage Example

```dart
// In your app, the page is automatically set up with BLoC
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => const LanguageManagementPage(),
  ),
);

// BLoC is automatically created and injected
// Events are dispatched automatically on load
// User interactions trigger appropriate events
// State changes update UI reactively
```

## Future Enhancements

1. **Batch Operations**
   - Download multiple languages
   - Delete multiple languages
   - Priority queue for downloads

2. **Offline Support**
   - Cache language metadata
   - Queue downloads for later
   - Sync state across devices

3. **Advanced Features**
   - Download over WiFi only option
   - Automatic cleanup of old languages
   - Language recommendations
   - Usage statistics

4. **Performance**
   - Lazy loading for large lists
   - Download resumption
   - Background downloads

## Summary

This implementation follows clean architecture principles with:
- ✅ Separation of concerns
- ✅ Dependency inversion
- ✅ Single responsibility
- ✅ Testability
- ✅ Maintainability
- ✅ Scalability
- ✅ Reactive state management
- ✅ Proper error handling
- ✅ Stream-based async operations
