import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/pull_up_model.dart';
import 'api_config.dart';
import 'api_helper.dart';

class PullUpService {
  final String _url = '${ApiConfig.baseUrl}${ApiConfig.pullUpEndpoint}';

  Future<List<PullUpModel>> getAll() async {
    final response = await ApiHelper.wrap(
      http.get(Uri.parse(_url), headers: await ApiHelper.getHeaders()),
      _url,
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      final list = ApiHelper.extractList(ApiHelper.decodeJson(response.body));
      return list.map(PullUpModel.fromJson).toList();
    }
    throw Exception(
      ApiHelper.extractError(response, 'Gagal memuat data Pull Up', url: _url),
    );
  }

  Future<PullUpModel> getById(int id) async {
    final detailUrl = '$_url/$id';
    final response = await ApiHelper.wrap(
      http.get(Uri.parse(detailUrl), headers: await ApiHelper.getHeaders()),
      detailUrl,
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      return PullUpModel.fromJson(
        ApiHelper.extractMap(ApiHelper.decodeJson(response.body)),
      );
    }
    throw Exception(
      ApiHelper.extractError(
        response,
        'Gagal memuat detail Pull Up',
        url: detailUrl,
      ),
    );
  }

  Future<PullUpModel> create(PullUpModel model) async {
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
      return PullUpModel.fromJson(
        ApiHelper.extractMap(ApiHelper.decodeJson(response.body)),
      );
    }
    throw Exception(
      ApiHelper.extractError(
        response,
        'Gagal menambah data Pull Up',
        url: _url,
      ),
    );
  }

  Future<PullUpModel> update(int id, PullUpModel model) async {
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
      return PullUpModel.fromJson(
        ApiHelper.extractMap(ApiHelper.decodeJson(response.body)),
      );
    }
    throw Exception(
      ApiHelper.extractError(
        response,
        'Gagal mengubah data Pull Up',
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
        'Gagal menghapus data Pull Up',
        url: deleteUrl,
      ),
    );
  }
}