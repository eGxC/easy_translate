# Premium Feature - Clean Architecture Implementation

## Overview

This document describes the complete clean architecture implementation for the Premium/In-App Purchase feature in the Easy Translate app.

## Architecture Layers

The Premium feature follows Clean Architecture principles with three main layers:

### 1. Domain Layer (`domain/`)

The domain layer contains business logic and is independent of any framework or external dependencies.

#### Entities (`domain/entities/`)

- **`premium_plan_entity.dart`**: Represents a premium subscription plan
  - Product ID, name, description
  - Price information (formatted price, amount in micros, currency code)
  - Plan type (monthly, yearly, lifetime)
  - Display flags (isPopular, savings)
  - Features list

- **`subscription_status_entity.dart`**: Represents user's subscription status
  - Premium status (isPremium)
  - Active product information
  - Subscription type and dates
  - Auto-renewal status
  - Grace period and trial period flags
  - Helper methods: `isExpired`, `isExpiringSoon`, `daysUntilExpiration`

#### Repository Interface (`domain/repositories/`)

- **`premium_repository.dart`**: Abstract repository defining the contract
  - `getPremiumPlans()`: Get available plans from the store
  - `purchasePremium(productId)`: Purchase a plan
  - `restorePurchases()`: Restore previous purchases
  - `getSubscriptionStatus()`: Get current subscription status
  - `cancelSubscription()`: Provide cancellation instructions
  - `isPurchaseAvailable()`: Check if IAP is available
  - `completePurchase(purchaseId)`: Complete a pending purchase

#### Use Cases (`domain/usecases/`)

Each use case implements a single business operation:

1. **`get_premium_plans.dart`**: Fetch available premium plans
   - Parameters: `NoParams`
   - Returns: `List<PremiumPlanEntity>`

2. **`purchase_premium.dart`**: Purchase a premium plan
   - Parameters: `PurchasePremiumParams(productId)`
   - Returns: `SubscriptionStatusEntity`
   - Validates product ID before purchase

3. **`restore_purchases.dart`**: Restore previous purchases
   - Parameters: `NoParams`
   - Returns: `SubscriptionStatusEntity`

4. **`get_subscription_status.dart`**: Get current subscription status
   - Parameters: `NoParams`
   - Returns: `SubscriptionStatusEntity`

5. **`cancel_subscription.dart`**: Get cancellation instructions
   - Parameters: `NoParams`
   - Returns: `void` (or failure with instructions)

### 2. Data Layer (`data/`)

The data layer implements the domain layer contracts and handles external data sources.

#### Models (`data/models/`)

- **`premium_plan_model.dart`**: Extends `PremiumPlanEntity`
  - `fromProductDetails()`: Convert from `in_app_purchase` ProductDetails
  - `fromJson()` / `toJson()`: JSON serialization
  - Helper methods for extracting plan info from product IDs
  - Automatic price parsing and currency handling

- **`subscription_status_model.dart`**: Extends `SubscriptionStatusEntity`
  - `fromJson()` / `toJson()`: JSON serialization for caching
  - `fromEntity()`: Convert from entity
  - Overrides `copyWith()` for state updates

#### Data Source (`data/datasources/`)

- **`premium_datasource.dart`**: Handles in-app purchase operations
  - Uses `in_app_purchase` package
  - Platform-specific handling (iOS/Android)
  - Purchase stream listener for real-time updates
  - Subscription status persistence via SharedPreferences

  **Key Methods:**
  - `isPurchaseAvailable()`: Check if IAP is supported
  - `getPremiumPlans()`: Query products from store
  - `purchasePremium()`: Initiate purchase flow
  - `restorePurchases()`: Restore past purchases
  - `getSubscriptionStatus()`: Load status from cache
  - `completePurchase()`: Complete pending purchase

  **Features:**
  - Completer-based purchase flow for async handling
  - Automatic purchase completion
  - Subscription expiration calculation
  - Platform detection (iOS/Android)

#### Repository Implementation (`data/repositories/`)

- **`premium_repository_impl.dart`**: Implements `PremiumRepository`
  - Delegates to `PremiumDataSource`
  - Error handling and conversion to `Failure` types
  - IAP availability checks
  - Custom `PremiumFailure` type for premium-specific errors

### 3. Presentation Layer (`presentation/`)

The presentation layer handles UI and state management using BLoC pattern.

#### BLoC (`presentation/bloc/`)

- **`premium_event.dart`**: Events that trigger state changes
  - `LoadPremiumPlans`: Load available plans
  - `PurchasePremiumPlan(productId)`: Purchase a plan
  - `RestorePremiumPurchases`: Restore purchases
  - `LoadSubscriptionStatus`: Load subscription status
  - `CancelPremiumSubscription`: Show cancellation info
  - `CheckPurchaseAvailability`: Check IAP availability

- **`premium_state.dart`**: States representing different UI states
  - `PremiumInitial`: Initial state
  - `PremiumLoading`: Loading data
  - `PremiumPlansLoaded`: Plans loaded successfully
  - `SubscriptionStatusLoaded`: Status loaded
  - `PurchaseInProgress`: Purchase processing
  - `PurchaseSuccess`: Purchase completed
  - `RestoreInProgress`: Restore in progress
  - `RestoreSuccess`: Restore completed
  - `PurchaseNotAvailable`: IAP not available
  - `PremiumError`: Error occurred
  - `CancellationInfo`: Cancellation instructions

- **`premium_bloc.dart`**: Business logic controller
  - Connects use cases with UI events
  - Manages state transitions
  - Error handling with user-friendly messages
  - Automatic subscription status loading with plans

#### Pages (`presentation/pages/`)

- **`premium_page.dart`**: Main premium subscription UI
  - BLoC integration with `BlocProvider` and `BlocConsumer`
  - Dynamic plan cards based on loaded plans
  - Purchase flow with loading states
  - Restore purchases functionality
  - Subscription status display for premium users
  - Cancellation instructions dialog
  - Success/error snackbar notifications

### 4. Dependency Injection (`di/`)

- **`premium_injection.dart`**: Injectable module
  - All dependencies registered via `@injectable` annotations
  - Automatic registration through code generation
  - No manual registration needed

## Data Flow

### Purchase Flow

1. User taps "Subscribe" button
2. UI dispatches `PurchasePremiumPlan(productId)` event
3. BLoC calls `PurchasePremium` use case
4. Use case validates and calls repository
5. Repository calls data source
6. Data source initiates IAP with `in_app_purchase` package
7. Purchase stream receives updates
8. Status saved to SharedPreferences
9. BLoC emits `PurchaseSuccess` state
10. UI shows success message and updates

### Restore Flow

1. User taps "Restore Purchases"
2. UI dispatches `RestorePremiumPurchases` event
3. BLoC calls `RestorePurchases` use case
4. Repository calls data source
5. Data source calls `restorePurchases()` on IAP
6. Purchase stream receives restored purchases
7. Most recent purchase saved to SharedPreferences
8. BLoC emits `RestoreSuccess` state
9. UI shows success message

### Load Plans Flow

1. Page loads, automatically dispatches `LoadPremiumPlans`
2. BLoC calls `GetPremiumPlans` use case
3. Repository queries product details from store
4. Plans converted to `PremiumPlanModel`
5. Also loads subscription status in parallel
6. BLoC emits `PremiumPlansLoaded` state
7. UI displays plans and subscription status

## Key Features

### 1. Clean Separation of Concerns
- Domain layer is pure Dart, no Flutter dependencies
- Data layer handles all external dependencies
- Presentation layer only deals with UI

### 2. Platform Support
- iOS: Uses `in_app_purchase_storekit`
- Android: Uses `in_app_purchase_android`
- Automatic platform detection and handling

### 3. Error Handling
- All operations return `Either<Failure, Success>`
- Specific failure types for different errors
- User-friendly error messages

### 4. State Management
- BLoC pattern for predictable state changes
- Reactive UI updates
- Loading states for better UX

### 5. Persistence
- Subscription status cached in SharedPreferences
- Survives app restarts
- Automatic expiration checking

### 6. Product Configuration
- Product IDs from `AppConfig.premiumProductIds`
- Easy to update product IDs
- Support for monthly, yearly, and lifetime plans

## Configuration

### Product IDs (in `app_config.dart`)

```dart
static const List<String> premiumProductIds = [
  'com.vibestudio.easytranslate.premium.monthly',
  'com.vibestudio.easytranslate.premium.yearly',
  'com.vibestudio.easytranslate.premium.lifetime',
];
```

### Premium Features (in `app_config.dart`)

```dart
static const List<String> premiumFeatures = [
  'Unlimited translations',
  'Offline translation',
  'Camera translation',
  'Document translation',
  'Ad-free experience',
  'Priority support',
];
```

## Testing Considerations

### Unit Tests Needed

1. **Use Cases**: Test validation and repository calls
2. **Repository**: Test data source delegation and error handling
3. **Data Source**: Mock IAP package, test purchase flow
4. **BLoC**: Test event handling and state emissions
5. **Models**: Test JSON serialization and conversion

### Integration Tests Needed

1. End-to-end purchase flow
2. Restore purchases flow
3. Subscription status persistence
4. Error scenarios (network failure, user cancellation)

## Future Enhancements

1. **Receipt Validation**: Add server-side receipt validation
2. **Analytics**: Track purchase events
3. **A/B Testing**: Test different pricing strategies
4. **Promotional Offers**: Support for introductory pricing
5. **Subscription Management**: In-app subscription management
6. **Family Sharing**: Support for iOS family sharing
7. **Promo Codes**: Support for promotional codes

## Dependencies

```yaml
dependencies:
  # In-app purchase
  in_app_purchase: ^3.1.11
  in_app_purchase_android: ^0.3.0+15
  in_app_purchase_storekit: ^0.3.6+5

  # State management
  flutter_bloc: ^8.1.3

  # Dependency injection
  injectable: ^2.3.2
  get_it: ^7.6.4

  # Functional programming
  dartz: ^0.10.1

  # Data persistence
  shared_preferences: ^2.2.2
```

## File Structure

```
lib/features/premium/
├── domain/
│   ├── entities/
│   │   ├── premium_plan_entity.dart
│   │   └── subscription_status_entity.dart
│   ├── repositories/
│   │   └── premium_repository.dart
│   └── usecases/
│       ├── cancel_subscription.dart
│       ├── get_premium_plans.dart
│       ├── get_subscription_status.dart
│       ├── purchase_premium.dart
│       └── restore_purchases.dart
├── data/
│   ├── datasources/
│   │   └── premium_datasource.dart
│   ├── models/
│   │   ├── premium_plan_model.dart
│   │   └── subscription_status_model.dart
│   └── repositories/
│       └── premium_repository_impl.dart
├── presentation/
│   ├── bloc/
│   │   ├── premium_bloc.dart
│   │   ├── premium_event.dart
│   │   └── premium_state.dart
│   └── pages/
│       └── premium_page.dart
└── di/
    └── premium_injection.dart
```

## Usage Example

```dart
// Navigate to premium page
Navigator.pushNamed(context, AppConstants.routePremium);

// Or directly with MaterialPageRoute
Navigator.push(
  context,
  MaterialPageRoute(builder: (context) => const PremiumPage()),
);
```

## Important Notes

1. **App Store Setup Required**: Configure products in App Store Connect (iOS) and Google Play Console (Android)
2. **Testing**: Use sandbox accounts for testing purchases
3. **Receipt Validation**: Consider implementing server-side validation for production
4. **Regional Pricing**: Prices are automatically localized by the store
5. **Subscription Management**: Users manage subscriptions through their device settings

---

**Last Updated**: 2026-01-06
**Author**: Claude AI Assistant
**Architecture Pattern**: Clean Architecture + BLoC
