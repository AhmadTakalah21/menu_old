import 'dart:convert';
import 'package:http/http.dart' as http;
import '../Configuration/app_config.dart';
import '../Configuration/app_locale.dart';
import '../models/admin_model.dart';

class AdminService {
  AdminService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<AdminModel?> fetchAdminData({required String adminName}) async {
    final name = adminName.trim();
    if (name.isEmpty) return null;

    // ✅ الاعتماد على baseUrl من AppConfig
    final url = Uri.parse(
      '${AppConfig.baseUrl}/show_admin_by_name'
          '?adminName=${Uri.encodeComponent(name)}',
    );

    try {
      final response = await _client
          .get(
        url,
        headers: {
          'Accept': 'application/json',
          'language': AppLocale.language.value, // ✅ لغة موحدة لكل المشروع
        },
      )
          .timeout(const Duration(seconds: 12));

      if (response.statusCode != 200) {
        return null;
      }

      final decoded = json.decode(response.body);

      if (decoded is! Map<String, dynamic>) return null;
      if (decoded['status'] != true) return null;

      final data = decoded['data'];
      if (data is! Map<String, dynamic>) return null;

      return AdminModel.fromJson(data);
    } catch (e) {
      // يمكنك لاحقًا ربط Logger هنا
      return null;
    }
  }
}
