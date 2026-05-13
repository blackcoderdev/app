import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthService {
  static const _storage = FlutterSecureStorage();

  static const _keyToken = 'vf_token';
  static const _keyMsisdn = 'vf_msisdn';

  // حفظ بيانات الجلسة
  static Future<void> saveSession(String token, String msisdn) async {
    await _storage.write(key: _keyToken, value: token);
    await _storage.write(key: _keyMsisdn, value: msisdn);
  }

  // جيب التوكن
  static Future<String?> getToken() async {
    return await _storage.read(key: _keyToken);
  }

  // جيب رقم الموبايل
  static Future<String?> getMsisdn() async {
    return await _storage.read(key: _keyMsisdn);
  }

  // هل في جلسة محفوظة؟
  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  // مسح الجلسة (Logout)
  static Future<void> logout() async {
    await _storage.deleteAll();
  }
}
