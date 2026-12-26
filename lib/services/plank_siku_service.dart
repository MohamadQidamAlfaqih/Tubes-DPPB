import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/plank_siku_model.dart';
import 'api_config.dart';
import 'api_helper.dart';

class PlankSikuService {
  final String _url = '${ApiConfig.baseUrl}${ApiConfig.plankSikuEndpoint}';

  Future<List<PlankSikuModel>> getAll() async {
    final response = await ApiHelper.wrap(
      http.get(Uri.parse(_url), headers: await ApiHelper.getHeaders()),
      _url,
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      final list = ApiHelper.extractList(ApiHelper.decodeJson(response.body));
      return list.map(PlankSikuModel.fromJson).toList();
    }
    throw Exception(
      ApiHelper.extractError(
        response,
        'Gagal memuat data Plank Siku',
        url: _url,
      ),
    );
  }

  Future<PlankSikuModel> getById(int id) async {
    final detailUrl = '$_url/$id';
    final response = await ApiHelper.wrap(
      http.get(Uri.parse(detailUrl), headers: await ApiHelper.getHeaders()),
      detailUrl,
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      return PlankSikuModel.fromJson(
        ApiHelper.extractMap(ApiHelper.decodeJson(response.body)),
      );
    }
    throw Exception(
      ApiHelper.extractError(
        response,
        'Gagal memuat detail Plank Siku',
        url: detailUrl,
      ),
    );
  }

  Future<PlankSikuModel> create(PlankSikuModel model) async {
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
      return PlankSikuModel.fromJson(
        ApiHelper.extractMap(ApiHelper.decodeJson(response.body)),
      );
    }
    throw Exception(
      ApiHelper.extractError(
        response,
        'Gagal menambah data Plank Siku',
        url: _url,
      ),
    );
  }

  Future<PlankSikuModel> update(int id, PlankSikuModel model) async {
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
      return PlankSikuModel.fromJson(
        ApiHelper.extractMap(ApiHelper.decodeJson(response.body)),
      );
    }
    throw Exception(
      ApiHelper.extractError(
        response,
        'Gagal mengubah data Plank Siku',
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
        'Gagal menghapus data Plank Siku',
        url: deleteUrl,
      ),
    );
  }
}