import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppConfig {
  static const String baseUrl = 'https://api.menu.sy/user_api';
  static const String _kAdminName = 'adminName';

  static final RxString adminName = ''.obs;
  static Future<void> init({
    String? manualAdminName,
    String fallback = 'Galliard-Resto-Lounge',
    bool saveManualToPrefs = true,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    if (manualAdminName != null && manualAdminName.trim().isNotEmpty) {
      final clean = manualAdminName.trim();
      adminName.value = clean;

      if (saveManualToPrefs) {
        await prefs.setString(_kAdminName, clean);
      }

      print("✅ AppConfig.init manual adminName: ${adminName.value}");
      return;
    }

    final saved = (prefs.getString(_kAdminName) ?? '').trim();
    if (saved.isNotEmpty) {
      adminName.value = saved;
      print(
          "🔄 AppConfig.init loaded adminName from prefs: ${adminName.value}");
      return;
    }

    adminName.value = fallback.trim();
    await prefs.setString(_kAdminName, adminName.value);
    print("⚠️ AppConfig.init fallback adminName: ${adminName.value}");
  }

  static Future<void> updateAdminName(String newAdminName) async {
    final clean = newAdminName.trim();
    if (clean.isEmpty) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kAdminName, clean);

    adminName.value = clean;
    print("✅ Admin name updated to: ${adminName.value}");
  }

  static Future<String> getSavedAdminName() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getString(_kAdminName) ?? '').trim();
  }
}
