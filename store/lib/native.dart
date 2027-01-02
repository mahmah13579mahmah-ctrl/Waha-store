import 'package:flutter/services.dart';

/// جسر صغير إلى كود أندرويد (MainActivity.kt).
class Native {
  static const _ch = MethodChannel('waha_store/native');

  static Future<DeviceInfo> deviceInfo() async {
    final m = Map<String, dynamic>.from(await _ch.invokeMethod('deviceInfo') as Map);
    return DeviceInfo(
      sdk: m['sdk'] as int,
      abis: List<String>.from(m['abis'] as List),
      cacheDir: m['cacheDir'] as String,
      filesDir: m['filesDir'] as String,
      storeVersionCode: m['storeVersionCode'] as int,
    );
  }

  /// رقم إصدار التطبيق المثبت، أو null إن لم يكن مثبتًا.
  static Future<int?> installedVersion(String pkg) async =>
      await _ch.invokeMethod<int>('installedVersion', {'package': pkg});

  static Future<bool> canInstall() async => await _ch.invokeMethod<bool>('canInstall') ?? false;

  static Future<void> openInstallSettings() => _ch.invokeMethod('openInstallSettings');

  static Future<void> installApk(String path) => _ch.invokeMethod('installApk', {'path': path});

  static Future<bool> openApp(String pkg) async => await _ch.invokeMethod<bool>('openApp', {'package': pkg}) ?? false;

  static Future<void> share(String text, {String title = 'مشاركة'}) =>
      _ch.invokeMethod('share', {'text': text, 'title': title});

  static Future<String> sha256(String path) async => await _ch.invokeMethod<String>('sha256', {'path': path}) ?? '';
}

class DeviceInfo {
  final int sdk;
  final List<String> abis;
  final String cacheDir;
  final String filesDir;
  final int storeVersionCode;
  const DeviceInfo({
    required this.sdk,
    required this.abis,
    required this.cacheDir,
    required this.filesDir,
    required this.storeVersionCode,
  });
}
