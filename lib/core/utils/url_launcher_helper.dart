import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/foundation.dart';
import 'dart:io';
import '../config/app_config.dart';

class UrlLauncherHelper {
  /// Open external URL in browser
  static Future<void> openUrl(String url) async {
    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        debugPrint('✅ Opened URL: $url');
      } else {
        debugPrint('❌ Could not launch $url');
        throw Exception('Could not launch $url');
      }
    } catch (e) {
      debugPrint('❌ Error launching URL: $e');
      rethrow;
    }
  }

  /// Send email
  static Future<void> sendEmail({
    required String email,
    String? subject,
    String? body,
  }) async {
    try {
      final emailUri = Uri(
        scheme: 'mailto',
        path: email,
        query: _encodeQueryParameters(<String, String>{
          if (subject != null) 'subject': subject,
          if (body != null) 'body': body,
        }),
      );

      if (await canLaunchUrl(emailUri)) {
        await launchUrl(emailUri);
        debugPrint('✅ Email app opened for: $email');
      } else {
        throw Exception('Could not send email to $email');
      }
    } catch (e) {
      debugPrint('❌ Error sending email: $e');
      rethrow;
    }
  }

  /// Open app store for rating
  static Future<void> openAppStore() async {
    try {
      final url = Platform.isIOS
          ? 'https://apps.apple.com/app/id${AppConfig.iosAppStoreId}'
          : 'https://play.google.com/store/apps/details?id=${AppConfig.androidPackageId}';

      await openUrl(url);
    } catch (e) {
      debugPrint('❌ Error opening app store: $e');
      rethrow;
    }
  }

  /// Encode query parameters for URL
  static String? _encodeQueryParameters(Map<String, String> params) {
    return params.entries
        .map((e) =>
            '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}')
        .join('&');
  }
}
