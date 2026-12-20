import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/exercise_model.dart';
import 'auth_service.dart';

class ApiService {
  static const String _baseUrl = 'https://dummyjson.com/products?limit=20';

  static Future<List<ExerciseModel>> fetchItems() async {
    final String? token = await AuthService.getToken();

    final Map<String, String> headers = {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };

    final response = await http.get(
      Uri.parse(_baseUrl),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      final List<dynamic> listJson = data['products'] ?? [];

      return listJson
          .map((item) => ExerciseModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception('Gagal memuat data (${response.statusCode})');
    }
  }
}