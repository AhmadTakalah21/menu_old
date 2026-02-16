import 'dart:io';
import 'package:flutter/material.dart';

class CachedImageWidget extends StatelessWidget {
  final String imageUrl;
  final String localPath;
  final double? height;
  final double? width;
  final BoxFit fit;
  final Widget? placeholder;
  final Widget? errorWidget;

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
