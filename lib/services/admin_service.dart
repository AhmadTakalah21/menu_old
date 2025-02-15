import 'dart:convert';
import 'package:http/http.dart' as http;
import '../Configuration/app_config.dart';
import '../models/admin_model.dart';

class AdminService {
  final String language;

  AdminService({required this.language});

  Future<AdminModel?> fetchAdminData() async {
    try {
      final adminName = AppConfig.adminName.value.trim(); // إزالة الفراغات غير الضرورية
      final url = Uri.parse(
          'https://api.menu.sy/user_api/show_admin_by_name?adminName=${Uri.encodeComponent(adminName)}'
      );

      print("📡 Requesting admin data from: $url");
      print("📝 Sending adminName: $adminName");

      final response = await http.get(
        url,
        headers: {
          'Accept': 'application/json',
          'language': language,
        },
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        print("📥 Response Data: $jsonData");

        if (jsonData['status'] == true && jsonData['data'] != null) {
          return AdminModel.fromJson(jsonData['data']);
        } else {
          print("❗ No valid data found in response.");
        }
      } else if (response.statusCode == 422) {
        print("❌ Failed to fetch admin data: 422 - Unprocessable Entity");
        print("❌ Server response: ${response.body}");
      } else {
        print("❌ Failed to fetch admin data: ${response.statusCode}");
        print("❌ Server response: ${response.body}");
      }
    } catch (e) {
      print("⚠️ Error fetching admin data: $e");
    }
    return null;
  }
}