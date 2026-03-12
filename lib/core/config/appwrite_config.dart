import 'package:appwrite/appwrite.dart';
import 'package:flutter/foundation.dart';
import 'dart:io';

/// Appwrite Client instance - singleton
late Client appwriteClient;

/// Appwrite Account instance for authentication
late Account appwriteAccount;

/// Appwrite Databases instance for data operations
late Databases appwriteDatabases;

/// Get Appwrite endpoint from environment or use default
String _getAppwriteEndpoint() {
  // Try environment variable first
  final envEndpoint = Platform.environment['APPWRITE_ENDPOINT'];
  if (envEndpoint != null && envEndpoint.isNotEmpty) {
    return envEndpoint;
  }

  // Development default for Appwrite Cloud Singapore
  return 'https://sgp.cloud.appwrite.io/v1';
}

/// Get Appwrite project ID from environment or use default
String _getAppwriteProjectId() {
  final envProjectId = Platform.environment['APPWRITE_PROJECT_ID'];
  if (envProjectId != null && envProjectId.isNotEmpty) {
    return envProjectId;
  }

  // Development default - Updated with actual Project ID
  return '694417d8000557f87e12';
}

/// Initialize Appwrite client with project credentials
///
/// Configuration sources (in order of priority):
/// 1. Environment variables: APPWRITE_ENDPOINT, APPWRITE_PROJECT_ID
/// 2. Default values (for development)
///
/// To configure:
/// - Set APPWRITE_PROJECT_ID in appwrite_config.dart
/// - Or set environment variables before running app
Future<void> initializeAppwrite() async {
  try {
    final String endpoint = _getAppwriteEndpoint();
    final String projectId = _getAppwriteProjectId();

    if (projectId == 'YOUR_PROJECT_ID') {
      throw Exception(
        '❌ Appwrite Project ID is not configured!\n\n'
        'Update the _getAppwriteProjectId() function in appwrite_config.dart:\n'
        '  return \'YOUR_ACTUAL_PROJECT_ID\';\n\n'
        'Get your Project ID from:\n'
        '  Cloud: https://cloud.appwrite.io/console\n'
        '  Self-hosted: https://your-server/console',
      );
    }

    // Create client instance
    appwriteClient = Client()
      .setEndpoint(endpoint)
      .setProject(projectId);

    // Allow self-signed certificates in debug mode only
    if (kDebugMode) {
      appwriteClient.setSelfSigned();
    }

    // Initialize Account service for authentication
    appwriteAccount = Account(appwriteClient);

    // Initialize Databases service for data operations
    appwriteDatabases = Databases(appwriteClient);

    debugPrint('✅ Appwrite initialized');
    debugPrint('   Endpoint: $endpoint');
    debugPrint('   Project: ${projectId.substring(0, projectId.length > 8 ? 8 : projectId.length)}...');
  } catch (e) {
    debugPrint('❌ Appwrite initialization failed: $e');
    rethrow;
  }
}

/// Check if Appwrite client is initialized
bool isAppwriteInitialized() {
  try {
    return appwriteClient != null;
  } catch (e) {
    return false;
  }
}

/// Get Appwrite client with safety check
Client getAppwriteClient() {
  if (!isAppwriteInitialized()) {
    throw Exception(
      'Appwrite client not initialized. '
      'Make sure initializeAppwrite() is called in main()',
    );
  }
  return appwriteClient;
}

/// Get Appwrite Account instance with safety check
Account getAppwriteAccount() {
  if (!isAppwriteInitialized()) {
    throw Exception(
      'Appwrite client not initialized. '
      'Make sure initializeAppwrite() is called in main()',
    );
  }
  return appwriteAccount;
}

/// Get Appwrite Databases instance with safety check
Databases getAppwriteDatabases() {
  if (!isAppwriteInitialized()) {
    throw Exception(
      'Appwrite client not initialized. '
      'Make sure initializeAppwrite() is called in main()',
    );
  }
  return appwriteDatabases;
}
