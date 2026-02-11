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
    final isTablet = screenWidth > 600;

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
                        controller.searchItems(query);
                      },
                      decoration: InputDecoration(
                        hintText: "Search for item...",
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
                      controller.toggleSearch();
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
                                  return const Icon(
                                      Icons.error, color: Colors.red);
                                },
                              ),
                            )
                                : ClipOval(
                              child: Image.network(
                                "https://api.menu.sy/storage/Admin/admin/Profile/83544570925am.jpg",
                                width: 50,
                                height: 50,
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
                          controller.toggleSearch();
                        },
                      ),
                      PopupMenuButton<String>(
                        onSelected: (value) {
                          controller.updateLanguage(value);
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
                  fit: BoxFit.cover,
                )
                    : homeController.adminData.value?.backgroundImageItem != null &&
                    homeController.adminData.value!.backgroundImageItem!.isNotEmpty
                    ? Image.network(
                  "https://api.menu.sy/storage${homeController.adminData.value!.backgroundImageItem}",
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.cover,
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
                    imageUrl = item.itemImages.first.localImagePath;
                  } else {
                    imageUrl = "https://api.menu.sy/storage${item.itemImages.first.imageUrl}";
                  }
                } else {
                  imageUrl = "assets/images/default_image.png";
                }

                return GestureDetector(
                  onTap: () {
                    final displayImagePath = imageUrl.startsWith('/') &&
                        File(imageUrl).existsSync()
                        ? imageUrl
                        : imageUrl;

                    _showImageDialog(
                      context,
                      displayImagePath,
                      item.nameEn,
                      item.nameAr,
                      item.price,
                      controller.selectedLanguage.value,
                      item.description,
                      item.description2
                    );
                  },
                  child: Card(
                    color: admin!.backgroundColor.isNotEmpty
                        ? HexColor(admin!.backgroundColor)
                        : Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        color: admin!.color.isNotEmpty ? HexColor(admin!.color) : Colors.white,
                        width: 2,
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
                                width: 2,
                              ),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(20),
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
                              bottomLeft: Radius.circular(20),
                              bottomRight: Radius.circular(20),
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
                            controller.selectedLanguage.value == 'AR'
                                ? item.nameAr
                                : item.nameEn,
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
      String? descriptionAr,
      String? descriptionEn) {
    final admin = homeController.adminData.value;

    descriptionEn = descriptionEn?.isNotEmpty ?? false ? descriptionEn : "";
    descriptionAr = descriptionAr?.isNotEmpty ?? false ? descriptionAr : "";

    showDialog(
      context: context,
      builder: (context) {
        final isTablet = MediaQuery.of(context).size.width > 600;
        final screenHeight = MediaQuery.of(context).size.height;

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
                        width: double.infinity,
                        height: screenHeight * 0.3,
                        fit: BoxFit.contain,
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
                        width: double.infinity,
                        height: screenHeight * 0.3,
                        fit: BoxFit.contain,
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
                      selectedLanguage == 'AR' ? itemNameAr : itemNameEn,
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

                    Text(
                      selectedLanguage == 'AR' ? descriptionAr! : descriptionEn!,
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