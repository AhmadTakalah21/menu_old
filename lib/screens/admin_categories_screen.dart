import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:Menu/screens/rating_us.dart';
import '../controllers/AdminCategoriesController.dart';
import '../controllers/home_controller.dart';
import '../routes/app_pages.dart';
import '../widgets/CachedImageWidget.dart';
import '../widgets/hex_color.dart';


class AdminCategoriesScreen extends StatelessWidget {
  final HomeController homeController = Get.find<HomeController>();
  final AdminCategoriesController controller = Get.put(AdminCategoriesController());

  @override
  Widget build(BuildContext context) {
    final admin = homeController.adminData.value;
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isTablet = screenWidth > 600;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: admin?.color != null && admin!.color.isNotEmpty
            ? HexColor(admin!.color)
            : Colors.amber.shade100,

        elevation: 0,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () {
                  Get.toNamed('/home');
                },
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: Colors.grey,
                      child: homeController.logoPath.value.isNotEmpty &&
                          File(homeController.logoPath.value).existsSync()
                          ? ClipOval(
                        child: Image.file(
                          File(homeController.logoPath.value),
                          width: 50,
                          height: 50,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(Icons.error, color: Colors.red);
                          },
                        ),
                      )
                          : ClipOval(
                        child: Image.network(
                          "https://api.menu.sy/storage/Admin/admin/Profile/83544570925am.jpg",
                          width: 50,
                          height: 50,
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(Icons.error, color: Colors.red);
                          },
                        ),
                      ),
                    ),


                    const SizedBox(width: 10),
                  ],
                ),
              ),
            ),
            Row(
              children: [
                PopupMenuButton<String>(
                  onSelected: (value) {
                    controller.updateLanguage(value); // تحديث اللغة المختارة
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: "EN",
                      child: Text("English"),
                    ),
                    const PopupMenuItem(
                      value: "AR",
                      child: Text("العربية"),
                    ),
                  ],
                  icon: const Icon(Icons.language, color: Colors.white),
                ),


              ],
            ),
          ],
        ),
      ),

      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final adminCategories = controller.categories.isNotEmpty
            ? controller.categories
            : [];

        final ads = controller.advertisements.isNotEmpty
            ? controller.advertisements
            : [];

        final List<String> sliderImages = [
          if (admin?.cover != null && admin!.cover.isNotEmpty)
            "https://api.menu.sy/storage${admin.cover}",
          if (admin?.perfectImage != null && admin!.perfectImage.isNotEmpty)
            "https://api.menu.sy/storage${admin.perfectImage}",
          if (admin?.goodImage != null && admin!.goodImage.isNotEmpty)
            "https://api.menu.sy/storage${admin.goodImage}",
          if (admin?.badImage != null && admin!.badImage.isNotEmpty)
            "https://api.menu.sy/storage${admin.badImage}",
        ];

        return Stack(
          children: [
            // ✅ الخلفية الرئيسية
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  color: admin?.backgroundColor != null
                      ? HexColor(admin!.backgroundColor)
                      : Colors.white,
                ),
                child: homeController.backgroundImageCategoryPath.value.isNotEmpty &&
                    File(homeController.backgroundImageCategoryPath.value).existsSync()
                    ? FittedBox(
                  fit: BoxFit.cover,
                  child: Image.file(
                    File(homeController.backgroundImageCategoryPath.value),
                  ),
                )
                    : admin?.backgroundImageCategory != null &&
                    admin!.backgroundImageCategory!.isNotEmpty
                    ? FittedBox(
                  fit: BoxFit.cover,
                  child: Image.network(
                    "https://api.menu.sy/storage${admin!.backgroundImageCategory}",
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return const Center(child: CircularProgressIndicator());
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: HexColor(admin!.backgroundColor),
                      );
                    },
                  ),
                )
                    : Container(),
              ),
            ),

            // ✅ المحتوى الرئيسي مع قابلية التمرير
            LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 10),

                          // ✅ السلايدر الرئيسي
                          if (controller.coverImage.isNotEmpty &&
                              admin?.perfectImage != null &&
                              admin!.perfectImage.isNotEmpty &&
                              admin?.goodImage != null &&
                              admin!.goodImage.isNotEmpty &&
                              admin?.badImage != null &&
                              admin!.badImage.isNotEmpty)
                            SizedBox(
                              height: isTablet ? screenHeight * 0.3 : screenHeight * 0.235,
                              child: CarouselSlider(
                                options: CarouselOptions(
                                  height: isTablet ? screenHeight * 0.3 : screenHeight * 0.235,
                                  autoPlay: true,
                                  enlargeCenterPage: true,
                                  viewportFraction: isTablet ? 0.85 : 0.95,
                                  aspectRatio: isTablet ? 16 / 9 : 16 / 10,
                                ),
                                items: [
                                  // صورة الغلاف
                                  GestureDetector(
                                    onTap: () {
                                      final imagePath = controller.coverImagePath.value.isNotEmpty &&
                                          File(controller.coverImagePath.value).existsSync()
                                          ? controller.coverImagePath.value
                                          : "https://api.menu.sy/storage${controller.coverImage}";

                                      _showImageDialog(context, imagePath);
                                    },
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(20),
                                      child: CachedNetworkImage(
                                        imageUrl: "https://api.menu.sy/storage${admin?.cover}",
                                        width: double.infinity,
                                        height: isTablet ? screenHeight * 0.3 : screenHeight * 0.2,
                                        fit: BoxFit.cover,
                                        placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
                                        errorWidget: (context, url, error) => const Icon(Icons.error, color: Colors.red),
                                      ),
                                    ),
                                  ),

                                  // صور التقييم
                                  GestureDetector(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => RatingPage(),
                                        ),
                                      );
                                    },
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(20),
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(20),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.grey.withOpacity(0.5),
                                              spreadRadius: 1,
                                              blurRadius: 5,
                                            ),
                                          ],
                                        ),
                                        padding: EdgeInsets.all(16),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min, // أضفنا هذا
                                          children: [
                                            Text(
                                              "Rate Us",
                                              style: TextStyle(
                                                fontSize: isTablet ? 28 : 20,
                                                fontWeight: FontWeight.bold,
                                                fontFamily: controller.fontName.value.isNotEmpty
                                                    ? controller.fontName.value
                                                    : 'Roboto',
                                                color: admin?.color != null && admin!.color.isNotEmpty
                                                    ? HexColor(admin!.color)
                                                    : Colors.amber.shade100,
                                              ),
                                            ),
                                            SizedBox(height: isTablet ? 60 : 40),
                                            SizedBox( // أضفنا SizedBox لتحديد الارتفاع
                                              height: isTablet ? screenHeight * 0.14 : screenHeight * 0.13,
                                              child: Row(
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                children: [
                                                  CachedNetworkImage(
                                                    imageUrl: "https://api.menu.sy/storage${admin.perfectImage}",
                                                    width: isTablet ? screenWidth * 0.23 : screenWidth * 0.218,
                                                    height: isTablet ? screenHeight * 0.13 : screenHeight * 0.11,
                                                    fit: BoxFit.cover,
                                                    placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
                                                    errorWidget: (context, url, error) => const Icon(Icons.error, color: Colors.red),
                                                  ),
                                                  SizedBox(width: 20),
                                                  CachedNetworkImage(
                                                    imageUrl: "https://api.menu.sy/storage${admin.goodImage}",
                                                    width: isTablet ? screenWidth * 0.23 : screenWidth * 0.218,
                                                    height: isTablet ? screenHeight * 0.13 : screenHeight * 0.11,
                                                    fit: BoxFit.cover,
                                                    placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
                                                    errorWidget: (context, url, error) => const Icon(Icons.error, color: Colors.red),
                                                  ),
                                                  SizedBox(width: 20),
                                                  CachedNetworkImage(
                                                    imageUrl: "https://api.menu.sy/storage${admin.badImage}",
                                                    width: isTablet ? screenWidth * 0.23 : screenWidth * 0.24,
                                                    height: isTablet ? screenHeight * 0.13 : screenHeight * 0.11,
                                                    fit: BoxFit.cover,
                                                    placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
                                                    errorWidget: (context, url, error) => const Icon(Icons.error, color: Colors.red),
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
                            ),

                          const SizedBox(height: 20),

                          // ✅ إعلانات
                          if (ads.isNotEmpty && ads.any((ad) => (ad.localImagePath.isNotEmpty && File(ad.localImagePath).existsSync()) || ad.imageUrl.isNotEmpty))
                            SizedBox(
                              height: isTablet ? screenHeight * 0.5 : screenHeight * 0.4,
                              child: CarouselSlider(
                                items: ads.where((ad) =>
                                (ad.localImagePath.isNotEmpty && File(ad.localImagePath).existsSync()) ||
                                    (ad.imageUrl.isNotEmpty)).map((ad) {
                                  return GestureDetector(
                                    onTap: () {
                                      final imagePath = ad.localImagePath.isNotEmpty &&
                                          File(ad.localImagePath).existsSync()
                                          ? ad.localImagePath
                                          : "https://api.menu.sy/storage${ad.imageUrl}";

                                      _showImageDialog(
                                        context,
                                        imagePath,
                                        title: ad.title,
                                        fromDate: ad.fromDate,
                                        toDate: ad.toDate,
                                        hideDate: ad.hideDate == 1,
                                      );
                                    },
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(20),
                                      child: CachedImageWidget(
                                        imageUrl: ad.localImagePath.isNotEmpty
                                            ? ''
                                            : "https://api.menu.sy/storage${ad.imageUrl}",
                                        localPath: ad.localImagePath,
                                        fit: BoxFit.cover,
                                        placeholder: const Center(child: CircularProgressIndicator()),
                                        errorWidget: const Icon(Icons.error, color: Colors.red),
                                      ),
                                    ),
                                  );
                                }).toList(),
                                options: CarouselOptions(
                                  height: isTablet ? screenHeight * 0.5 : screenHeight * 0.4,
                                  autoPlay: true,
                                  enlargeCenterPage: true,
                                  viewportFraction: isTablet ? 0.85 : 0.95,
                                  aspectRatio: isTablet ? 16 / 8 : 16 / 9,
                                ),
                              ),
                            ),

                          const SizedBox(height: 20),

                          // ✅ الأصناف
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            padding: EdgeInsets.only(bottom: 20), // إضافة مسافة أسفل الشبكة
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: isTablet ? 3 : 2,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              childAspectRatio: isTablet ? 1 : 1,
                            ),
                            itemCount: adminCategories.length,
                            itemBuilder: (context, index) {
                              final category = adminCategories[index];
                              return GestureDetector(
                                onTap: () {
                                  if (category.isSub == 1) {
                                    Get.toNamed(
                                      Routes.subCategory,
                                      arguments: {'masterId': category.id},
                                    );
                                  } else {
                                    Get.toNamed(
                                      Routes.items,
                                      arguments: {'masterId': category.id},
                                    );
                                  }
                                },
                                child: Card(
                                  color: admin?.color != null && admin!.color.isNotEmpty
                                      ? HexColor(admin!.color)
                                      : Colors.amber.shade100,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  elevation: 6,
                                  child: Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Expanded(
                                          child: ClipRRect(
                                            borderRadius: BorderRadius.circular(15),
                                            child: CachedNetworkImage(
                                              imageUrl: "https://api.menu.sy/storage${category.imageUrl}",
                                              width: double.infinity,
                                              fit: BoxFit.cover,
                                              placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
                                              errorWidget: (context, url, error) => const Icon(Icons.error, color: Colors.red),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          controller.selectedLanguage.value == 'AR'
                                              ? category.nameAr
                                              : category.nameEn,
                                          textAlign: TextAlign.center,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: isTablet ? 18 : 16,
                                            fontWeight: FontWeight.bold,
                                            fontFamily: controller.fontName.value.isNotEmpty
                                                ? controller.fontName.value
                                                : 'Roboto',
                                            color: admin!.color.isNotEmpty
                                                ? HexColor(admin!.backgroundColor)
                                                : Colors.black,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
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
  }

  // عرض الصورة في نافذة حوار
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
      builder: (context) {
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
                    // عرض الصورة بناءً على المسار
                    imagePath.startsWith('/') && File(imagePath).existsSync()
                        ? ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.file(
                        File(imagePath),
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(
                            Icons.error,
                            color: Colors.red,
                          );
                        },
                      ),
                    )
                        : ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.network(
                        imagePath,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(
                            Icons.error,
                            color: Colors.red,
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 10),
                    // إذا كانت التفاصيل موجودة، يتم عرضها
                    if (title != null)
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    if (!hideDate && fromDate != null && toDate != null)
                      Text(
                        "From: $fromDate - To: $toDate",
                        style: const TextStyle(fontSize: 16),
                      ),
                  ],
                ),
              ),
              Positioned(
                top: 0,
                right: 0,
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.black),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }


  // تحويل النصوص إلى ألوان
//   Color _getValidColor(String colorString) {
//     try {
//       if (colorString.startsWith("Color(") && colorString.endsWith(")")) {
//         colorString = colorString.substring(6, colorString.length - 1);
//       }
//       return Color(int.parse(colorString, radix: 16));
//     } catch (e) {
//       print("Invalid color format: $colorString");
//       return Colors.black;
//     }
//   }
 }
