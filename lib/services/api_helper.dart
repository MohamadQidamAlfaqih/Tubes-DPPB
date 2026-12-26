import 'dart:async';
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'api_config.dart';

typedef HeaderMap = Map<String, String>;
typedef JsonMap = Map<String, dynamic>;

class ApiHelper {
  static const FlutterSecureStorage storage = FlutterSecureStorage();
  static const String tokenKey = 'access_token';

  static Future<HeaderMap> getHeaders({bool withAuth = true}) async {
    final token = withAuth ? await storage.read(key: tokenKey) : null;
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  static Future<http.Response> wrap(
      Future<http.Response> request,
      String url,
      ) async {
    try {
      return await request.timeout(ApiConfig.requestTimeout);
    } on TimeoutException {
      throw Exception('Koneksi timeout ke $url. Cek server/internet.');
    } on http.ClientException catch (e) {
      final detail = e.message.isNotEmpty ? ' (${e.message})' : '';
      throw Exception('Gagal terhubung ke $url$detail.');
    } catch (e) {
      throw Exception('Error koneksi ke $url: $e');
    }
  }

  static dynamic decodeJson(String body) {
    if (body.trim().isEmpty) {
      throw Exception('Respons server kosong.');
    }
    try {
      return jsonDecode(body);
    } on FormatException {
      throw Exception(
        'Respons server bukan JSON valid. Cek URL API di api_config.dart.',
      );
    }
  }

  static String extractError(
      http.Response response,
      String fallback, {
        String? url,
      }) {
    if (response.statusCode == 401) {
      return 'Sesi habis atau token tidak valid (401). Silakan login ulang.';
    }
    try {
      final body = jsonDecode(response.body);
      if (body is Map) {
        final errors = body['errors'];
        if (errors is Map && errors.isNotEmpty) {
          final firstValue = errors.values.first;
          if (firstValue is List && firstValue.isNotEmpty) {
            return firstValue.first.toString();
          }
          return firstValue.toString();
        }
        if (body['message'] != null) {
          return body['message'].toString();
        }
      }
    } catch (_) {}

    if (response.statusCode == 404 && url != null) {
      return 'Endpoint tidak ditemukan (404): $url';
    }
    return '$fallback (kode: ${response.statusCode})';
  }

  static List<JsonMap> extractList(dynamic decoded) {
    List<dynamic> raw = [];
    if (decoded is List) {
      raw = decoded;
    } else if (decoded is Map) {
      final data = decoded['data'];
      if (data is List) {
        raw = data;
      } else if (data is Map && data['data'] is List) {
        raw = data['data'] as List<dynamic>;
      }
    }
    return raw
        .whereType()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  static JsonMap extractMap(dynamic decoded) {
    if (decoded is Map) {
      final data = decoded['data'];
      if (data is Map) {
        return Map<String, dynamic>.from(data);
      }
      return Map<String, dynamic>.from(decoded);
    }
    throw Exception('Format respons server tidak valid.');
  }
}