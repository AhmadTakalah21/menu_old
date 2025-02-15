import 'dart:io';
import 'package:flutter/material.dart';

class CachedImageWidget extends StatelessWidget {
  final String imageUrl; // رابط الصورة
  final String localPath; // المسار المحلي للصورة
  final double? height; // الارتفاع الاختياري
  final double? width; // العرض الاختياري
  final BoxFit fit; // نمط ملء الصورة
  final Widget? placeholder; // عنصر يظهر أثناء التحميل
  final Widget? errorWidget; // عنصر يظهر في حال وجود خطأ

  const CachedImageWidget({
    Key? key,
    required this.imageUrl,
    required this.localPath,
    this.height,
    this.width,
    this.fit = BoxFit.cover,
    this.placeholder,
    this.errorWidget,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return localPath.isNotEmpty && File(localPath).existsSync()
        ? Image.file(
      File(localPath),
      height: height,
      width: width,
      fit: fit,
      errorBuilder: (context, error, stackTrace) => errorWidget ??
          const Center(
            child: Icon(Icons.error, color: Colors.red),
          ),
    )
        : Image.network(
      imageUrl,
      height: height,
      width: width,
      fit: fit,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) {
          return child;
        }
        return placeholder ??
            const Center(
              child: CircularProgressIndicator(),
            );
      },
      errorBuilder: (context, error, stackTrace) => errorWidget ??
          const Center(
            child: Icon(Icons.error, color: Colors.red),
          ),
    );
  }
}
