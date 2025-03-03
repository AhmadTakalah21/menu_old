import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/ItemController.dart';
import '../controllers/home_controller.dart';
import '../widgets/CachedImageWidget.dart';
import 'dart:io';

import '../widgets/hex_color.dart';


class ItemScreen extends StatelessWidget {
  final HomeController homeController = Get.find<HomeController>();
  final ItemController controller = Get.put(ItemController());

  @override
  Widget build(BuildContext context) {
    final admin = homeController.adminData.value;
    final screenWidth = MediaQuery
        .of(context)
        .size
        .width;
    final isTablet = screenWidth > 600; // تحديد إذا كان الجهاز لوحي

    return Scaffold(
        appBar: AppBar(
          backgroundColor: admin?.color != null && admin!.color.isNotEmpty
              ? HexColor(admin!.color)
              : Colors.amber.shade100,
          elevation: 0,
          title: Obx(() {
            if (controller.isSearching.value) {
              return Row(
                children: [
                  Expanded(
                    child: TextField(
                      onChanged: (query) {
                        controller.searchItems(query); // البحث أثناء الكتابة
                      },
                      decoration: InputDecoration(
                        hintText: "ابحث عن عنصر...",
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding:
                        const EdgeInsets.symmetric(
                            vertical: 10, horizontal: 15),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.black),
                    onPressed: () {
                      controller.toggleSearch(); // إغلاق شريط البحث
                    },
                  ),
                ],
              );
            } else {
              return Row(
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
                                  return const Icon(
                                      Icons.error, color: Colors.red);
                                },
                              ),
                            )
                                : ClipOval(
                              child: Image.network(
                                "https://api.menu.sy/storage/Admin/admin/Profile/83544570925am.jpg",
                                width: 40,
                                height: 40,
                                fit: BoxFit.cover,
                                loadingBuilder: (context, child,
                                    loadingProgress) {
                                  if (loadingProgress == null) return child;
                                  return const Center(
                                    child: CircularProgressIndicator(),
                                  );
                                },
                                errorBuilder: (context, error, stackTrace) {
                                  return const Icon(
                                      Icons.error, color: Colors.red);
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
                      IconButton(
                        icon: const Icon(Icons.search, color: Colors.white),
                        onPressed: () {
                          controller.toggleSearch(); // إظهار شريط البحث
                        },
                      ),
                      PopupMenuButton<String>(
                        onSelected: (value) {
                          controller.updateLanguage(value); // تحديث اللغة
                        },
                        itemBuilder: (context) =>
                        [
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
              );
            }
          }),
        ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.items.isEmpty) {
          return const Center(child: Text("No items available"));
        }

        return Stack(
          children: [
            // ✅ الخلفية الرئيسية تغطي الشاشة بالكامل
            Positioned.fill(
              child: Container(
                width: double.infinity,
                height: double.infinity,
                child: homeController.backgroundImageItemPath.value.isNotEmpty &&
                    File(homeController.backgroundImageItemPath.value).existsSync()
                    ? Image.file(
                  File(homeController.backgroundImageItemPath.value),
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.cover, // ✅ تغطية الشاشة بالكامل
                )
                    : homeController.adminData.value?.backgroundImageItem != null &&
                    homeController.adminData.value!.backgroundImageItem!.isNotEmpty
                    ? Image.network(
                  "https://api.menu.sy/storage${homeController.adminData.value!.backgroundImageItem}",
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.cover, // ✅ تغطية الشاشة بالكامل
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

            // ✅ شبكة العناصر (Items)
            GridView.builder(
              padding: const EdgeInsets.all(10),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: isTablet ? 3 : 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: isTablet ? 4 / 5 : 3 / 4,
              ),
              itemCount: controller.items.length,
              itemBuilder: (context, index) {
                final item = controller.items[index];
                String imageUrl;

                // ✅ التحقق من وجود الصور
                if (item.itemImages.isNotEmpty) {
                  if (item.itemImages.first.localImagePath.isNotEmpty &&
                      File(item.itemImages.first.localImagePath).existsSync()) {
                    imageUrl = item.itemImages.first.localImagePath; // الصورة محليًا
                  } else {
                    imageUrl = "https://api.menu.sy/storage${item.itemImages.first.imageUrl}"; // الصورة من الإنترنت
                  }
                } else {
                  imageUrl = "assets/images/default_image.png"; // صورة افتراضية
                }

                return GestureDetector(
                  onTap: () {
                    final displayImagePath = imageUrl.startsWith('/') &&
                        File(imageUrl).existsSync()
                        ? imageUrl // الصورة من التخزين المحلي
                        : imageUrl; // الصورة من الإنترنت

                    _showImageDialog(
                      context,
                      displayImagePath, // المسار إلى الصورة
                      item.nameEn, // الاسم بالإنجليزية
                      item.nameAr, // الاسم بالعربية
                      item.price, // السعر
                      controller.selectedLanguage.value, // اللغة المختارة
                      item.description2, // الوصف بالإنجليزية
                      item.description, // الوصف بالعربية
                    );
                  },
                  child: Card(
                    color: admin!.backgroundColor.isNotEmpty
                        ? HexColor(admin!.backgroundColor)
                        : Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20), // ✅ حواف دائرية بالكامل
                      side: BorderSide(
                        color: admin!.color.isNotEmpty ? HexColor(admin!.color) : Colors.white,
                        width: 2, // ✅ إطار حول الصورة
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
                              borderRadius: BorderRadius.circular(20), // ✅ حواف دائرية للصورة
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(20), // ✅ حواف دائرية للصورة
                              child: imageUrl.startsWith('/')
                                  ? Image.file(
                                File(imageUrl),
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return const Icon(Icons.error, color: Colors.red);
                                },
                              )
                                  : Image.network(
                                imageUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return const Icon(Icons.error, color: Colors.red);
                                },
                              ),
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(8.0),
                          decoration: BoxDecoration(
                            color: admin!.backgroundColor.isNotEmpty
                                ? HexColor(admin!.backgroundColor)
                                : Colors.black,
                            borderRadius: const BorderRadius.only(
                              bottomLeft: Radius.circular(20), // ✅ تكبير الحواف السفلية
                              bottomRight: Radius.circular(20), // ✅ تكبير الحواف السفلية
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: admin!.color.isNotEmpty ? HexColor(admin!.color) : Colors.black,
                                blurRadius: 4,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Text(
                            controller.selectedLanguage.value == 'EN'
                                ? item.nameEn // الاسم بالإنجليزية
                                : item.nameAr, // الاسم بالعربية
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: isTablet ? 18 : 16,
                              fontWeight: FontWeight.bold,
                              fontFamily: controller.fontName.value.isNotEmpty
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
      }),); // نهاية Obx

  }

  void _showImageDialog(BuildContext context,
      String imagePath,
      String itemNameEn,
      String itemNameAr,
      String? price,
      String selectedLanguage,
      String? descriptionEn,
      String? descriptionAr) {
    final admin = homeController.adminData.value;

    showDialog(
      context: context,
      builder: (context) {
        final isTablet = MediaQuery
            .of(context)
            .size
            .width > 600;

        return Dialog(
          backgroundColor: Colors.transparent,
          child: Stack(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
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

                    // اسم العنصر
                    Text(
                      selectedLanguage == 'EN' ? itemNameEn : itemNameAr,
                      style: TextStyle(
                        fontSize: isTablet ? 24 : 18,
                        fontWeight: FontWeight.bold,
                        fontFamily: admin!.font.isNotEmpty
                            ? admin.font
                            : 'Roboto',

                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),

                    // الوصف (إذا كان موجودًا)
                    if ((selectedLanguage == 'EN'
                        ? descriptionEn
                        : descriptionAr)?.isNotEmpty ?? false)
                      Text(
                        selectedLanguage == 'EN'
                            ? descriptionEn!
                            : descriptionAr!,
                        style: TextStyle(
                          fontSize: isTablet ? 20 : 16,
                          color: Colors.grey[700],
                          fontFamily: admin!.font.isNotEmpty
                              ? admin.font
                              : 'Roboto',
                        ),
                        textAlign: TextAlign.center,
                      ),
                    const SizedBox(height: 10),

                    // السعر أو رسالة السعر غير متوفر
                    if (price != null && price.isNotEmpty)
                      Text(
                        "$price S.P",
                        style: TextStyle(
                          fontSize: isTablet ? 20 : 16,
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                          fontFamily: admin!.font.isNotEmpty
                              ? admin.font
                              : 'Roboto',


                        ),
                      )
                    else
                      const Text(
                        "",
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.red,
                        ),
                      ),
                  ],
                ),
              ),
              // زر الإغلاق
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
}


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





// void _showItemSearchDialog(BuildContext context) {
//   final TextEditingController searchController = TextEditingController();
//   showDialog(
//     context: context,
//     builder: (BuildContext context) {
//       return AlertDialog(
//         title: const Text("Search by Item Name"),
//         content: TextField(
//           controller: searchController,
//           decoration: const InputDecoration(
//             hintText: "Enter item name",
//             border: OutlineInputBorder(),
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () {
//               Navigator.of(context).pop(); // إغلاق مربع الحوار
//             },
//             child: const Text("Cancel"),
//           ),
//           TextButton(
//             onPressed: () {
//               final query = searchController.text.trim();
//               if (query.isNotEmpty) {
//                 _performItemSearch(query); // تنفيذ البحث عن العنصر
//                 Navigator.of(context).pop(); // إغلاق مربع الحوار
//               }
//             },
//             child: const Text("Search"),
//           ),
//         ],
//       );
//     },
//   );
// }