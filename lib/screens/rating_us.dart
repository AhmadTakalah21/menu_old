import 'dart:io';

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:Menu/controllers/home_controller.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../widgets/hex_color.dart';

class RatingPage extends StatelessWidget {
  final HomeController homeController = Get.find<HomeController>();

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
          mainAxisAlignment: MainAxisAlignment.spaceBetween, // ضبط المسافات بين العناصر
          children: [
            // عرض أيقونة المشاركة على اليسار
            PopupMenuButton<String>(
              onSelected: (value) {
                // التعامل مع اختيار المستخدم، مثل فتح الروابط
                _launchURL(value);
              },
              itemBuilder: (BuildContext context) {
                return [
                  PopupMenuItem<String>(
                    value: admin!.facebookUrl,
                    child: Row(
                      children: [
                        Icon(FontAwesomeIcons.facebook, color: Colors.blue),
                        SizedBox(width: 10),
                        Text("Facebook"),
                      ],
                    ),
                  ),
                  PopupMenuItem<String>(
                    value: admin!.instagramUrl,
                    child: Row(
                      children: [
                        Icon(FontAwesomeIcons.instagram, color: Colors.pink),
                        SizedBox(width: 10),
                        Text("Instagram"),
                      ],
                    ),
                  ),
                  PopupMenuItem<String>(
                    value: "https://wa.me/${admin?.whatsappPhone}",
                    child: Row(
                      children: [
                        Icon(FontAwesomeIcons.whatsapp, color: Colors.green),
                        SizedBox(width: 10),
                        Text("Whatsapp"),
                      ],
                    ),
                  ),
                ];
              },
              icon: Icon(
                FontAwesomeIcons.instagram ,
                color: Colors.white,
              ),
            ),

            // النص والنجوم في المنتصف
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Rating",
                  style: TextStyle(
                    fontSize: isTablet ? 20 : 16,
                    fontWeight: FontWeight.bold,
                    fontFamily: homeController.fontName.value.isNotEmpty
                        ? homeController.fontName.value
                        : 'Roboto',
                    color: admin?.backgroundColor.isNotEmpty == true
                        ? HexColor(admin!.backgroundColor)
                        : Colors.white, // تغيير اللون داخل الزر
                  ),
                ),
                Row(
                  children: List.generate(5, (index) {
                    return Icon(
                      index < 3 ? Icons.star : Icons.star_border,
                      color: index < 3 ? Colors.amber : Colors.grey,
                      size: 30,
                    );
                  }),
                ),
              ],
            ),

            // عرض اللوغو في أقصى اليمين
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
                    return const Center(child: CircularProgressIndicator());
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(Icons.error, color: Colors.red);
                  },
                ),
              ),
            ),
          ],
        ),
      ),


      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // عرض صورة الغلاف
              ClipRRect(
                borderRadius: BorderRadius.circular(20), // يمكنك تغيير القيمة لتحديد مدى التدوير
                child: CachedNetworkImage(
                  imageUrl: "https://api.menu.sy/storage${admin?.cover}",
                  width: double.infinity,
                  height: screenHeight * 0.3,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
                  errorWidget: (context, url, error) => const Icon(Icons.error, color: Colors.red),
                ),
              ),

              const SizedBox(height: 80),
              // نص "Rate Your Experience"
              Text(
                "Rate Your Experience",
                style: TextStyle(
                  fontSize: isTablet ? 30 : 24,
                  fontWeight: FontWeight.bold,
                  fontFamily: homeController.fontName.value.isNotEmpty
                      ? homeController.fontName.value
                      : 'Roboto',
                  color: admin?.color.isNotEmpty == true
                      ? HexColor(admin!.color)
                      : Colors.white, // تغيير اللون داخل الزر
                ),
              ),

              const SizedBox(height: 40),
              // عرض صور التقييم بشكل أفقي داخل إطار
              GestureDetector(
                onTap: () {
                  // هنا نقوم بتمرير الرابط الصحيح بناءً على الصورة التي تم الضغط عليها
                  String imageUrl = "";

                  // تحديد الصورة بناءً على الضغط
                  if (imageUrl == "perfectImage") {
                    imageUrl = "https://api.menu.sy/storage${admin?.perfectImage}";
                  } else if (imageUrl == "goodImage") {
                    imageUrl = "https://api.menu.sy/storage${admin?.goodImage}";
                  } else if (imageUrl == "badImage") {
                    imageUrl = "https://api.menu.sy/storage${admin?.badImage}";
                  }

                  // عرض النافذة المنبثقة مع الصورة المناسبة
                  _showImageDialog(context, imageUrl);
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white, // خلفية بيضاء
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.5),
                        spreadRadius: 1,
                        blurRadius: 5,
                      ),
                    ],
                  ),
                  padding: EdgeInsets.all(10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      // عرض صورة perfectImage
                      GestureDetector(
                        onTap: () {
                          _showImageDialog(context, "https://api.menu.sy/storage${admin?.perfectImage}");
                        },
                        child: CachedNetworkImage(
                          imageUrl: "https://api.menu.sy/storage${admin?.perfectImage}",
                          fit: BoxFit.cover,
                          placeholder: (context, url) => const CircularProgressIndicator(),
                          errorWidget: (context, url, error) => const Icon(Icons.error, color: Colors.red),
                          width: isTablet ? 120 : 80,
                          height: isTablet ? 120 : 80,
                        ),
                      ),
                      // عرض صورة goodImage
                      GestureDetector(
                        onTap: () {
                          _showImageDialog(context, "https://api.menu.sy/storage${admin?.goodImage}");
                        },
                        child: CachedNetworkImage(
                          imageUrl: "https://api.menu.sy/storage${admin?.goodImage}",
                          fit: BoxFit.cover,
                          placeholder: (context, url) => const CircularProgressIndicator(),
                          errorWidget: (context, url, error) => const Icon(Icons.error, color: Colors.red),
                          width: isTablet ? 120 : 80,
                          height: isTablet ? 120 : 80,
                        ),
                      ),
                      // عرض صورة badImage
                      GestureDetector(
                        onTap: () {
                          _showImageDialog(context, "https://api.menu.sy/storage${admin?.badImage}");
                        },
                        child: CachedNetworkImage(
                          imageUrl: "https://api.menu.sy/storage${admin?.badImage}",
                          fit: BoxFit.cover,
                          placeholder: (context, url) => const CircularProgressIndicator(),
                          errorWidget: (context, url, error) => const Icon(Icons.error, color: Colors.red),
                          width: isTablet ? 120 : 80,
                          height: isTablet ? 120 : 80,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 40),

              // زر "Next" - جعله في المنتصف
              Center(
                child: ElevatedButton(
                  onPressed: () {
                    Get.toNamed('/admin-categories'); // التوجيه إلى الصفحة التالية
                  },
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(
                      horizontal: isTablet ? 80 : 50, // التوسيع حسب حجم الشاشة
                      vertical: isTablet ? 20 : 15,
                    ),
                    backgroundColor: admin?.color.isNotEmpty == true
                        ? HexColor(admin!.color)
                        : Colors.black, // اللون من Admin
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15), // حواف دائرية للزر
                    ),
                  ),
                  child: Text(
                    "NEXT",
                    style: TextStyle(
                      fontSize: isTablet ? 20 : 16,
                      fontWeight: FontWeight.bold,
                      fontFamily: homeController.fontName.value.isNotEmpty
                          ? homeController.fontName.value
                          : 'Roboto',
                      color: admin?.backgroundColor.isNotEmpty == true
                          ? HexColor(admin!.backgroundColor)
                          : Colors.white, // تغيير اللون داخل الزر
                    ),
                  ),
                ),
              ),


            ],
          ),
        ),
      ),

    );

  }

  // دالة لعرض الصورة في نافذة منبثقة
  void _showImageDialog(BuildContext context, String imageUrl) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600; // التحديد حسب حجم الشاشة
    final admin = homeController.adminData.value; // الحصول على بيانات الـ admin

    showDialog(
      context: context,
      builder: (_) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15.0), // حواف دائرية للنافذة
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0), // مسافة داخلية للـ Padding
            child: SingleChildScrollView( // يتيح التمرير في حالة المحتوى الزائد
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // عرض الصورة المحددة
                  CachedNetworkImage(
                    imageUrl: imageUrl,
                    fit: BoxFit.contain,
                    placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
                    errorWidget: (context, url, error) => const Icon(Icons.error, color: Colors.red),
                    height: 250, // ارتفاع مناسب للصورة
                  ),
                  const SizedBox(height: 20),

                  // هنا يمكنك إضافة الملاحظات الخاصة بك
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.center, // محاذاة النصوص لليسار
                    children: [
                      // نص "أرسل لنا ملاحظاتك"
                      Text(
                        "Send Your Notes",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black, // لون النص
                        ),
                      ),
                      const SizedBox(height: 15),

                      // حقل الملاحظات
                      TextField(
                        decoration: InputDecoration(
                          labelText: 'Your Notes:',
                          labelStyle: TextStyle(
                            fontSize: 16,
                            color: Colors.black.withOpacity(0.6), // لون الحقل
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12), // حواف دائرية للحقل
                          ),
                          filled: true,
                          fillColor: Colors.grey[200], // خلفية الحقل
                        ),
                        maxLines: 3, // حقل ملاحظات متعدد الأسطر
                        style: TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 15),

                      // حقل رقم الهاتف
                      TextField(
                        keyboardType: TextInputType.phone,
                        decoration: InputDecoration(
                          labelText: 'Phone number:',
                          labelStyle: TextStyle(
                            fontSize: 16,
                            color: Colors.black.withOpacity(0.6), // لون الحقل
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12), // حواف دائرية للحقل
                          ),
                          filled: true,
                          fillColor: Colors.grey[200], // خلفية الحقل
                        ),
                        style: TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 20),

                      // زر "Next" - جعله في المنتصف
                      Center(
                        child: ElevatedButton(
                          onPressed: () {
                            Get.toNamed('/admin-categories'); // التوجيه إلى الصفحة التالية
                          },
                          style: ElevatedButton.styleFrom(
                            padding: EdgeInsets.symmetric(
                              horizontal: isTablet ? 80 : 50, // التوسيع حسب حجم الشاشة
                              vertical: isTablet ? 20 : 15,
                            ),
                            backgroundColor: admin?.color.isNotEmpty == true
                                ? HexColor(admin!.color)
                                : Colors.black, // اللون من Admin
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15), // حواف دائرية للزر
                            ),
                          ),
                          child: Text(
                            "NEXT",
                            style: TextStyle(
                              fontSize: isTablet ? 20 : 16,
                              fontWeight: FontWeight.bold,
                              fontFamily: homeController.fontName.value.isNotEmpty
                                  ? homeController.fontName.value
                                  : 'Roboto',
                              color: admin?.backgroundColor.isNotEmpty == true
                                  ? HexColor(admin!.backgroundColor)
                                  : Colors.white, // تغيير اللون داخل الزر
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20), // إضافة مساحة بين الزر والنافذة
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }






  // دالة لفتح الرابط عند الضغط على أي من الأيقونات
  void _launchURL(String url) async {
    // تحقق من صحة الرابط أولًا
    if (await canLaunch(url)) {
      await launch(url); // فتح الرابط
    } else {
      print("Could not launch $url");
    }
  }


  /// ✅ وظيفة بناء الأيقونات الاجتماعية
  // Widget _buildSocialIcon(IconData icon, String url, admin, {bool isTablet = false}) {
  //   final iconSize = isTablet ? 36.0 : 24.0;
  //
  //   return IconButton(
  //     icon: FaIcon(
  //       icon,
  //       size: iconSize,
  //     ),
  //     color:  Colors.white,
  //     onPressed: () async {
  //       final formattedUrl = url.startsWith('http') ? url : 'https://$url';
  //       try {
  //         if (await canLaunchUrlString(formattedUrl)) {
  //           await launchUrlString(formattedUrl, mode: LaunchMode.externalApplication);
  //         }
  //       } catch (e) {
  //         print('Error launching URL: $e');
  //       }
  //     },
  //   );
  // }
}
