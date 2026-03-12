# EasyTranslate AI - Cấu trúc dự án

## Tổng quan kiến trúc

Dự án được xây dựng theo mô hình **Clean Architecture** với 3 layers chính:

1. **Presentation Layer** - Giao diện người dùng (UI/UX)
2. **Domain Layer** - Business logic
3. **Data Layer** - Data sources (API, Database)

## Cấu trúc thư mục chi tiết

```
easy_translate/
│
├── lib/
│   ├── core/                           # Core functionality
│   │   ├── config/                     # Configuration files
│   │   ├── constants/
│   │   │   ├── app_colors.dart         # Color palette
│   │   │   └── app_constants.dart      # App-wide constants
│   │   ├── di/                         # Dependency Injection
│   │   │   └── injection.dart          # GetIt setup
│   │   ├── errors/                     # Error handling
│   │   │   ├── exceptions.dart
│   │   │   └── failures.dart
│   │   ├── network/                    # API clients
│   │   │   ├── api_client.dart
│   │   │   └── network_info.dart
│   │   ├── router/
│   │   │   └── app_router.dart         # GoRouter configuration
│   │   ├── theme/
│   │   │   └── app_theme.dart          # Material Theme
│   │   ├── utils/                      # Helper functions
│   │   │   ├── logger.dart
│   │   │   ├── validators.dart
│   │   │   └── extensions.dart
│   │   └── widgets/                    # Common widgets
│   │       ├── custom_button.dart
│   │       ├── loading_indicator.dart
│   │       └── error_widget.dart
│   │
│   ├── features/                       # Feature modules
│   │   │
│   │   ├── onboarding/
│   │   │   └── presentation/
│   │   │       └── pages/
│   │   │           └── onboarding_page.dart
│   │   │
│   │   ├── auth/
│   │   │   ├── data/
│   │   │   │   ├── datasources/
│   │   │   │   │   ├── auth_remote_datasource.dart
│   │   │   │   │   └── auth_local_datasource.dart
│   │   │   │   ├── models/
│   │   │   │   │   └── user_model.dart
│   │   │   │   └── repositories/
│   │   │   │       └── auth_repository_impl.dart
│   │   │   ├── domain/
│   │   │   │   ├── entities/
│   │   │   │   │   └── user.dart
│   │   │   │   ├── repositories/
│   │   │   │   │   └── auth_repository.dart
│   │   │   │   └── usecases/
│   │   │   │       ├── login.dart
│   │   │   │       ├── register.dart
│   │   │   │       └── logout.dart
│   │   │   └── presentation/
│   │   │       ├── bloc/
│   │   │       │   ├── auth_bloc.dart
│   │   │       │   ├── auth_event.dart
│   │   │       │   └── auth_state.dart
│   │   │       ├── pages/
│   │   │       │   ├── login_page.dart
│   │   │       │   └── register_page.dart
│   │   │       └── widgets/
│   │   │           ├── login_form.dart
│   │   │           └── social_login_buttons.dart
│   │   │
│   │   ├── home/
│   │   │   └── presentation/
│   │   │       └── pages/
│   │   │           └── home_page.dart
│   │   │
│   │   ├── text_translation/
│   │   │   ├── data/
│   │   │   │   ├── datasources/
│   │   │   │   │   ├── translation_remote_datasource.dart
│   │   │   │   │   └── translation_local_datasource.dart
│   │   │   │   ├── models/
│   │   │   │   │   ├── translation_model.dart
│   │   │   │   │   └── language_model.dart
│   │   │   │   └── repositories/
│   │   │   │       └── translation_repository_impl.dart
│   │   │   ├── domain/
│   │   │   │   ├── entities/
│   │   │   │   │   ├── translation.dart
│   │   │   │   │   └── language.dart
│   │   │   │   ├── repositories/
│   │   │   │   │   └── translation_repository.dart
│   │   │   │   └── usecases/
│   │   │   │       ├── translate_text.dart
│   │   │   │       ├── detect_language.dart
│   │   │   │       └── get_supported_languages.dart
│   │   │   └── presentation/
│   │   │       ├── bloc/
│   │   │       │   ├── translation_bloc.dart
│   │   │       │   ├── translation_event.dart
│   │   │       │   └── translation_state.dart
│   │   │       ├── pages/
│   │   │       │   └── text_translation_page.dart
│   │   │       └── widgets/
│   │   │           ├── language_selector.dart
│   │   │           ├── translation_input.dart
│   │   │           └── translation_output.dart
│   │   │
│   │   ├── voice_translation/
│   │   │   ├── data/
│   │   │   ├── domain/
│   │   │   └── presentation/
│   │   │       └── pages/
│   │   │           └── voice_translation_page.dart
│   │   │
│   │   ├── camera_translation/
│   │   │   ├── data/
│   │   │   ├── domain/
│   │   │   └── presentation/
│   │   │       └── pages/
│   │   │           └── camera_translation_page.dart
│   │   │
│   │   ├── ar_subtitle/
│   │   │   ├── data/
│   │   │   ├── domain/
│   │   │   └── presentation/
│   │   │       └── pages/
│   │   │           └── ar_subtitle_page.dart
│   │   │
│   │   ├── history/
│   │   │   ├── data/
│   │   │   ├── domain/
│   │   │   └── presentation/
│   │   │       └── pages/
│   │   │           └── history_page.dart
│   │   │
│   │   ├── phrasebook/
│   │   │   ├── data/
│   │   │   ├── domain/
│   │   │   └── presentation/
│   │   │       └── pages/
│   │   │           └── phrasebook_page.dart
│   │   │
│   │   ├── settings/
│   │   │   ├── data/
│   │   │   ├── domain/
│   │   │   └── presentation/
│   │   │       └── pages/
│   │   │           └── settings_page.dart
│   │   │
│   │   └── premium/
│   │       ├── data/
│   │       ├── domain/
│   │       └── presentation/
│   │           └── pages/
│   │               └── premium_page.dart
│   │
│   └── main.dart                       # App entry point
│
├── assets/
│   ├── images/                         # Image assets
│   ├── icons/                          # Icon assets
│   └── lottie/                         # Lottie animations
│
├── design/                             # UI/UX design files
│   ├── onboarding_easytranslate_ai/
│   ├── đăng_nhập_/_đăng_ký_easytranslate_ai_1/
│   ├── màn_hình_chính_easytranslate_ai/
│   ├── dịch_văn_bản_1/
│   ├── dịch_giọng_nói_&_hội_thoại/
│   ├── ar_camera_translator_&_subtitle_1/
│   └── ...
│
├── test/                               # Unit & Widget tests
│   ├── core/
│   └── features/
│
├── pubspec.yaml                        # Dependencies
├── analysis_options.yaml               # Lint rules
└── README.md                           # Documentation
```

## Layer Responsibilities

### 1. Presentation Layer
- **Bloc/Cubit**: State management
- **Pages**: Full screen UI
- **Widgets**: Reusable UI components
- **Responsibilities**: UI logic, user interactions, display data

### 2. Domain Layer
- **Entities**: Core business models
- **Repositories**: Abstract interfaces
- **UseCases**: Business logic operations
- **Responsibilities**: Business rules, independent of external frameworks

### 3. Data Layer
- **Models**: Data Transfer Objects (DTOs)
- **DataSources**: API calls, local storage
- **Repositories**: Implementation of domain repositories
- **Responsibilities**: Data fetching, caching, persistence

## Dependency Flow

```
Presentation → Domain → Data
     ↓           ↓         ↓
   Bloc    UseCases  Repository Impl
     ↓           ↓         ↓
  Widgets   Entities  DataSources
```

## Key Design Patterns

1. **Repository Pattern**: Abstract data sources
2. **BLoC Pattern**: State management
3. **Dependency Injection**: GetIt + Injectable
4. **Factory Pattern**: Object creation
5. **Observer Pattern**: Stream-based communication

## Coding Conventions

### File Naming
- Snake case: `user_repository.dart`
- Classes: PascalCase `UserRepository`
- Private: `_privateMethod()`

### Folder Structure
- Features are isolated
- Each feature has own layers
- Shared code in `core/`

### Import Order
1. Dart libraries
2. Flutter libraries
3. Package libraries
4. Relative imports

```dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../domain/entities/user.dart';
```

## State Management với BLoC

```dart
// Event
abstract class AuthEvent {}
class LoginRequested extends AuthEvent {
  final String email;
  final String password;
  LoginRequested(this.email, this.password);
}

// State
abstract class AuthState {}
class AuthInitial extends AuthState {}
class AuthLoading extends AuthState {}
class AuthSuccess extends AuthState {
  final User user;
  AuthSuccess(this.user);
}
class AuthFailure extends AuthState {
  final String message;
  AuthFailure(this.message);
}

// BLoC
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginUseCase loginUseCase;

  AuthBloc(this.loginUseCase) : super(AuthInitial()) {
    on<LoginRequested>(_onLoginRequested);
  }

  Future<void> _onLoginRequested(
    LoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final result = await loginUseCase(event.email, event.password);
    result.fold(
      (failure) => emit(AuthFailure(failure.message)),
      (user) => emit(AuthSuccess(user)),
    );
  }
}
```

## Testing Strategy

```
test/
├── unit/              # Business logic tests
├── widget/            # UI component tests
└── integration/       # E2E tests
```

## Next Steps

1. Implement business logic cho các features
2. Integrate translation APIs
3. Setup local database (Hive)
4. Implement state management với BLoC
5. Add unit tests
6. Optimize performance
7. Add error handling
8. Documentation

---

Created by VIBEStudio - Vũ Quang Thịnh
