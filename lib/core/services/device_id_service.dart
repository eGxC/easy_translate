import 'package:device_info_plus/device_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'package:injectable/injectable.dart';
import 'dart:io';

@injectable
class DeviceIdService {
  static const String _deviceIdKey = 'device_id';
  final DeviceInfoPlugin _deviceInfo = DeviceInfoPlugin();
  final SharedPreferences _prefs;

  DeviceIdService(this._prefs);

  /// Get or generate device ID for anonymous authentication
  Future<String> getDeviceId() async {
    // Try to get existing device ID from storage
    String? deviceId = _prefs.getString(_deviceIdKey);

    if (deviceId != null && deviceId.isNotEmpty) {
      return deviceId;
    }

    // Generate new device ID based on platform
    deviceId = await _generateDeviceId();

    // Save to storage
    await _prefs.setString(_deviceIdKey, deviceId);

    return deviceId;
  }

  Future<String> _generateDeviceId() async {
    try {
      if (Platform.isAndroid) {
        final androidInfo = await _deviceInfo.androidInfo;
        // Use Android ID as base, fallback to UUID
        final androidId = androidInfo.id;
        return 'android_${androidId}_${const Uuid().v4()}';
      } else if (Platform.isIOS) {
        final iosInfo = await _deviceInfo.iosInfo;
        // Use identifierForVendor as base, fallback to UUID
        final iosId = iosInfo.identifierForVendor ?? const Uuid().v4();
        return 'ios_${iosId}_${const Uuid().v4()}';
      } else {
        // Fallback for other platforms
        return 'device_${const Uuid().v4()}';
      }
    } catch (e) {
      // If device info fails, use pure UUID
      return 'device_${const Uuid().v4()}';
    }
  }

  /// Clear device ID (for logout or reset)
  Future<void> clearDeviceId() async {
    await _prefs.remove(_deviceIdKey);
  }
}
