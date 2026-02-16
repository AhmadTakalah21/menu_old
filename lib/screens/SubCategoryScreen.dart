import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/SubCategoryController.dart';
import '../controllers/home_controller.dart';
import '../routes/app_pages.dart';
import '../widgets/CachedImageWidget.dart';
import '../widgets/hex_color.dart';

class SubCategoryScreen extends StatelessWidget {
  SubCategoryScreen({super.key});

  final HomeController homeController = Get.find<HomeController>();

  SubCategoryController get controller {
    final args = Get.arguments ?? {};
    final masterId = args['masterId'] ?? 0;
    return Get.find<SubCategoryController>(tag: 'sub_$masterId');
  }

  String get _storageBase => 'https://api.menu.sy/storage';

  @override
  Widget build(BuildContext context) {
    final admin = homeController.adminData.value;
    final isTablet = MediaQuery.sizeOf(context).width > 600;

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor:
            _safeHex(admin?.color, fallback: Colors.amber.shade100),
        iconTheme: const IconThemeData(
          color: Colors.white,
        ),
        title: Row(
          children: [
            GestureDetector(
              onTap: () => Get.offAllNamed(Routes.home),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: Colors.grey.shade300,
                    child: _buildSmallLogo(admin),
                  ),
                  const SizedBox(width: 10),
                ],
              ),
            ),
            const Spacer(),
          ],
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final list = controller.subCategories;

        if (list.isEmpty) {
          final msg = (controller.errorMessage.value)!.trim().isNotEmpty
              ? controller.errorMessage.value
              : "No subcategories available";
          return Center(child: Text(msg!));
        }

        return Stack(
          children: [
            Positioned.fill(child: _buildBackground(admin)),
            GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: isTablet ? 3 : 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: isTablet ? 4 / 5 : 3 / 4,
              ),
              itemCount: list.length,
              itemBuilder: (context, index) {
                final s = list[index];

                final isAr = (Get.locale?.languageCode ?? 'en') == 'ar';
                final title = (isAr ? s.nameAr : s.nameEn).toString();

                final local = (s.localImagePath ?? '').toString();
                final img = (s.imageUrl ?? '').toString();
                final net = img.trim().isEmpty
                    ? ''
                    : "$_storageBase${img.startsWith('/') ? img : '/$img'}";

                return GestureDetector(
                  onTap: () {
                    Get.toNamed(
                      Routes.items,
                      arguments: {
                        'masterId': controller.masterId,
                        'subCategoryId': s.id,
                        'backgroundColor': controller.backgroundColor.value,
                        'fontColor': controller.fontColor.value,
                        'fontName': controller.fontName.value,
                      },
                    );
                  },
                  child: Card(
                    color:
                        _safeHex(admin?.color, fallback: Colors.amber.shade100),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        color: _safeHex(admin?.color, fallback: Colors.white),
                        width: 2,
                      ),
                    ),
                    elevation: 5,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: CachedImageWidget(
                              imageUrl: net,
                              localPath: local,
                              fit: BoxFit.cover,
                              placeholder: const Center(
                                  child: CircularProgressIndicator()),
                              errorWidget:
                                  const Icon(Icons.error, color: Colors.red),
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color:
                                _safeHex(admin?.color, fallback: Colors.black),
                            borderRadius: const BorderRadius.only(
                              bottomLeft: Radius.circular(20),
                              bottomRight: Radius.circular(20),
                            ),
                          ),
                          child: Text(
                            title,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: isTablet ? 18 : 16,
                              fontWeight: FontWeight.bold,
                              fontFamily:
                                  controller.fontName.value.trim().isNotEmpty
                                      ? controller.fontName.value
                                      : 'Roboto',
                              color: _safeHex(admin?.backgroundColor,
                                  fallback: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        );
      }),
    );
  }

  Widget _buildBackground(dynamic admin) {
    final bgColor = _safeHex(admin?.backgroundColor, fallback: Colors.white);

    final local = homeController.backgroundImageSubPath.value;
    if (local.isNotEmpty && File(local).existsSync()) {
      return Image.file(
        File(local),
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      );
    }

    final net = (admin?.backgroundImageSub ?? '').toString();
    if (net.isNotEmpty) {
      return Image.network(
        "$_storageBase$net",
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        loadingBuilder: (_, child, p) => p == null
            ? child
            : const Center(child: CircularProgressIndicator()),
        errorBuilder: (_, __, ___) => Container(color: bgColor),
      );
    }

    return Container(color: bgColor);
  }

  Widget _buildSmallLogo(dynamic admin) {
    final local = homeController.logoPath.value;
    if (local.isNotEmpty && File(local).existsSync()) {
      return ClipOval(
        child: Image.file(
          File(local),
          width: 50,
          height: 50,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) =>
              const Icon(Icons.error, color: Colors.red),
        ),
      );
    }

    final logoNet = (admin?.logo ?? '').toString();
    final fallback =
        "https://api.menu.sy/storage/Admin/admin/Profile/83544570925am.jpg";
    final url = logoNet.isNotEmpty ? "$_storageBase$logoNet" : fallback;

    return ClipOval(
      child: Image.network(
        url,
        width: 50,
        height: 50,
        fit: BoxFit.cover,
        loadingBuilder: (_, child, p) => p == null
            ? child
            : const Center(child: CircularProgressIndicator()),
        errorBuilder: (_, __, ___) =>
            const Icon(Icons.error, color: Colors.red),
      ),
    );
  }

  Color _safeHex(String? hex, {required Color fallback}) {
    if (hex == null || hex.trim().isEmpty) return fallback;
    try {
      return HexColor(hex);
    } catch (_) {
      return fallback;
    }
  }
}
