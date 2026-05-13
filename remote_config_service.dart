import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:package_info_plus/package_info_plus.dart';

class RemoteConfigService {
  static final _rc = FirebaseRemoteConfig.instance;

  static Future<void> init() async {
    await _rc.setConfigSettings(RemoteConfigSettings(
      fetchTimeout: const Duration(seconds: 10),
      minimumFetchInterval: const Duration(minutes: 5),
    ));

    await _rc.setDefaults({
      'app_enabled': true,
      'min_version': '1.0.0',
      'maintenance_message': 'التطبيق تحت الصيانة، هنرجع قريباً 🔧',
      'force_update_message': 'في تحديث جديد! لازم تحدث عشان تكمل.',
      'update_url': '',
    });

    await _rc.fetchAndActivate();
  }

  // هل الأبلكيشن شغال؟
  static bool get isAppEnabled => _rc.getBool('app_enabled');

  // رسالة الصيانة
  static String get maintenanceMessage => _rc.getString('maintenance_message');

  // رسالة التحديث
  static String get forceUpdateMessage => _rc.getString('force_update_message');

  // رابط التحديث
  static String get updateUrl => _rc.getString('update_url');

  // التحقق من الإصدار
  static Future<bool> needsUpdate() async {
    final info = await PackageInfo.fromPlatform();
    final current = info.version;
    final minimum = _rc.getString('min_version');
    return _compareVersions(current, minimum) < 0;
  }

  static int _compareVersions(String v1, String v2) {
    final a = v1.split('.').map(int.parse).toList();
    final b = v2.split('.').map(int.parse).toList();
    for (int i = 0; i < 3; i++) {
      final ai = i < a.length ? a[i] : 0;
      final bi = i < b.length ? b[i] : 0;
      if (ai != bi) return ai.compareTo(bi);
    }
    return 0;
  }
}
