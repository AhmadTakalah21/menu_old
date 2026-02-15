import 'dart:convert';
import 'package:http/http.dart' as http;

import '../Configuration/app_config.dart';
import '../Configuration/app_locale.dart';
import '../models/item_model.dart';

class ItemService {
  ItemService({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;

  Uri _uri(String path, Map<String, String> query) {
    final base = Uri.parse(AppConfig.baseUrl); // https://menu.sy/user_api
    return base.replace(
      path: base.path.endsWith('/')
          ? '${base.path}${path.replaceFirst('/', '')}'
          : '${base.path}${path.startsWith('/') ? path : '/$path'}',
      queryParameters: query,
    );
  }

  Future<List<Item>?> fetchItems({
    required int masterId,
    int? subCategoryId,
  }) async {
    if (masterId <= 0) return null;

    final url = _uri('/show_items', {
      'masterId': masterId.toString(),
      if (subCategoryId != null) 'subId': subCategoryId.toString(),
    });

    try {
      final response = await _client
          .get(
        url,
        headers: {
          'Accept': 'application/json',
          'language': AppLocale.language.value,
        },
      )
          .timeout(const Duration(seconds: 12));

      if (response.statusCode != 200) return null;

      final jsonResponse = json.decode(response.body);
      final data = (jsonResponse is Map) ? jsonResponse['data'] : null;
      if (data is! List) return [];

      return data.map((e) => Item.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return null;
    }
  }
}
