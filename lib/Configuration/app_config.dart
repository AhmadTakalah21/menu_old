import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppConfig {
  static const String baseUrl = 'https://api.menu.sy/user_api';
  static RxString adminName = 'Default Admin'.obs;

  static Future<void> updateAdminName(String newAdminName) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('adminName', newAdminName); // حفظ الاسم الجديد
    adminName.value = newAdminName.trim(); // تحديث الاسم
    print("✅ Admin name updated to: ${adminName.value}");
  }

  static Future<void> loadAdminName() async {
    final prefs = await SharedPreferences.getInstance();
    adminName.value = prefs.getString('adminName') ?? 'Default Admin';
    print("🔄 Loaded adminName from SharedPreferences: ${adminName.value}");
  }
}

