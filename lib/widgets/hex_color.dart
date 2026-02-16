import 'package:flutter/material.dart';

class HexColor extends Color {
  static int _getColorFromHex(String hexColor) {
    hexColor =
        hexColor.toUpperCase().replaceAll("#", "").replaceAll(" ", "").trim();
    hexColor = hexColor.replaceAll("COLOR(", "").replaceAll(")", "");

    if (hexColor.startsWith("0X")) {
      hexColor = hexColor.replaceFirst("0X", "");
    }

    if (hexColor.length == 6) {
      hexColor = "FF$hexColor";
    }

    try {
      return int.parse(hexColor, radix: 16);
    } catch (e) {
      print("❌ Invalid hex color format: $hexColor");
      return Colors.transparent.value;
    }
  }

  HexColor(final String hexColor) : super(_getColorFromHex(hexColor));
}
