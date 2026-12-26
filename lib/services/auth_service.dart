import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_config.dart';
import 'api_helper.dart';

class AuthService {
  final String _loginUrl = '${ApiConfig.baseUrl}${ApiConfig.loginEndpoint}';
  final String _logoutUrl = '${ApiConfig.baseUrl}${ApiConfig.logoutEndpoint}';

  String _extractToken(dynamic decoded) {
    if (decoded is! Map) return '';
    for (final key in ['access_token', 'token']) {
      final value = decoded[key];
      if (value != null && value.toString().isNotEmpty) {
        return value.toString();
      }
    }
    final data = decoded['data'];
    if (data is Map) {
      for (final key in ['access_token', 'token']) {
        final value = data[key];
        if (value != null && value.toString().isNotEmpty) {
          return value.toString();
        }
      }
    }
    return '';
  }

  Future<String> login({
    required String email,
    required String password,
  }) async {
    final response = await ApiHelper.wrap(
      http.post(
        Uri.parse(_loginUrl),
        headers: await ApiHelper.getHeaders(withAuth: false),
        body: jsonEncode({'email': email, 'password': password}),
      ),
      _loginUrl,
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final decoded = ApiHelper.decodeJson(response.body);
      final token = _extractToken(decoded);
      if (token.isEmpty) {
        throw Exception('Token tidak ditemukan pada respons login.');
      }
      await ApiHelper.storage.write(key: ApiHelper.tokenKey, value: token);
      return token;
    }

    throw Exception(
      ApiHelper.extractError(response, 'Gagal login', url: _loginUrl),
    );
  }

  Future<void> logout() async {
    try {
      await http
          .post(Uri.parse(_logoutUrl), headers: await ApiHelper.getHeaders())
          .timeout(const Duration(seconds: 5));
    } catch (_) {}
    await ApiHelper.storage.delete(key: ApiHelper.tokenKey);
  }

  Future<String?> getToken() => ApiHelper.storage.read(key: ApiHelper.tokenKey);
}