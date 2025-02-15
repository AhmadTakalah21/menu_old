import 'dart:io';
import 'package:flutter/material.dart';

class AnimatedLogo extends StatefulWidget {
  final String localPath;
  final String networkUrl;
  final bool isTablet;
  final bool isCircle; // ✅ جديد: تحديد ما إذا كان اللوغو دائريًا أم مستطيلاً

  const AnimatedLogo({
    Key? key,
    required this.localPath,
    required this.networkUrl,
    required this.isTablet,
    required this.isCircle, // ✅ إضافة المتغير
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

    _animation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutBack,
    ));

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double logoSize = widget.isTablet ? 150 : 100; // ✅ الحجم الافتراضي للدائرة
    double logoWidth = widget.isTablet ? 250 : 180; // ✅ العرض للمستطيل
    double logoHeight = widget.isTablet ? 150 : 100; // ✅ الارتفاع للمستطيل

    return SlideTransition(
      position: _animation,
      child: widget.isCircle
          ? ClipOval( // ✅ إذا كان دائريًا
        child: SizedBox(
          width: logoSize,
          height: logoSize,
          child: _buildImageWidget(
            localPath: widget.localPath,
            networkUrl: widget.networkUrl,
          ),
        ),
      )
          : ClipRRect( // ✅ إذا كان مستطيلاً
        borderRadius: BorderRadius.circular(15), // ✅ زوايا ناعمة
        child: SizedBox(
          width: logoWidth,
          height: logoHeight,
          child: _buildImageWidget(
            localPath: widget.localPath,
            networkUrl: widget.networkUrl,
          ),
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
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (context, error, stackTrace) {
          return const Icon(Icons.error, color: Colors.red);
        },
      );
    } else {
      return Image.network(
        networkUrl,
        fit: BoxFit.cover,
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
