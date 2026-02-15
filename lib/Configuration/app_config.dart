import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppConfig {
  static const String baseUrl = 'https://api.menu.sy/user_api';
  static const String _kAdminName = 'adminName';

  /// ✅ الاسم الذي يعتمد عليه كل التطبيق
  static final RxString adminName = ''.obs;

  /// ✅ تهيئة واحدة للتطبيق
  /// - إذا manualAdminName != null => يستخدمه مباشرة (ويمكن حفظه)
  /// - غير ذلك => يقرأ الاسم من SharedPreferences
  /// - وإذا ما وجد => يستخدم fallback
  static Future<void> init({
    String? manualAdminName,
    String fallback = 'Galliard-Resto-Lounge',
    bool saveManualToPrefs = true,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    // 1) Manual override
    if (manualAdminName != null && manualAdminName.trim().isNotEmpty) {
      final clean = manualAdminName.trim();
      adminName.value = clean;

      if (saveManualToPrefs) {
        await prefs.setString(_kAdminName, clean);
      }

      // ignore: avoid_print
      print("✅ AppConfig.init manual adminName: ${adminName.value}");
      return;
    }

    // 2) From prefs
    final saved = (prefs.getString(_kAdminName) ?? '').trim();
    if (saved.isNotEmpty) {
      adminName.value = saved;
      // ignore: avoid_print
      print("🔄 AppConfig.init loaded adminName from prefs: ${adminName.value}");
      return;
    }

    // 3) Fallback
    adminName.value = fallback.trim();
    await prefs.setString(_kAdminName, adminName.value);
    // ignore: avoid_print
    print("⚠️ AppConfig.init fallback adminName: ${adminName.value}");
  }

  /// ✅ تغيير الاسم أثناء التشغيل (مثلاً من شاشة إعدادات)
  static Future<void> updateAdminName(String newAdminName) async {
    final clean = newAdminName.trim();
    if (clean.isEmpty) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kAdminName, clean);

    adminName.value = clean;
    // ignore: avoid_print
    print("✅ Admin name updated to: ${adminName.value}");
  }

  static Future<String> getSavedAdminName() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getString(_kAdminName) ?? '').trim();
  }
}
