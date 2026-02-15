import 'dart:convert';
import 'package:http/http.dart' as http;

import '../Configuration/app_config.dart';
import '../Configuration/app_locale.dart';
import '../models/SubCategoryResponse.dart';

class SubCategoryService {
  SubCategoryService({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;

  Uri _uri(String path, Map<String, String> query) {
    // AppConfig.baseUrl = https://menu.sy/user_api
    final base = Uri.parse(AppConfig.baseUrl);
    return base.replace(
      path: base.path.endsWith('/')
          ? '${base.path}${path.replaceFirst('/', '')}'
          : '${base.path}${path.startsWith('/') ? path : '/$path'}',
      queryParameters: query,
    );
  }

  Future<SubCategoryResponse?> fetchSubCategories({required int masterId}) async {
    if (masterId <= 0) return null;

    final url = _uri('/show_master_categories', {
      'masterId': masterId.toString(),
    });

    try {
      final response = await _client
          .get(
        url,
        headers: {
          'Accept': 'application/json',
          'language': AppLocale.language.value, // ✅ لغة موحدة
        },
      )
          .timeout(const Duration(seconds: 12));

      if (response.statusCode != 200) return null;

      final jsonResponse = json.decode(response.body);
      return SubCategoryResponse.fromJson(jsonResponse);
    } catch (_) {
      return null;
    }
  }
}
