import 'dart:ui';

import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppLocale {
  static final RxString language = 'en'.obs;

  static Future<void> setLanguage(String lang) async {
    language.value = lang;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', lang);
    Get.updateLocale(Locale(lang));
  }
}
