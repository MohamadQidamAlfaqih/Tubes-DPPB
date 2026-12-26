import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/reminder_model.dart';
import 'api_config.dart';
import 'api_helper.dart';

class ReminderService {
  final String _url = '${ApiConfig.baseUrl}${ApiConfig.reminderEndpoint}';

  Future<List<ReminderModel>> getAll() async {
    final response = await ApiHelper.wrap(
      http.get(Uri.parse(_url), headers: await ApiHelper.getHeaders()),
      _url,
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      final list = ApiHelper.extractList(ApiHelper.decodeJson(response.body));
      return list.map(ReminderModel.fromJson).toList();
    }
    throw Exception(
      ApiHelper.extractError(response, 'Gagal memuat data reminder', url: _url),
    );
  }

  Future<ReminderModel> getById(int id) async {
    final detailUrl = '$_url/$id';
    final response = await ApiHelper.wrap(
      http.get(Uri.parse(detailUrl), headers: await ApiHelper.getHeaders()),
      detailUrl,
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      return ReminderModel.fromJson(
        ApiHelper.extractMap(ApiHelper.decodeJson(response.body)),
      );
    }
    throw Exception(
      ApiHelper.extractError(
        response,
        'Gagal memuat detail reminder',
        url: detailUrl,
      ),
    );
  }

  Future<ReminderModel> create(ReminderModel model) async {
    final response = await ApiHelper.wrap(
      http.post(
        Uri.parse(_url),
        headers: await ApiHelper.getHeaders(),
        body: jsonEncode(model.toJson()),
      ),
      _url,
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      if (response.body.trim().isEmpty) return model;
      return ReminderModel.fromJson(
        ApiHelper.extractMap(ApiHelper.decodeJson(response.body)),
      );
    }
    throw Exception(
      ApiHelper.extractError(response, 'Gagal menambah reminder', url: _url),
    );
  }

  Future<ReminderModel> update(int id, ReminderModel model) async {
    final updateUrl = '$_url/$id';
    final response = await ApiHelper.wrap(
      http.put(
        Uri.parse(updateUrl),
        headers: await ApiHelper.getHeaders(),
        body: jsonEncode(model.toJson()),
      ),
      updateUrl,
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      if (response.body.trim().isEmpty) return model;
      return ReminderModel.fromJson(
        ApiHelper.extractMap(ApiHelper.decodeJson(response.body)),
      );
    }
    throw Exception(
      ApiHelper.extractError(
        response,
        'Gagal mengubah reminder',
        url: updateUrl,
      ),
    );
  }

  Future<void> delete(int id) async {
    final deleteUrl = '$_url/$id';
    final response = await ApiHelper.wrap(
      http.delete(Uri.parse(deleteUrl), headers: await ApiHelper.getHeaders()),
      deleteUrl,
    );
    if (response.statusCode == 200 || response.statusCode == 204) return;
    throw Exception(
      ApiHelper.extractError(
        response,
        'Gagal menghapus reminder',
        url: deleteUrl,
      ),
    );
  }
}