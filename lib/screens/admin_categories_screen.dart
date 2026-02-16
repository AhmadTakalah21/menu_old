import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:Menu/screens/rating_us.dart';

import '../Configuration/app_locale.dart';
import '../controllers/AdminCategoriesController.dart';
import '../controllers/home_controller.dart';
import '../routes/app_pages.dart';
import '../widgets/CachedImageWidget.dart';
import '../widgets/hex_color.dart';

class AdminCategoriesScreen extends StatelessWidget {
  AdminCategoriesScreen({super.key});

  final HomeController homeController = Get.find<HomeController>();
  final AdminCategoriesController controller =
      Get.find<AdminCategoriesController>();

  String get _storageBase => 'https://api.menu.sy/storage';

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isTablet = size.width > 600;

    return Obx(() {
      final admin = homeController.adminData.value;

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
              _buildLanguageButton(),
            ],
          ),
        ),
        body: Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          final categories = controller.categories;
          final ads = controller.advertisements;

          return Stack(
            children: [
              Positioned.fill(child: _buildBackground(admin)),
              LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: ConstrainedBox(
                      constraints:
                          BoxConstraints(minHeight: constraints.maxHeight),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const SizedBox(height: 10),
                            _buildTopSlider(context, admin, isTablet, size),
                            const SizedBox(height: 20),
                            _buildAdsSlider(context, ads, isTablet, size),
                            const SizedBox(height: 20),
                            _buildCategoriesGrid(
                              context: context,
                              admin: admin,
                              isTablet: isTablet,
                              categories: categories,
                            ),
                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          );
        }),
      );
    });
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

  Widget _buildLanguageButton() {
    return PopupMenuButton<String>(
      onSelected: (value) async {
        await _setAppLanguage(value);
      },
      itemBuilder: (context) => const [
        PopupMenuItem(value: "en", child: Text("English")),
        PopupMenuItem(value: "ar", child: Text("العربية")),
      ],
      icon: const Icon(Icons.language, color: Colors.white),
    );
  }

  Future<void> _setAppLanguage(String langCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', langCode);

    Get.updateLocale(Locale(langCode));
    AppLocale.language.value = langCode;

    controller.updateLanguage(langCode);
  }

  Widget _buildBackground(dynamic admin) {
    final bgColor = _safeHex(admin?.backgroundColor, fallback: Colors.white);

    final localPath = homeController.backgroundImageCategoryPath.value;
    if (localPath.isNotEmpty && File(localPath).existsSync()) {
      return Image.file(File(localPath), fit: BoxFit.cover);
    }

    final net = (admin?.backgroundImageCategory ?? '').toString();
    if (net.isNotEmpty) {
      return Image.network(
        "$_storageBase$net",
        fit: BoxFit.cover,
        loadingBuilder: (_, child, p) => p == null
            ? child
            : const Center(child: CircularProgressIndicator()),
        errorBuilder: (_, __, ___) => Container(color: bgColor),
      );
    }

    return Container(color: bgColor);
  }

  Widget _buildTopSlider(
      BuildContext context, dynamic admin, bool isTablet, Size size) {
    if (admin == null) return const SizedBox.shrink();

    final cover = (admin.cover ?? '').toString();
    final perfect = (admin.perfectImage ?? '').toString();
    final good = (admin.goodImage ?? '').toString();
    final bad = (admin.badImage ?? '').toString();

    final hasCover = cover.isNotEmpty;
    final hasRateImages =
        perfect.isNotEmpty && good.isNotEmpty && bad.isNotEmpty;

    if (!hasCover && !hasRateImages) return const SizedBox.shrink();

    final h = isTablet ? size.height * 0.30 : size.height * 0.235;

    return SizedBox(
      height: h,
      child: CarouselSlider(
        options: CarouselOptions(
          height: h,
          autoPlay: true,
          enlargeCenterPage: true,
          viewportFraction: isTablet ? 0.85 : 0.95,
          aspectRatio: isTablet ? 16 / 9 : 16 / 10,
        ),
        items: [
          if (hasCover)
            GestureDetector(
              onTap: () {
                final localCover = controller.coverImagePath.value;
                final imagePath =
                    (localCover.isNotEmpty && File(localCover).existsSync())
                        ? localCover
                        : "$_storageBase$cover";
                _showImageDialog(context, imagePath);
              },
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: CachedNetworkImage(
                  imageUrl: "$_storageBase$cover",
                  width: double.infinity,
                  height: h,
                  fit: BoxFit.cover,
                  placeholder: (_, __) =>
                      const Center(child: CircularProgressIndicator()),
                  errorWidget: (_, __, ___) =>
                      const Icon(Icons.error, color: Colors.red),
                ),
              ),
            ),
          if (hasRateImages)
            GestureDetector(
              onTap: () => Navigator.push(
                  context, MaterialPageRoute(builder: (_) => RatingPage())),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.grey.withOpacity(0.35), blurRadius: 8)
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(
                        "Rate Us",
                        style: TextStyle(
                          fontSize: isTablet ? 28 : 20,
                          fontWeight: FontWeight.bold,
                          fontFamily: (admin.font ?? '').toString().isNotEmpty
                              ? admin.font
                              : 'Roboto',
                          color: _safeHex(admin.color, fallback: Colors.black),
                        ),
                      ),
                      SizedBox(height: isTablet ? 60 : 40),
                      SizedBox(
                        height:
                            isTablet ? size.height * 0.14 : size.height * 0.13,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CachedNetworkImage(
                              imageUrl: "$_storageBase$perfect",
                              width: isTablet
                                  ? size.width * 0.23
                                  : size.width * 0.218,
                              fit: BoxFit.cover,
                              placeholder: (_, __) => const Center(
                                  child: CircularProgressIndicator()),
                              errorWidget: (_, __, ___) =>
                                  const Icon(Icons.error, color: Colors.red),
                            ),
                            const SizedBox(width: 20),
                            CachedNetworkImage(
                              imageUrl: "$_storageBase$good",
                              width: isTablet
                                  ? size.width * 0.23
                                  : size.width * 0.218,
                              fit: BoxFit.cover,
                              placeholder: (_, __) => const Center(
                                  child: CircularProgressIndicator()),
                              errorWidget: (_, __, ___) =>
                                  const Icon(Icons.error, color: Colors.red),
                            ),
                            const SizedBox(width: 20),
                            CachedNetworkImage(
                              imageUrl: "$_storageBase$bad",
                              width: isTablet
                                  ? size.width * 0.23
                                  : size.width * 0.24,
                              fit: BoxFit.cover,
                              placeholder: (_, __) => const Center(
                                  child: CircularProgressIndicator()),
                              errorWidget: (_, __, ___) =>
                                  const Icon(Icons.error, color: Colors.red),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAdsSlider(
      BuildContext context, List ads, bool isTablet, Size size) {
    final validAds = ads.where((ad) {
      final local = (ad.localImagePath ?? '').toString();
      final net = (ad.imageUrl ?? '').toString();
      final localOk = local.isNotEmpty && File(local).existsSync();
      final netOk = net.isNotEmpty;
      return localOk || netOk;
    }).toList();

    if (validAds.isEmpty) return const SizedBox.shrink();

    final h = isTablet ? size.height * 0.28 : size.height * 0.26;
    final radius = isTablet ? 28.0 : 24.0;

    return Column(
      children: [
        SizedBox(
          height: h,
          child: CarouselSlider(
            items: validAds.map((ad) {
              final local = (ad.localImagePath ?? '').toString();
              final net = (ad.imageUrl ?? '').toString();
              final hasLocal = local.isNotEmpty && File(local).existsSync();

              final imageUrl = (!hasLocal && net.trim().isNotEmpty)
                  ? "$_storageBase$net"
                  : '';
              final title = (ad.title ?? '').toString().trim();
              final hideDate = (ad.hideDate ?? 0) == 1;

              return GestureDetector(
                onTap: () {
                  final imagePath = hasLocal ? local : "$_storageBase$net";
                  _showImageDialog(
                    context,
                    imagePath,
                    title: title,
                    fromDate: ad.fromDate,
                    toDate: ad.toDate,
                    hideDate: hideDate,
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Material(
                    elevation: 10,
                    shadowColor: Colors.black.withOpacity(0.25),
                    borderRadius: BorderRadius.circular(radius),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(radius),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          CachedImageWidget(
                            imageUrl: imageUrl,
                            localPath: local,
                            fit: BoxFit.cover,
                            placeholder: const Center(
                                child: CircularProgressIndicator()),
                            errorWidget:
                                const Icon(Icons.error, color: Colors.red),
                          ),
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 12),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.transparent,
                                    Colors.black.withOpacity(0.55),
                                  ],
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (title.isNotEmpty)
                                    Text(
                                      title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: isTablet ? 18 : 16,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  if (!hideDate &&
                                      (ad.fromDate ?? '')
                                          .toString()
                                          .trim()
                                          .isNotEmpty &&
                                      (ad.toDate ?? '')
                                          .toString()
                                          .trim()
                                          .isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 4),
                                      child: Text(
                                        "${ad.fromDate}  —  ${ad.toDate}",
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: Colors.white.withOpacity(0.9),
                                          fontSize: isTablet ? 14 : 12,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                          Positioned(
                            top: 12,
                            right: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.35),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                    color: Colors.white.withOpacity(0.25)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.campaign,
                                      size: 16, color: Colors.white),
                                  const SizedBox(width: 6),
                                  Text(
                                    "Ad",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: isTablet ? 13 : 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
            options: CarouselOptions(
              height: h,
              autoPlay: true,
              autoPlayInterval: const Duration(seconds: 4),
              autoPlayAnimationDuration: const Duration(milliseconds: 900),
              enlargeCenterPage: true,
              enlargeStrategy: CenterPageEnlargeStrategy.scale,
              viewportFraction: isTablet ? 0.82 : 0.92,
              onPageChanged: (index, reason) =>
                  controller.adIndex.value = index,
            ),
          ),
        ),

        const SizedBox(height: 10),

        // Dots indicator
        Obx(() {
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(validAds.length, (i) {
              final active = i == controller.adIndex.value;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                height: 8,
                width: active ? 18 : 8,
                decoration: BoxDecoration(
                  color: active ? Colors.black87 : Colors.black26,
                  borderRadius: BorderRadius.circular(999),
                ),
              );
            }),
          );
        }),
      ],
    );
  }

  Widget _buildCategoriesGrid({
    required BuildContext context,
    required dynamic admin,
    required bool isTablet,
    required List categories,
  }) {
    if (categories.isEmpty) {
      return const Center(
          child: Padding(
              padding: EdgeInsets.only(top: 40), child: Text("No categories")));
    }

    final isAr = (Get.locale?.languageCode ?? 'en') == 'ar';

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 20),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isTablet ? 3 : 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1,
      ),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final c = categories[index];

        final title = (isAr ? c.nameAr : c.nameEn).toString();
        final local = (c.localImagePath ?? '').toString();
        final img = (c.imageUrl ?? '').toString();
        final net = img.isNotEmpty
            ? "$_storageBase${img.startsWith('/') ? img : '/$img'}"
            : '';

        return GestureDetector(
          onTap: () {
            if (c.isSub == 1) {
              Get.toNamed(Routes.subCategory, arguments: {'masterId': c.id});
            } else {
              Get.toNamed(Routes.items, arguments: {'masterId': c.id});
            }
          },
          child: Card(
            color: _safeHex(admin?.color, fallback: Colors.amber.shade100),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            elevation: 6,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: CachedImageWidget(
                        imageUrl: local.isNotEmpty ? '' : net,
                        localPath: local,
                        fit: BoxFit.cover,
                        placeholder:
                            const Center(child: CircularProgressIndicator()),
                        errorWidget: const Icon(Icons.error, color: Colors.red),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: isTablet ? 18 : 16,
                      fontWeight: FontWeight.bold,
                      fontFamily: (admin?.font ?? '').toString().isNotEmpty
                          ? admin.font
                          : 'Roboto',
                      color: _safeHex(admin?.backgroundColor,
                          fallback: Colors.black),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showImageDialog(
    BuildContext context,
    String imagePath, {
    String? title,
    String? fromDate,
    String? toDate,
    bool hideDate = false,
  }) {
    showDialog(
      context: context,
      builder: (_) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Stack(
            children: [
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: Colors.white,
                ),
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    (imagePath.startsWith('/') && File(imagePath).existsSync())
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.file(
                              File(imagePath),
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  const Icon(Icons.error, color: Colors.red),
                            ),
                          )
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.network(
                              imagePath,
                              fit: BoxFit.cover,
                              loadingBuilder: (_, child, p) => p == null
                                  ? child
                                  : const Center(
                                      child: CircularProgressIndicator()),
                              errorBuilder: (_, __, ___) =>
                                  const Icon(Icons.error, color: Colors.red),
                            ),
                          ),
                    const SizedBox(height: 10),
                    if (title != null && title.isNotEmpty)
                      Text(
                        title,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                    if (!hideDate && fromDate != null && toDate != null)
                      Text("From: $fromDate - To: $toDate"),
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
