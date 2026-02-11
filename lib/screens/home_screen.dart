import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher_string.dart';
import '../controllers/home_controller.dart';
import '../widgets/Animation logo.dart';
import '../widgets/Seasonal Animations.dart';
import '../widgets/hex_color.dart';

class HomeScreen extends StatelessWidget {
  final HomeController controller = Get.put(HomeController());

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;

    return Scaffold(
      appBar: AppBar(
        title: const Text(""),
        backgroundColor: controller.adminData.value != null &&
            controller.adminData.value?.backgroundColor != null &&
            controller.adminData.value!.backgroundColor.isNotEmpty
            ? HexColor(controller.adminData.value!.backgroundColor)
            : Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () async {
              try {
                await controller.refreshData();
              } catch (e) {
                print("Error during refresh: $e");
              }
            },
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final admin = controller.adminData.value;
        if (admin == null) {
          return const Center(child: Text("No data available"));
        }

        return SizedBox(
          width: double.infinity,
          height: MediaQuery.of(context).size.height,
          child: Stack(
            children: [
              // تأثيرات موسمية في الخلفية
              Positioned.fill(
                child: SeasonalAnimations(), // إضافة تأثيرات موسمية هنا
              ),
              /// ✅ الخلفية تغطي الشاشة بالكامل
              Positioned.fill(
                child: Container(
                  width: double.infinity,
                  height: MediaQuery.of(context).size.height,
                  decoration: BoxDecoration(
                    color: controller.adminData.value?.backgroundColor != null &&
                        controller.adminData.value!.backgroundColor.isNotEmpty
                        ? HexColor(controller.adminData.value!.backgroundColor)
                        : Colors.grey, // ✅ اللون الافتراضي إذا لم يكن هناك لون محدد
                    image: (controller.backgroundPath.value.isNotEmpty ||
                        (admin.backgroundImageHomePage?.isNotEmpty ?? false))
                        ? DecorationImage(
                      image: controller.backgroundPath.value.isNotEmpty
                          ? FileImage(File(controller.backgroundPath.value))
                          : NetworkImage("https://api.menu.sy/storage${admin.backgroundImageHomePage}") as ImageProvider,
                      fit: BoxFit.cover,
                    )
                        : null, // ✅ لا تضف صورة إذا لم تكن متوفرة
                  ),
                ),
              ),


              /// ✅ المحتوى فوق الخلفية
              SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      /// ✅ صورة الغلاف (cover)
                      Container(
                        height: isTablet ? 300 : 200,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: admin.backgroundColor.isNotEmpty
                              ? HexColor(admin.backgroundColor)
                              : Colors.grey,
                          borderRadius: BorderRadius.circular(20), // ✅ الحواف الدائرية
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1), // ✅ إضافة ظل خفيف
                              blurRadius: 8,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias, // ✅ لضمان اقتصاص الصورة داخل الحواف الدائرية
                        child: loadImageWidget(
                          controller.coverPath.value,
                          "https://api.menu.sy/storage${admin.cover}",
                        ),
                      ),


                      const SizedBox(height: 20),

                      /// ✅ أيقونات التواصل الاجتماعي
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          if (admin.facebookUrl.isNotEmpty)
                            _buildSocialIcon(
                              FontAwesomeIcons.facebook,
                              admin.facebookUrl,
                              admin,
                              isTablet: isTablet,
                            ),
                          SizedBox(width: isTablet ? 20 : 10),
                          if (admin.instagramUrl.isNotEmpty)
                            _buildSocialIcon(
                              FontAwesomeIcons.instagram,
                              admin.instagramUrl,
                              admin,
                              isTablet: isTablet,
                            ),
                          SizedBox(width: isTablet ? 20 : 10),
                          if (admin.whatsappPhone.isNotEmpty)
                            _buildSocialIcon(
                              FontAwesomeIcons.whatsapp,
                              "https://wa.me/${admin.whatsappPhone}",
                              admin,
                              isTablet: isTablet,
                            ),
                        ],
                      ),

                      const SizedBox(height: 40),

                      /// ✅ رسالة الترحيب فوق اللوغو
                      if (admin.messageInHomePage != null &&
                          admin.messageInHomePage!.isNotEmpty)
                        Text(
                          admin.messageInHomePage!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: isTablet ? 24 : 18,
                            color: admin.color.isNotEmpty
                                ? HexColor(admin.color)
                                : Colors.black,
                            fontFamily: controller.fontName.value.isNotEmpty
                                ? controller.fontName.value
                                : 'Satisfy',
                          ),
                        ),
                      const SizedBox(height: 40),

                      /// ✅ صورة اللوغو مع الحركة

                      Center(
                        child: AnimatedLogo(
                              localPath: controller.logoHomePagePath.value.isNotEmpty
                                  ? controller.logoHomePagePath.value // في حال وجود مسار الشعار الخاص بالصفحة الرئيسية
                                  : controller.logoPath.value, // في حال الشعار الأساسي
                              networkUrl:
                              "https://api.menu.sy/storage${admin.logoHomePage ?? ''}", // استخدام قيمة fallback في حال عدم وجود قيمة للشعار
                              isTablet: isTablet,
                              logoShape: (admin.logoShape == null)
                                  ? "circle" // إذا كانت logoShape فارغة أو null، نستخدم الشكل الدائري
                                  : admin.logoShape == 1
                                  ? "circle"
                                  : admin.logoShape == 2
                                  ? "rectangle"
                                  : "square", // استخدام القيم 1 و 2 و 3 للشكل
                            ),
                      ),




                      const SizedBox(height: 20),

                      /// ✅ رسالة الترحيب
                      // if (admin.welcome.isNotEmpty)
                      //   Text(
                      //     admin.welcome,
                      //     style: TextStyle(
                      //       fontSize: isTablet ? 24 : 18,
                      //       color: admin.color.isNotEmpty
                      //           ? HexColor(admin.color)
                      //           : Colors.black,
                      //       fontFamily: controller.fontName.value.isNotEmpty
                      //           ? controller.fontName.value
                      //           : 'Satisfy',
                      //     ),
                      //   ),

                      const SizedBox(height: 40),

                      /// ✅ زر "NEXT"
                      ElevatedButton(
                        onPressed: () {
                          Get.toNamed('/admin-categories');
                        },
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.symmetric(
                            horizontal: isTablet ? 80 : 50,
                            vertical: isTablet ? 20 : 15,
                          ),
                          backgroundColor: admin.color.isNotEmpty
                              ? HexColor(admin.color)
                              : Colors.black,
                          textStyle: TextStyle(
                            fontSize: isTablet ? 20 : 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        child: Text(
                          "NEXT",
                          style: TextStyle(
                            fontSize: isTablet ? 20 : 16,
                            fontWeight: FontWeight.bold,
                            fontFamily: controller.fontName.value.isNotEmpty
                                ? controller.fontName.value
                                : 'Roboto',
                            color: admin.color.isNotEmpty
                                ? HexColor(admin.backgroundColor)
                                : Colors.black,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  /// ✅ وظيفة تحميل الصورة محليًا أو من الإنترنت
  Widget loadImageWidget(String localPath, String networkUrl) {
    if (localPath.isNotEmpty && File(localPath).existsSync()) {
      return Image.file(
        File(localPath),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return const Icon(Icons.error, color: Colors.red);
        },
      );
    } else {
      return Image.network(
        networkUrl,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return const Center(child: CircularProgressIndicator());
        },
        errorBuilder: (context, error, stackTrace) {
          return const Icon(Icons.error, color: Colors.red);
        },
      );
    }
  }

  /// ✅ وظيفة بناء الأيقونات الاجتماعية
  Widget _buildSocialIcon(IconData icon, String url, admin, {bool isTablet = false}) {
    final iconSize = isTablet ? 36.0 : 24.0;

    return IconButton(
      icon: FaIcon(
        icon,
        size: iconSize,
      ),
      color: admin.color.isNotEmpty ? HexColor(admin.color) : Colors.black,
      onPressed: () async {
        final formattedUrl = url.startsWith('http') ? url : 'https://$url';
        try {
          if (await canLaunchUrlString(formattedUrl)) {
            await launchUrlString(formattedUrl, mode: LaunchMode.externalApplication);
          }
        } catch (e) {
          print('Error launching URL: $e');
        }
      },
    );
  }
}


//Center(
//                         child: Container(
//                           // تحديد الأبعاد بناءً على قيمة logoShape
//                           width: (admin.logoShape == null || admin.logoShape == 1) // دائرية
//                               ? 150
//                               : (admin.logoShape == 2 // مستطيل
//                               ? 250
//                               : 170), // مربع أو مستطيل
//                           height: (admin.logoShape == null || admin.logoShape == 1) // دائرية
//                               ? 150
//                               : (admin.logoShape == 2 // مستطيل
//                               ? 110
//                               : 170), // مربع
//                           decoration: BoxDecoration(
//                             // إضافة حواف دائرية فقط إذا كانت logoShape = 1 (دائري)
//                             borderRadius: (admin.logoShape == 2 || admin.logoShape == 3)
//                                 ? BorderRadius.circular(0) // لا حاجة لحواف دائرية إذا كانت مستطيل أو مربع
//                                 : BorderRadius.circular(16), // الشكل الدائري
//                             shape: (admin.logoShape == null || admin.logoShape == 1)
//                                 ? BoxShape.circle // الشكل الدائري إذا كانت القيمة 1
//                                 : (admin.logoShape == 2
//                                 ? BoxShape.rectangle // الشكل المستطيل إذا كانت القيمة 2
//                                 : BoxShape.rectangle), // الشكل المربع إذا كانت القيمة 3
//                             boxShadow: admin.emptyImage == '1'
//                                 ? [] // لا يتم إضافة box shadow عندما تكون emptyImage = "1"
//                                 : [
//                               BoxShadow(
//                                 offset: const Offset(0, 4),
//                                 color: Colors.white60.withOpacity(0.1),
//                                 blurRadius: 1,
//                               )
//                             ],
//                           ),
//                           child: Opacity(
//                             opacity: 0.7,
//                             child: AnimatedLogo(
//                               localPath: controller.logoHomePagePath.value.isNotEmpty
//                                   ? controller.logoHomePagePath.value // في حال وجود مسار الشعار الخاص بالصفحة الرئيسية
//                                   : controller.logoPath.value, // في حال الشعار الأساسي
//                               networkUrl:
//                               "https://api.menu.sy/storage${admin.logoHomePage ?? ''}", // استخدام قيمة fallback في حال عدم وجود قيمة للشعار
//                               isTablet: isTablet,
//                               logoShape: (admin.logoShape == null || admin.logoShape!.trim().isEmpty)
//                                   ? "circle" // إذا كانت logoShape فارغة أو null، نستخدم الشكل الدائري
//                                   : admin.logoShape == 1
//                                   ? "circle"
//                                   : admin.logoShape == 2
//                                   ? "rectangle"
//                                   : "square", // استخدام القيم 1 و 2 و 3 للشكل
//                             ),
//                           ),
//                         ),
//                       ),