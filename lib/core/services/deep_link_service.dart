import 'package:flutter/foundation.dart';
import 'package:uni_links/uni_links.dart';
import 'dart:async';

/// Deep Link Model for password reset
class PasswordResetLink {
  final String userId;
  final String secret;

  PasswordResetLink({
    required this.userId,
    required this.secret,
  });

  factory PasswordResetLink.fromUri(Uri uri) {
    final userId = uri.queryParameters['userId'] ?? '';
    final secret = uri.queryParameters['secret'] ?? '';

    if (userId.isEmpty || secret.isEmpty) {
      throw Exception('Invalid reset link: missing userId or secret');
    }

    return PasswordResetLink(userId: userId, secret: secret);
  }

  @override
  String toString() => 'PasswordResetLink(userId: $userId, secret: ${secret.length > 8 ? secret.substring(0, 8) : secret}...)';
}

/// Service to handle deep links and URL callbacks
class DeepLinkService {
  static final DeepLinkService _instance = DeepLinkService._internal();

  factory DeepLinkService() {
    return _instance;
  }

  DeepLinkService._internal();

  final _resetLinkController = StreamController<PasswordResetLink>.broadcast();
  StreamSubscription? _deepLinkSubscription;

  /// Stream of password reset links
  Stream<PasswordResetLink> get resetLinkStream => _resetLinkController.stream;

  /// Initialize deep link listening
  Future<void> initialize() async {
    try {
      // Listen to deep links
      _deepLinkSubscription = linkStream.listen(
        (String? link) {
          if (link != null) {
            _handleDeepLink(link);
          }
        },
        onError: (err) {
          debugPrint('❌ Deep link error: $err');
        },
      );

      // Check initial link if app was opened via link
      try {
        final initialLink = await getInitialLink();
        if (initialLink != null) {
          _handleDeepLink(initialLink);
        }
      } catch (e) {
        debugPrint('⚠️ Could not get initial link: $e');
      }

      debugPrint('✅ Deep link service initialized');
    } catch (e) {
      debugPrint('❌ Failed to initialize deep link service: $e');
    }
  }

  /// Handle incoming deep links
  void _handleDeepLink(String link) {
    try {
      debugPrint('📲 Deep link received: $link');

      final uri = Uri.parse(link);

      // Handle password reset links
      if (uri.scheme == 'easytranslate' && uri.host == 'reset-password') {
        final resetLink = PasswordResetLink.fromUri(uri);
        _resetLinkController.add(resetLink);
        debugPrint('✅ Password reset link parsed: $resetLink');
      } else {
        debugPrint('⚠️ Unknown deep link: $link');
      }
    } catch (e) {
      debugPrint('❌ Error handling deep link: $e');
      _resetLinkController.addError(e);
    }
  }

  /// Cleanup resources
  void dispose() {
    _deepLinkSubscription?.cancel();
    _resetLinkController.close();
  }
}
