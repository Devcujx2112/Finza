import 'dart:io';
import 'dart:math';

import 'package:app/src/data/local/token_storage.dart';
import 'package:device_info_plus/device_info_plus.dart';

class DeviceInfo {
  const DeviceInfo({
    required this.deviceId,
    required this.platform,
    required this.deviceName,
  });

  /// Generated once and kept in secure storage.
  final String deviceId;

  /// `ANDROID` or `IOS`.
  final String platform;
  final String deviceName;

  static Future<DeviceInfo> read([TokenStorage? storage]) async {
    final store = storage ?? SecureTokenStorage.instance;
    var id = await store.getDeviceId();
    if (id == null || id.isEmpty) {
      id = generateUuid();
      await store.saveDeviceId(id);
    }
    return DeviceInfo(
      deviceId: id,
      platform: Platform.isIOS ? 'IOS' : 'ANDROID',
      deviceName: await _deviceName(),
    );
  }

  static Future<String> _deviceName() async {
    final fallback = Platform.isIOS ? 'iPhone' : 'Android';
    try {
      final plugin = DeviceInfoPlugin();
      final name = Platform.isIOS
          ? (await plugin.iosInfo).modelName
          : (await plugin.androidInfo).model;
      return name.isEmpty ? fallback : name;
    } catch (_) {
      return fallback;
    }
  }

  /// A random (version 4) UUID.
  static String generateUuid([Random? random]) {
    final source = random ?? Random.secure();
    final bytes = List<int>.generate(16, (_) => source.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-'
        '${hex.substring(20)}';
  }
}
