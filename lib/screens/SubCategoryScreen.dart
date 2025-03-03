import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/SubCategoryController.dart';
import '../controllers/home_controller.dart';
import '../routes/app_pages.dart';
import '../widgets/CachedImageWidget.dart';
import '../widgets/hex_color.dart';

class SubCategoryScreen extends StatelessWidget {
  final HomeController homeController = Get.find<HomeController>();
  final SubCategoryController controller = Get.put(SubCategoryController());

  @override
  Widget build(BuildContext context) {
    final admin = homeController.adminData.value;
    final screenWidth = MediaQuery.of(context).size.width;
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

        final subCategories = controller.subCategories.isNotEmpty
            ? controller.subCategories
            : [];

        if (subCategories.isEmpty) {
          return const Center(child: Text("No subcategories available"));
        }

        return Stack(
          children: [
            // ✅ الخلفية الرئيسية تغطي الشاشة بالكامل
            Positioned.fill(
              child: Container(
                width: double.infinity,
                height: double.infinity,
                child: homeController.backgroundImageSubPath.value.isNotEmpty &&
                    File(homeController.backgroundImageSubPath.value).existsSync()
                    ? Image.file(
                  File(homeController.backgroundImageSubPath.value),
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.cover, // ✅ جعل الصورة تغطي الشاشة بالكامل
                )
                    : homeController.adminData.value?.backgroundImageSub != null &&
                    homeController.adminData.value!.backgroundImageSub!.isNotEmpty
                    ? Image.network(
                  "https://api.menu.sy/storage${homeController.adminData.value!.backgroundImageSub}",
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.cover, // ✅ جعل الصورة تغطي الشاشة بالكامل
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return const Center(child: CircularProgressIndicator());
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: double.infinity,
                      height: double.infinity,
                      color: HexColor(homeController.adminData.value!.backgroundColor),
                    );
                  },
                )
                    : Container(
                  width: double.infinity,
                  height: double.infinity,
                  color: HexColor(homeController.adminData.value?.backgroundColor ?? "#FFFFFF"),
                ),
              ),
            ),

            // ✅ شبكة الفئات الفرعية
            GridView.builder(
              padding: const EdgeInsets.all(10),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: isTablet ? 3 : 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: isTablet ? 4 / 5 : 3 / 4,
              ),
              itemCount: subCategories.length,
              itemBuilder: (context, index) {
                final subCategory = subCategories[index];

                return GestureDetector(
                  onTap: () {
                    Get.toNamed(
                      Routes.items,
                      arguments: {
                        'masterId': Get.arguments['masterId'],
                        'subCategoryId': subCategory.id,
                        'backgroundColor': controller.backgroundColor.value,
                        'fontColor': controller.fontColor.value,
                        'fontName': controller.fontName.value,
                      },
                    );
                  },
                  child: Card(
                    color: admin?.color != null && admin!.color.isNotEmpty
                        ? HexColor(admin!.color)
                        : Colors.amber.shade100,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20), // ✅ حواف دائرية
                      side: BorderSide(
                        color: admin!.color.isNotEmpty ? HexColor(admin!.color) : Colors.white,
                        width: 2, // ✅ إضافة إطار حول البطاقة
                      ),
                    ),
                    elevation: 5,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: admin!.color.isNotEmpty ? HexColor(admin!.color) : Colors.white,
                                width: 2, // ✅ إضافة إطار للصورة
                              ),
                              borderRadius: BorderRadius.circular(20), // ✅ جعل الصورة بحواف دائرية
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(20), // ✅ التأكد من أن الصورة نفسها دائرية
                              child: File(subCategory.localImagePath).existsSync() &&
                                  subCategory.localImagePath.isNotEmpty
                                  ? Image.file(
                                File(subCategory.localImagePath),
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return const Icon(Icons.error, color: Colors.red);
                                },
                              )
                                  : CachedImageWidget(
                                imageUrl: "https://api.menu.sy/storage${subCategory.imageUrl}",
                                localPath: subCategory.localImagePath,
                                fit: BoxFit.cover,
                                placeholder: const Center(child: CircularProgressIndicator()),
                                errorWidget: const Icon(Icons.error, color: Colors.red),
                              ),
                            ),
                          ),
                        ),

                        // ✅ نص اسم الفئة الفرعية
                        Container(
                          padding: const EdgeInsets.all(8.0),
                          decoration: BoxDecoration(
                            color: admin!.color.isNotEmpty
                                ? HexColor(admin!.color)
                                : Colors.black,
                            borderRadius: const BorderRadius.only(
                              bottomLeft: Radius.circular(20), // ✅ جعل الحواف السفلية دائرية
                              bottomRight: Radius.circular(20), // ✅ جعل الحواف السفلية دائرية
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: admin!.color.isNotEmpty
                                    ? HexColor(admin!.color)
                                    : Colors.black,
                                blurRadius: 4,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Text(
                            controller.selectedLanguage.value == 'EN'
                                ? subCategory.nameEn // الاسم بالإنجليزية
                                : subCategory.nameAr, // الاسم بالعربية
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: isTablet ? 18 : 16,
                              fontWeight: FontWeight.bold,
                              fontFamily: admin.font.isNotEmpty
                                  ? admin.font
                                  : 'Roboto',
                              color: admin!.backgroundColor.isNotEmpty
                                  ? HexColor(admin!.backgroundColor)
                                  : Colors.black,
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

  // تحويل النصوص إلى ألوان
  // Color _getValidColor(String? colorString) {
  //   try {
  //     if (colorString == null || colorString.isEmpty) {
  //       throw Exception("Color string is null or empty");
  //     }
  //     if (colorString.startsWith("#")) {
  //       colorString = colorString.replaceFirst("#", "");
  //     }
  //     return Color(int.parse(colorString, radix: 16) + 0xFF000000);
  //   } catch (e) {
  //     print("Invalid color format: $colorString");
  //     return Colors.amber;
  //   }
  // }
}
