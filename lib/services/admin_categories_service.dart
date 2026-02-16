import 'dart:convert';
import 'package:http/http.dart' as http;

import '../Configuration/app_config.dart';
import '../Configuration/app_locale.dart';
import '../models/AdminCategoriesResponse.dart';
import '../models/advertisement_model.dart';

class AdminCategoriesService {
  AdminCategoriesService({http.Client? client})
      : _client = client ?? http.Client();

  final http.Client _client;

  Map<String, String> get _headers => {
        'Accept': 'application/json',
        'language': AppLocale.language.value,
      };

  Uri _uri(String path, Map<String, String> query) {
    return Uri.parse('${AppConfig.baseUrl}/$path')
        .replace(queryParameters: query);
  }

  Future<AdminCategoriesResponse?> fetchAdminCategories(
      {required int adminId}) async {
    final url = _uri('show_admin_categories', {'adminId': adminId.toString()});

    try {
      final res = await _client
          .get(url, headers: _headers)
          .timeout(const Duration(seconds: 12));

      if (res.statusCode != 200) return null;

      final decoded = json.decode(res.body);
      if (decoded is! Map<String, dynamic>) return null;

      return AdminCategoriesResponse.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  Future<List<Advertisement>?> fetchAdvertisements(
      {required int adminId}) async {
    final url = _uri('show_advertisements', {'adminId': adminId.toString()});

    try {
      final res = await _client
          .get(url, headers: _headers)
          .timeout(const Duration(seconds: 12));
      if (res.statusCode != 200) return null;

      final decoded = json.decode(res.body);
      if (decoded is! Map<String, dynamic>) return null;

      final data = decoded['data'];
      if (data is! List) return null;

      return data
          .whereType<Map<String, dynamic>>()
          .map((e) => Advertisement.fromJson(e))
          .toList();
    } catch (_) {
      return null;
    }
  }
}
