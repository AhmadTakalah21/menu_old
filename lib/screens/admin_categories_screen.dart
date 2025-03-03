import 'dart:io';

import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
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
                  Get.toNamed('/home'); // الانتقال إلى صفحة home
                },
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: Colors.grey,
                      child: homeController.logoPath.value.isNotEmpty &&
                          File(homeController.logoPath.value).existsSync()
                          ? ClipOval(
                        child: Image.file(
                          File(homeController.logoPath.value),
                          width: 40,
                          height: 40,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(Icons.error, color: Colors.red);
                          },
                        ),
                      )
                          : ClipOval(
                        child: Image.network(
                          "https://api.menu.sy/storage/Admin/admin/Profile/83544570925am.jpg",
                          width: 40,
                          height: 40,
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
              : []; // تعيين قائمة فارغة كبديل مؤقت

          final ads = controller.advertisements.isNotEmpty
              ? controller.advertisements
              : []; // تعيين قائمة فارغة كبديل مؤقت

          return Stack(
            children: [

              // ✅ الخلفية الرئيسية للصفحة الثانية
              Stack(
                children: [
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        color: admin?.backgroundColor != null
                            ? HexColor(admin!.backgroundColor)
                            : Colors.white, // ✅ اللون الافتراضي للخلفية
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
                          : Container(), // ✅ إذا لم تكن هناك صورة، استخدم اللون الافتراضي فقط
                    ),
                  ),
                  // 🔹 يمكن إضافة المحتوى فوق الخلفية هنا
                ],
              ),



              SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // ✅ صورة الغلاف (cover)
                      const SizedBox(height: 10),
                      if (controller.coverImage.isNotEmpty)
                        GestureDetector(
                          onTap: () {
                            final imagePath = controller.coverImagePath.value.isNotEmpty &&
                                File(controller.coverImagePath.value).existsSync()
                                ? controller.coverImagePath.value // الصورة من التخزين المحلي
                                : "https://api.menu.sy/storage${controller.coverImage}"; // الصورة من الإنترنت

                            _showImageDialog(
                              context,
                              imagePath,
                            );
                          },

                          child: Container(
                            decoration: BoxDecoration(
                              color: admin?.color != null && admin!.color.isNotEmpty
                                  ? HexColor(admin.backgroundColor)
                                  : Colors.black,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: CachedImageWidget(
                              imageUrl: controller.coverImagePath.value.isNotEmpty
                                  ? ''
                                  : "https://api.menu.sy/storage${controller.coverImage}",
                              localPath: controller.coverImagePath.value,
                              height: isTablet ? screenHeight * 0.4 : screenHeight * 0.25,
                              fit: BoxFit.cover,
                              placeholder: const Center(child: CircularProgressIndicator()),
                              errorWidget: const Icon(Icons.error, color: Colors.red),
                            ),
                          ),
                        ),

                      const SizedBox(height: 20),

                      // ✅ Slider للإعلانات
                      if (ads.isNotEmpty && ads.any((ad) => (ad.localImagePath.isNotEmpty && File(ad.localImagePath).existsSync()) || ad.imageUrl.isNotEmpty))
                        CarouselSlider(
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

                      const SizedBox(height: 20),

                      // ✅ شبكة الأصناف
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: isTablet ? 3 : 2, // ✅ Adapts column count for tablets
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: isTablet ? 1 : 1, // ✅ Makes sure the card is square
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
                                borderRadius: BorderRadius.circular(20), // ✅ Softer corners
                              ),
                              elevation: 6, // ✅ Enhanced shadow effect
                              child: Padding(
                                padding: const EdgeInsets.all(8.0), // ✅ Balanced spacing
                                child: Column(
                                  mainAxisSize: MainAxisSize.min, // ✅ Prevents taking unnecessary space
                                  children: [
                                    Expanded(
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(15), // ✅ Rounded corners
                                        child: CachedImageWidget(
                                          imageUrl: category.localImagePath.isNotEmpty
                                              ? ''
                                              : "https://api.menu.sy/storage${category.imageUrl}",
                                          localPath: category.localImagePath,
                                          width: double.infinity, // ✅ Fills available width
                                          fit: BoxFit.cover, // ✅ Ensures proper image fit
                                          placeholder: const Center(child: CircularProgressIndicator()),
                                          errorWidget: const Icon(Icons.error, color: Colors.red),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8), // ✅ Adds space between image and text
                                    Text(
                                      controller.selectedLanguage.value == 'EN'
                                          ? category.nameEn
                                          : category.nameAr,
                                      textAlign: TextAlign.center,
                                      maxLines: 2, // ✅ Prevents overflow in case of long text
                                      overflow: TextOverflow.ellipsis, // ✅ Adds "..." for long text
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
