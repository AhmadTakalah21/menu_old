// ItemScreen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/ItemController.dart';
import '../controllers/home_controller.dart';
import '../widgets/CachedImageWidget.dart';
import '../widgets/hex_color.dart';
import '../routes/app_pages.dart';

class ItemScreen extends StatelessWidget {
  ItemScreen({super.key});

  final HomeController homeController = Get.find<HomeController>();

  ItemController get controller {
    final args = Get.arguments ?? {};
    final masterId = args['masterId'] ?? 0;
    final subId = args['subCategoryId'];
    return Get.find<ItemController>(tag: 'items_${masterId}_${subId ?? "all"}');
  }

  String get _storageBase => 'https://api.menu.sy/storage';

  @override
  Widget build(BuildContext context) {
    final admin = homeController.adminData.value;
    final isTablet = MediaQuery.sizeOf(context).width > 600;

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: _safeHex(admin?.color, fallback: Colors.amber.shade100),
        iconTheme: const IconThemeData(
          color: Colors.white,
        ),
        title: Obx(() {
          if (controller.isSearching.value) {
            return Row(
              children: [
                Expanded(
                  child: TextField(
                    onChanged: controller.searchItems,
                    decoration: InputDecoration(
                      hintText: "Search for item...",
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.black),
                  onPressed: controller.toggleSearch,
                ),
              ],
            );
          }

          return Row(
            children: [
              GestureDetector(
                onTap: () => Get.offAllNamed(Routes.home),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: Colors.grey.shade300,
                      child: _buildSmallLogo(admin),
                    ),
                    const SizedBox(width: 10),
                  ],
                ),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.search, color: Colors.white),
                onPressed: controller.toggleSearch,
              ),
            ],
          );
        }),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.items.isEmpty) {
          return const Center(child: Text("No items available"));
        }

        final isAr = (Get.locale?.languageCode ?? 'en') == 'ar';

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
              itemCount: controller.items.length,
              itemBuilder: (context, index) {
                final item = controller.items[index];

                final first = item.itemImages.isNotEmpty ? item.itemImages.first : null;
                final local = (first?.localImagePath ?? '').toString();
                final img = (first?.imageUrl ?? '').toString();
                final net = img.trim().isEmpty
                    ? ''
                    : "$_storageBase${img.startsWith('/') ? img : '/$img'}";

                final title = (isAr ? item.nameAr : item.nameEn).toString();
                final desc = (isAr ? item.description : item.description2).toString();
                final price = (item.price ?? '').toString();

                return GestureDetector(
                  onTap: () {
                    final displayImage = (local.isNotEmpty && File(local).existsSync())
                        ? local
                        : net;

                    _showItemDialog(
                      context,
                      imagePath: displayImage,
                      title: title,
                      description: desc,
                      price: price,
                      adminFont: (admin?.font ?? 'Roboto').toString(),
                    );
                  },
                  child: Card(
                    color: _safeHex(admin?.backgroundColor, fallback: Colors.white),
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
                              localPath: local, // ✅ مهم جداً للأوفلاين
                              fit: BoxFit.cover,
                              placeholder: const Center(child: CircularProgressIndicator()),
                              errorWidget: const Icon(Icons.error, color: Colors.red),
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: _safeHex(admin?.backgroundColor, fallback: Colors.black),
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
                              fontFamily: controller.fontName.value.trim().isNotEmpty
                                  ? controller.fontName.value
                                  : 'Roboto',
                              color: Colors.black,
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

  Widget _buildSmallLogo(dynamic admin) {
    final local = homeController.logoPath.value;
    if (local.isNotEmpty && File(local).existsSync()) {
      return ClipOval(
        child: Image.file(
          File(local),
          width: 44,
          height: 44,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const Icon(Icons.error, color: Colors.red),
        ),
      );
    }

    final logoNet = (admin?.logo ?? '').toString();
    final fallback = "https://api.menu.sy/storage/Admin/admin/Profile/83544570925am.jpg";
    final url = logoNet.isNotEmpty ? "$_storageBase$logoNet" : fallback;

    return ClipOval(
      child: Image.network(
        url,
        width: 44,
        height: 44,
        fit: BoxFit.cover,
        loadingBuilder: (_, child, p) =>
        p == null ? child : const Center(child: CircularProgressIndicator()),
        errorBuilder: (_, __, ___) => const Icon(Icons.error, color: Colors.red),
      ),
    );
  }

  Widget _buildBackground(dynamic admin) {
    final bgColor = _safeHex(admin?.backgroundColor, fallback: Colors.white);

    final local = homeController.backgroundImageItemPath.value;
    if (local.isNotEmpty && File(local).existsSync()) {
      return Image.file(File(local), fit: BoxFit.cover);
    }

    final net = (admin?.backgroundImageItem ?? '').toString();
    if (net.isNotEmpty) {
      return Image.network(
        "$_storageBase$net",
        fit: BoxFit.cover,
        loadingBuilder: (_, child, p) =>
        p == null ? child : const Center(child: CircularProgressIndicator()),
        errorBuilder: (_, __, ___) => Container(color: bgColor),
      );
    }

    return Container(color: bgColor);
  }

  void _showItemDialog(
      BuildContext context, {
        required String imagePath,
        required String title,
        required String description,
        required String price,
        required String adminFont,
      })
  {
    final isTablet = MediaQuery.sizeOf(context).width > 600;
    final h = MediaQuery.sizeOf(context).height;

    showDialog(
      context: context,
      builder: (_) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Stack(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (imagePath.trim().isNotEmpty)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: SizedBox(
                          height: h * 0.30,
                          width: double.infinity,
                          child: InteractiveViewer(
                            panEnabled: true,        // تحريك الصورة
                            scaleEnabled: true,      // تكبير/تصغير
                            minScale: 1.0,
                            maxScale: 5.0,           // درجة التكبير
                            child: (imagePath.startsWith('/') && File(imagePath).existsSync())
                                ? Image.file(
                              File(imagePath),
                              fit: BoxFit.contain,
                            )
                                : Image.network(
                              imagePath,
                              fit: BoxFit.contain,
                              loadingBuilder: (_, child, p) =>
                              p == null
                                  ? child
                                  : const Center(child: CircularProgressIndicator()),
                            ),
                          ),
                        ),
                      ),

                    const SizedBox(height: 12),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: isTablet ? 22 : 18,
                        fontWeight: FontWeight.bold,
                        fontFamily: adminFont,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (description.trim().isNotEmpty)
                      Text(
                        description,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: isTablet ? 18 : 14,
                          color: Colors.grey[700],
                          fontFamily: adminFont,
                        ),
                      ),
                    const SizedBox(height: 10),
                    if (price.trim().isNotEmpty)
                      Text(
                        "$price S.P",
                        style: TextStyle(
                          fontSize: isTablet ? 18 : 14,
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                          fontFamily: adminFont,
                        ),
                      ),
                  ],
                ),
              ),
              Positioned(
                top: 0,
                right: 0,
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.black),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ],
          ),
        );
      },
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
