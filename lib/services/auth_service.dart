import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class AuthService {
  static const String _loginUrl = 'https://dummyjson.com/auth/login';
  static const String _tokenKey = 'access_token';
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  static Future<String> login({
    required String username,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse(_loginUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'username': username,
        'password': password,
      }),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      final String? token =
      (data['accessToken'] ?? data['access_token'])?.toString();

      if (token == null || token.isEmpty) {
        throw Exception('Token login tidak ditemukan di respons API');
      }

      await _storage.write(key: _tokenKey, value: token);
      return token;
    } else {
      throw Exception('Login gagal (${response.statusCode})');
    }
  }

  static Future<String?> getToken() async {
    return _storage.read(key: _tokenKey);
  }

  static Future<void> logout() async {
    await _storage.delete(key: _tokenKey);
  }
}