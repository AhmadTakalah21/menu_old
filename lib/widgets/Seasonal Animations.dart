import 'dart:math';
import 'package:flutter/material.dart';

class SeasonalAnimations extends StatelessWidget {
  const SeasonalAnimations({super.key});

  @override
  Widget build(BuildContext context) {
    // الحصول على التاريخ الحالي
    DateTime now = DateTime.now();
    String month = now.month.toString(); // الشهر الحالي

    // تحديد الرسالة المناسبة
    String message = _getHolidayMessage(month);

    return SizedBox(
      width: double.infinity,
      height: double.infinity,
      child: Stack(
        children: [
          // رسم الثلوج أو الهلال بناءً على الشهر
          Positioned.fill(
            child: CustomPaint(
              size: Size(double.infinity, double.infinity),
              painter: _getSeasonalPainter(month),
            ),
          ),
          Center(
            child: Text(
              message,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  // دالة لتحديد الرسالة المناسبة بناءً على العيد
  String _getHolidayMessage(String month) {
    if (month == '12') {
      return 'Merry Christmas! Enjoy the festive season!';
    } else if (month == '4' || month == '5') {
      return 'Ramadan Mubarak! Wishing you peace and joy!';
    } else {
      return 'Enjoy the season with joy and happiness!';
    }
  }

  // دالة لاختيار الرسم المناسب بناءً على الشهر
  CustomPainter _getSeasonalPainter(String month) {
    if (month == '3') {
      return ChristmasPainter(); // التأثير الخاص بالكريسماس
    } else if (month == '4' || month == '5') {
      return RamadanPainter(); // التأثير الخاص برمضان
    } else {
      return DefaultPainter(); // التأثير الافتراضي
    }
  }
}

// **CustomPainter** لرسم تأثير الثلوج مع قبعة بابا نويل
class ChristmasPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // رسم الثلوج
    final Paint snowPaint = Paint()..color = Colors.white;
    Random random = Random();

    for (int i = 0; i < 100; i++) {
      double x = random.nextDouble() * size.width;
      double y = random.nextDouble() * size.height;
      canvas.drawCircle(Offset(x, y), random.nextDouble() * 5 + 2, snowPaint);
    }

    // رسم قبعة بابا نويل
    final Paint hatPaint = Paint()..color = Colors.red;
    Path hatPath = Path();
    hatPath.moveTo(size.width / 2 - 50, size.height / 2 - 40);
    hatPath.lineTo(size.width / 2 + 50, size.height / 2 - 40);
    hatPath.lineTo(size.width / 2 + 40, size.height / 2 - 80);
    hatPath.lineTo(size.width / 2 - 40, size.height / 2 - 80);
    hatPath.close();
    canvas.drawPath(hatPath, hatPaint);

    // رسم الفرو على القبعة
    final Paint furPaint = Paint()..color = Colors.white;
    canvas.drawCircle(Offset(size.width / 2, size.height / 2 - 85), 15, furPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}

// **CustomPainter** لرسم هلال رمضان
class RamadanPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = Colors.blue
      ..style = PaintingStyle.fill;

    // رسم الهلال
    Path path = Path();
    path.moveTo(size.width / 2, size.height / 2);
    path.addArc(Rect.fromCircle(center: Offset(size.width / 2, size.height / 2), radius: 100), -pi / 3, 2 * pi);
    path.close();
    canvas.drawPath(path, paint);

    // رسم هلال أصغر داخل الهلال الأكبر
    paint.color = Colors.white;
    canvas.drawCircle(Offset(size.width / 2, size.height / 2), 60, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}

// **CustomPainter** لرسم تأثير افتراضي في حالة عدم وجود عطلة
class DefaultPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()..color = Colors.grey.shade300;
    canvas.drawRect(Offset(0, 0) & size, paint); // رسم مستطيل رمادي

    // إضافة بعض التأثيرات المميزة
    final Paint circlePaint = Paint()..color = Colors.yellow.withOpacity(0.5);
    canvas.drawCircle(Offset(size.width / 2, size.height / 2), 50, circlePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}

void main() {
  runApp(MaterialApp(
    home: SeasonalAnimations(), // التأثيرات ستظهر في الصفحة الرئيسية
  ));
}
