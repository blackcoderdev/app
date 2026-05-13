import 'dart:convert';
import 'package:http/http.dart' as http;

class VodafoneService {
  static const String baseUrl = 'https://mobile.vodafone.com.eg';

  static const Map<String, String> _baseHeaders = {
    'User-Agent': 'okhttp/4.11.0',
    'Accept': 'application/json',
    'Accept-Language': 'ar',
    'x-agent-operatingsystem': '15',
    'clientId': 'AnaVodafoneAndroid',
    'x-agent-device': 'Samsung SM-A165F',
    'x-agent-version': '2024.11.2',
    'x-agent-build': '1200',
    'digitalId': '25VT5Q5QUDYYV',
  };

  // ========== LOGIN ==========
  static Future<Map<String, dynamic>> login(
      String username, String password) async {
    final url = Uri.parse(
        '$baseUrl/auth/realms/vf-realm/protocol/openid-connect/token');

    try {
      final response = await http.post(
        url,
        headers: {
          ..._baseHeaders,
          'Content-Type': 'application/x-www-form-urlencoded',
          'silentLogin': 'false',
        },
        body: {
          'grant_type': 'password',
          'username': username,
          'password': password,
          'client_secret': '95fd95fb-7489-4958-8ae6-d31a525cd20a',
          'client_id': 'ana-vodafone-app',
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['access_token'] != null) {
        return {'success': true, 'token': data['access_token']};
      } else {
        final errorMsg =
            data['error_description'] ?? 'بيانات الدخول غلط، حاول تاني';
        return {'success': false, 'message': errorMsg};
      }
    } catch (e) {
      return {'success': false, 'message': 'مفيش اتصال بالإنترنت'};
    }
  }

  // ========== PURCHASE CARD ==========
  static Future<Map<String, dynamic>> purchaseCard({
    required String token,
    required String msisdn,
    required String cardId,
  }) async {
    final url = Uri.parse('$baseUrl/services/dxl/pom/productOrder');

    final payload = {
      'channel': {'name': 'MobileApp'},
      'orderItem': [
        {
          'action': 'insert',
          'product': {
            'id': cardId,
            'relatedParty': [
              {'id': msisdn, 'name': 'MSISDN', 'role': 'Subscriber'}
            ]
          },
          'eCode': 0
        }
      ],
      '@type': 'FakkaAndMared'
    };

    try {
      final response = await http.post(
        url,
        headers: {
          ..._baseHeaders,
          'Authorization': 'Bearer $token',
          'msisdn': msisdn,
          'Content-Type': 'application/json; charset=UTF-8',
          'api-host': 'ProductOrderingManagement',
          'useCase': 'FakkaAndMaredProduct',
          'api-version': 'v2',
        },
        body: jsonEncode(payload),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        bool success = false;

        if (data['state'] == 'Completed') success = true;
        if (data['status']?.toString().toLowerCase() == 'success') {
          success = true;
        }
        if (!success && data['orderItem'] != null) {
          for (var item in data['orderItem']) {
            if (item['state'] == 'Completed') {
              success = true;
              break;
            }
          }
        }

        if (success) {
          return {'success': true, 'data': data};
        }
        return {'success': false, 'message': 'فشلت العملية، حاول تاني'};
      } else if (response.statusCode == 400) {
        return {'success': false, 'message': 'الرصيد مش كافي'};
      } else if (response.statusCode == 429) {
        return {
          'success': false,
          'message': 'كتير أوي، استنى شوية وحاول تاني',
          'rateLimit': true
        };
      } else if (response.statusCode == 401) {
        return {'success': false, 'message': 'انتهت الجلسة، سجل دخول تاني', 'expired': true};
      } else {
        return {'success': false, 'message': 'خطأ: ${response.statusCode}'};
      }
    } catch (e) {
      return {'success': false, 'message': 'مفيش اتصال بالإنترنت'};
    }
  }
}
