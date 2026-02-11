import 'dart:io';
import 'package:flutter/material.dart';

class AnimatedLogo extends StatefulWidget {
  final String localPath;
  final String networkUrl;
  final bool isTablet;
  final String logoShape; // ✅ نوع اللوغو القادم من السيرفر

  const AnimatedLogo({
    Key? key,
    required this.localPath,
    required this.networkUrl,
    required this.isTablet,
    required this.logoShape, // ✅ استقبال نوع اللوغو
  }) : super(key: key);

  @override
  _AnimatedLogoState createState() => _AnimatedLogoState();
}

class _AnimatedLogoState extends State<AnimatedLogo> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _animation = Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutBack,
      ),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // ✅ تحديد الحجم بناءً على نوع الجهاز
    double baseSize = widget.isTablet ? 180 : 120; // حجم الدائرة
    Widget imageWidget = _buildImageWidget(
      localPath: widget.localPath,
      networkUrl: widget.networkUrl,
    );

    // الشكل سيكون دائريًا دائمًا
    String logoShape = "circle";

    // ✅ الشكل سيكون دائريًا فقط
    return SlideTransition(
      position: _animation,
      child: ClipOval(
        child: SizedBox(
          width: baseSize + 20, // زيادة الحجم قليلاً
          height: baseSize + 20,
          child: imageWidget,
        ),
      ),
    );
  }

  Widget _buildImageWidget({
    required String localPath,
    required String networkUrl,
  }) {
    if (localPath.isNotEmpty && File(localPath).existsSync()) {
      return Image.file(
        File(localPath),
        fit: BoxFit.cover, // استخدم BoxFit.cover لملء المساحة
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (context, error, stackTrace) {
          return const Icon(Icons.error, color: Colors.red);
        },
      );
    } else {
      return Image.network(
        networkUrl,
        fit: BoxFit.cover, // استخدم BoxFit.cover لملء المساحة
        width: double.infinity,
        height: double.infinity,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return const Center(child: CircularProgressIndicator());
        },
        errorBuilder: (context, error, stackTrace) {
          return const Icon(Icons.error, color: Colors.red);
        },
      );
    }
  }
}








//import 'dart:io';
// import 'package:flutter/material.dart';
//
// class AnimatedLogo extends StatefulWidget {
//   final String localPath;
//   final String networkUrl;
//   final bool isTablet;
//   final String logoShape; // ✅ نوع اللوغو القادم من السيرفر
//
//   const AnimatedLogo({
//     Key? key,
//     required this.localPath,
//     required this.networkUrl,
//     required this.isTablet,
//     required this.logoShape, // ✅ استقبال نوع اللوغو
//   }) : super(key: key);
//
//   @override
//   _AnimatedLogoState createState() => _AnimatedLogoState();
// }
//
// class _AnimatedLogoState extends State<AnimatedLogo> with SingleTickerProviderStateMixin {
//   late AnimationController _controller;
//   late Animation<Offset> _animation;
//
//   @override
//   void initState() {
//     super.initState();
//     _controller = AnimationController(
//       duration: const Duration(seconds: 2),
//       vsync: this,
//     );
//
//     _animation = Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero).animate(
//       CurvedAnimation(
//         parent: _controller,
//         curve: Curves.easeOutBack,
//       ),
//     );
//
//     _controller.forward();
//   }
//
//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     // ✅ تحديد الحجم بناءً على نوع الجهاز
//     double baseSize = widget.isTablet ? 180 : 120; // حجم الدائرة والمربع
//     double rectWidth = widget.isTablet ? 250 : 170; // عرض المستطيل
//     double rectHeight = widget.isTablet ? 180 : 120; // ارتفاع المستطيل
//
//     Widget imageWidget = _buildImageWidget(
//       localPath: widget.localPath,
//       networkUrl: widget.networkUrl,
//     );
//
//     // ✅ تعديل نوع اللوغو بناءً على القيمة المرسلة من السيرفر
//     String logoShape = widget.logoShape.isEmpty || widget.logoShape == "0"
//         ? "circle" // الشكل الافتراضي: دائرة
//         : widget.logoShape == "1"
//         ? "circle" // الشكل الدائري إذا كانت القيمة 1
//         : widget.logoShape == "2"
//         ? "rectangle" // الشكل المستطيل
//         : "square"; // الشكل المربع
//
//     // ✅ تغيير الأبعاد والشكل بناءً على نوع اللوغو
//     switch (logoShape) {
//       case "circle": // الشكل الدائري
//         return SlideTransition(
//           position: _animation,
//           child: ClipOval(
//             child: SizedBox(
//               width: baseSize + 20, // زيادة الحجم قليلاً
//               height: baseSize + 20,
//               child: imageWidget,
//             ),
//           ),
//         );
//
//       case "rectangle": // الشكل المستطيل
//         return SlideTransition(
//           position: _animation,
//           child: ClipRRect(
//             borderRadius: BorderRadius.circular(15), // ✅ مستطيل بزوايا ناعمة
//             child: SizedBox(
//               width: rectWidth,
//               height: rectHeight,
//               child: imageWidget,
//             ),
//           ),
//         );
//
//       case "square": // الشكل المربع
//       default:
//         return SlideTransition(
//           position: _animation,
//           child: ClipRRect(
//             borderRadius: BorderRadius.circular(10), // ✅ مربع بزوايا ناعمة
//             child: SizedBox(
//               width: baseSize,
//               height: baseSize,
//               child: imageWidget,
//             ),
//           ),
//         );
//     }
//   }
//
//   Widget _buildImageWidget({
//     required String localPath,
//     required String networkUrl,
//   }) {
//     if (localPath.isNotEmpty && File(localPath).existsSync()) {
//       return Image.file(
//         File(localPath),
//         fit: BoxFit.cover, // استخدم BoxFit.cover لملء المساحة
//         width: double.infinity,
//         height: double.infinity,
//         errorBuilder: (context, error, stackTrace) {
//           return const Icon(Icons.error, color: Colors.red);
//         },
//       );
//     } else {
//       return Image.network(
//         networkUrl,
//         fit: BoxFit.cover, // استخدم BoxFit.cover لملء المساحة
//         width: double.infinity,
//         height: double.infinity,
//         loadingBuilder: (context, child, loadingProgress) {
//           if (loadingProgress == null) return child;
//           return const Center(child: CircularProgressIndicator());
//         },
//         errorBuilder: (context, error, stackTrace) {
//           return const Icon(Icons.error, color: Colors.red);
//         },
//       );
//     }
//   }
// }