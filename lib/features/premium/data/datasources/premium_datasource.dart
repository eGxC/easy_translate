import 'dart:async';
import 'dart:io';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:in_app_purchase_storekit/in_app_purchase_storekit.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/config/app_config.dart';
import '../models/premium_plan_model.dart';
import '../models/subscription_status_model.dart';

/// Premium DataSource
/// Handles in-app purchase operations using the in_app_purchase package
@lazySingleton
class PremiumDataSource {
  final InAppPurchase _inAppPurchase;
  final SharedPreferences _prefs;

  // Stream subscription for purchase updates
  StreamSubscription<List<PurchaseDetails>>? _purchaseSubscription;

  // Completer for purchase flow
  Completer<PurchaseDetails>? _purchaseCompleter;

  PremiumDataSource(
    this._prefs, {
    InAppPurchase? inAppPurchase,
  }) : _inAppPurchase = inAppPurchase ?? InAppPurchase.instance {
    _initializePurchaseListener();
  }

  /// Initialize purchase stream listener
  void _initializePurchaseListener() {
    // Listen to purchase updates
    _purchaseSubscription = _inAppPurchase.purchaseStream.listen(
      _handlePurchaseUpdate,
      onDone: () {
        print('Purchase stream done');
      },
      onError: (error) {
        print('Purchase stream error: $error');
        _purchaseCompleter?.completeError(error);
        _purchaseCompleter = null;
      },
    );
  }

  /// Handle purchase updates from the stream
  void _handlePurchaseUpdate(List<PurchaseDetails> purchaseDetailsList) {
    for (var purchaseDetails in purchaseDetailsList) {
      print('Purchase update: ${purchaseDetails.status}');

      // Complete the purchase completer if waiting
      if (_purchaseCompleter != null && !_purchaseCompleter!.isCompleted) {
        if (purchaseDetails.status == PurchaseStatus.purchased ||
            purchaseDetails.status == PurchaseStatus.restored) {
          _purchaseCompleter!.complete(purchaseDetails);
        } else if (purchaseDetails.status == PurchaseStatus.error) {
          _purchaseCompleter!.completeError(
            purchaseDetails.error ?? PurchaseException(code: 'unknown_error'),
          );
        } else if (purchaseDetails.status == PurchaseStatus.canceled) {
          _purchaseCompleter!.completeError(
            PurchaseException(code: 'user_canceled'),
          );
        }
      }

      // Handle pending purchases (verification needed)
      if (purchaseDetails.pendingCompletePurchase) {
        _inAppPurchase.completePurchase(purchaseDetails);
      }
    }
  }

  /// Check if in-app purchase is available
  Future<bool> isPurchaseAvailable() async {
    return await _inAppPurchase.isAvailable();
  }

  /// Get available premium plans
  Future<List<PremiumPlanModel>> getPremiumPlans() async {
    try {
      // Query product details from the store
      final Set<String> productIds = AppConfig.premiumProductIds.toSet();
      final ProductDetailsResponse response =
          await _inAppPurchase.queryProductDetails(productIds);

      if (response.error != null) {
        throw Exception('Failed to query products: ${response.error}');
      }

      if (response.productDetails.isEmpty) {
        throw Exception('No products found');
      }

      // Convert ProductDetails to PremiumPlanModel
      final plans = response.productDetails
          .map((product) => PremiumPlanModel.fromProductDetails(product))
          .toList();

      // Sort plans: Monthly, Yearly, Lifetime
      plans.sort((a, b) {
        final order = {
          PremiumPlanType.monthly: 0,
          PremiumPlanType.yearly: 1,
          PremiumPlanType.lifetime: 2,
        };
        return order[a.planType]!.compareTo(order[b.planType]!);
      });

      return plans;
    } catch (e) {
      print('Error getting premium plans: $e');
      rethrow;
    }
  }

  /// Purchase a premium plan
  Future<SubscriptionStatusModel> purchasePremium(String productId) async {
    try {
      // Get product details
      final ProductDetailsResponse response =
          await _inAppPurchase.queryProductDetails({productId});

      if (response.error != null) {
        throw Exception('Failed to query product: ${response.error}');
      }

      if (response.productDetails.isEmpty) {
        throw Exception('Product not found');
      }

      final productDetails = response.productDetails.first;

      // Create purchase completer
      _purchaseCompleter = Completer<PurchaseDetails>();

      // Initiate purchase
      final PurchaseParam purchaseParam = PurchaseParam(
        productDetails: productDetails,
      );

      // Determine if this is a subscription or non-consumable
      bool purchaseSuccess;
      if (productId.contains('lifetime')) {
        // Lifetime is a non-consumable purchase
        purchaseSuccess = await _inAppPurchase.buyNonConsumable(
          purchaseParam: purchaseParam,
        );
      } else {
        // Monthly/Yearly are subscriptions
        purchaseSuccess = await _inAppPurchase.buyNonConsumable(
          purchaseParam: purchaseParam,
        );
      }

      if (!purchaseSuccess) {
        throw Exception('Failed to initiate purchase');
      }

      // Wait for purchase to complete (with timeout)
      final purchaseDetails = await _purchaseCompleter!.future
          .timeout(const Duration(minutes: 5));

      // Save subscription status
      await _saveSubscriptionStatus(purchaseDetails);

      // Get updated status
      return await getSubscriptionStatus();
    } catch (e) {
      print('Error purchasing premium: $e');
      rethrow;
    } finally {
      _purchaseCompleter = null;
    }
  }

  /// Restore previous purchases
  Future<SubscriptionStatusModel> restorePurchases() async {
    try {
      // Restore purchases
      await _inAppPurchase.restorePurchases();

      // Get past purchases
      final purchases = await _getPastPurchases();

      if (purchases.isEmpty) {
        // No purchases found
        return const SubscriptionStatusModel(isPremium: false);
      }

      // Find the most recent active purchase
      final activePurchase = _findActivePurchase(purchases);

      if (activePurchase != null) {
        // Save subscription status
        await _saveSubscriptionStatus(activePurchase);
      }

      // Return updated status
      return await getSubscriptionStatus();
    } catch (e) {
      print('Error restoring purchases: $e');
      rethrow;
    }
  }

  /// Get current subscription status
  Future<SubscriptionStatusModel> getSubscriptionStatus() async {
    try {
      // Load from SharedPreferences
      final isPremium = _prefs.getBool('is_premium') ?? false;
      final activeProductId = _prefs.getString('active_product_id');
      final subscriptionType = _prefs.getString('subscription_type');
      final expirationDateStr = _prefs.getString('expiration_date');
      final isAutoRenewEnabled =
          _prefs.getBool('is_auto_renew_enabled') ?? false;
      final purchaseDateStr = _prefs.getString('purchase_date');
      final platform = _prefs.getString('platform');

      return SubscriptionStatusModel(
        isPremium: isPremium,
        activeProductId: activeProductId,
        subscriptionType: subscriptionType,
        expirationDate: expirationDateStr != null
            ? DateTime.parse(expirationDateStr)
            : null,
        isAutoRenewEnabled: isAutoRenewEnabled,
        purchaseDate:
            purchaseDateStr != null ? DateTime.parse(purchaseDateStr) : null,
        platform: platform,
      );
    } catch (e) {
      print('Error getting subscription status: $e');
      return const SubscriptionStatusModel(isPremium: false);
    }
  }

  /// Complete a purchase
  Future<void> completePurchase(String purchaseId) async {
    try {
      // Get past purchases to find the one to complete
      final purchases = await _getPastPurchases();
      final purchase = purchases.firstWhere(
        (p) => p.purchaseID == purchaseId,
        orElse: () => throw Exception('Purchase not found'),
      );

      await _inAppPurchase.completePurchase(purchase);
    } catch (e) {
      print('Error completing purchase: $e');
      rethrow;
    }
  }

  /// Save subscription status to SharedPreferences
  Future<void> _saveSubscriptionStatus(PurchaseDetails purchaseDetails) async {
    try {
      final productId = purchaseDetails.productID;
      final platform = Platform.isIOS ? 'ios' : 'android';

      // Determine subscription type
      String? subscriptionType;
      DateTime? expirationDate;

      if (productId.contains('monthly')) {
        subscriptionType = 'monthly';
        expirationDate = DateTime.now().add(const Duration(days: 30));
      } else if (productId.contains('yearly')) {
        subscriptionType = 'yearly';
        expirationDate = DateTime.now().add(const Duration(days: 365));
      } else if (productId.contains('lifetime')) {
        subscriptionType = 'lifetime';
        expirationDate = null; // Lifetime never expires
      }

      // Save to SharedPreferences
      await _prefs.setBool('is_premium', true);
      await _prefs.setString('active_product_id', productId);
      if (subscriptionType != null) {
        await _prefs.setString('subscription_type', subscriptionType);
      }
      if (expirationDate != null) {
        await _prefs.setString(
            'expiration_date', expirationDate.toIso8601String());
      }
      await _prefs.setString(
          'purchase_date', DateTime.now().toIso8601String());
      await _prefs.setString('platform', platform);

      // For subscriptions, check auto-renew status
      bool isAutoRenewEnabled = true; // Default to true for new purchases
      if (Platform.isAndroid &&
          purchaseDetails is GooglePlayPurchaseDetails) {
        // Check Android subscription status
        isAutoRenewEnabled =
            purchaseDetails.billingClientPurchase.isAutoRenewing;
      } else if (Platform.isIOS &&
          purchaseDetails is AppStorePurchaseDetails) {
        // iOS auto-renew status can be checked from the receipt
        // For now, default to true
        isAutoRenewEnabled = true;
      }
      await _prefs.setBool('is_auto_renew_enabled', isAutoRenewEnabled);
    } catch (e) {
      print('Error saving subscription status: $e');
      rethrow;
    }
  }

  /// Get past purchases (platform-specific)
  Future<List<PurchaseDetails>> _getPastPurchases() async {
    final purchases = <PurchaseDetails>[];

    if (Platform.isAndroid) {
      // For Android, query past purchases
      final response = await _inAppPurchase.queryProductDetails(
        AppConfig.premiumProductIds.toSet(),
      );

      // Note: Past purchases are delivered via the purchase stream
      // when restorePurchases() is called
    } else if (Platform.isIOS) {
      // For iOS, restorePurchases() triggers the purchase stream
      // with all past purchases
    }

    // For now, return empty list
    // Past purchases are handled via the purchase stream
    return purchases;
  }

  /// Find the most recent active purchase
  PurchaseDetails? _findActivePurchase(List<PurchaseDetails> purchases) {
    if (purchases.isEmpty) return null;

    // Filter for verified purchases
    final verifiedPurchases = purchases.where((p) {
      return p.status == PurchaseStatus.purchased ||
          p.status == PurchaseStatus.restored;
    }).toList();

    if (verifiedPurchases.isEmpty) return null;

    // Return the first one (most recent)
    return verifiedPurchases.first;
  }

  /// Dispose resources
  void dispose() {
    _purchaseSubscription?.cancel();
  }
}

/// Custom exception for purchase errors
class PurchaseException implements Exception {
  final String code;
  final String? message;

  PurchaseException({required this.code, this.message});

  @override
  String toString() => 'PurchaseException: $code - $message';
}
