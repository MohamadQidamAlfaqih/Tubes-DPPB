import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/jadwal_model.dart';
import 'api_config.dart';
import 'api_helper.dart';

class JadwalService {
  final String _url = '${ApiConfig.baseUrl}${ApiConfig.jadwalEndpoint}';

  Future<List<JadwalModel>> getAll() async {
    final response = await ApiHelper.wrap(
      http.get(Uri.parse(_url), headers: await ApiHelper.getHeaders()),
      _url,
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      final list = ApiHelper.extractList(ApiHelper.decodeJson(response.body));
      return list.map(JadwalModel.fromJson).toList();
    }
    throw Exception(
      ApiHelper.extractError(response, 'Gagal memuat data jadwal', url: _url),
    );
  }

  Future<JadwalModel> getById(int id) async {
    final detailUrl = '$_url/$id';
    final response = await ApiHelper.wrap(
      http.get(Uri.parse(detailUrl), headers: await ApiHelper.getHeaders()),
      detailUrl,
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      return JadwalModel.fromJson(
        ApiHelper.extractMap(ApiHelper.decodeJson(response.body)),
      );
    }
    throw Exception(
      ApiHelper.extractError(
        response,
        'Gagal memuat detail jadwal',
        url: detailUrl,
      ),
    );
  }

  Future<JadwalModel> create(JadwalModel model) async {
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
      return JadwalModel.fromJson(
        ApiHelper.extractMap(ApiHelper.decodeJson(response.body)),
      );
    }
    throw Exception(
      ApiHelper.extractError(response, 'Gagal menambah jadwal', url: _url),
    );
  }

  Future<JadwalModel> update(int id, JadwalModel model) async {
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
      return JadwalModel.fromJson(
        ApiHelper.extractMap(ApiHelper.decodeJson(response.body)),
      );
    }
    throw Exception(
      ApiHelper.extractError(
        response,
        'Gagal mengubah jadwal',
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
        'Gagal menghapus jadwal',
        url: deleteUrl,
      ),
    );
  }
}