import 'package:flutter/material.dart';

class HexColor extends Color {
  static int _getColorFromHex(String hexColor) {
    // ✅ إزالة أي نصوص غير ضرورية مثل "COLOR()", مسافات، أو أحرف غير مرئية
    hexColor = hexColor.toUpperCase().replaceAll("#", "").replaceAll(" ", "").trim();
    hexColor = hexColor.replaceAll("COLOR(", "").replaceAll(")", "");

    // ✅ التحقق من تنسيق اللون
    if (hexColor.startsWith("0X")) {
      hexColor = hexColor.replaceFirst("0X", ""); // إزالة "0X" لأن int.parse لا يحتاجها
    }

    // ✅ إضافة الشفافية إذا لم تكن موجودة
    if (hexColor.length == 6) {
      hexColor = "FF$hexColor";
    }

    try {
      return int.parse(hexColor, radix: 16); // ✅ تحويل السلسلة إلى عدد صحيح بنظام 16
    } catch (e) {
      print("❌ Invalid hex color format: $hexColor"); // عرض رسالة توضيحية في حال حدوث خطأ
      return Colors.transparent.value; // ✅ تجنب حدوث كراش عبر استخدام لون شفاف بدلاً من الخطأ
    }
  }

  HexColor(final String hexColor) : super(_getColorFromHex(hexColor));
}
