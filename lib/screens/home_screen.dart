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
  HomeScreen({super.key});

  // ✅ لا تعمل Get.put هنا أبداً (لأنك تضعه في main permanent)
  final HomeController controller = Get.find<HomeController>();

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;

    return Obx(() {
      // ✅ نأخذ admin مرة واحدة
      final admin = controller.adminData.value;

      final bgColor = (admin?.color ?? '').trim();
      final appBarColor =
      bgColor.isNotEmpty ? HexColor(bgColor) : Colors.white;

      return Scaffold(
        appBar: AppBar(
          title: const Text(""),
          backgroundColor: appBarColor,
          elevation: 0,
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh,color: Colors.white),
              onPressed: () => controller.refreshData(),
            ),
          ],
        ),
        body: _HomeBody(
          controller: controller,
          isTablet: isTablet,
        ),
      );
    });
  }
}

class _HomeBody extends StatelessWidget {
  const _HomeBody({
    required this.controller,
    required this.isTablet,
  });

  final HomeController controller;
  final bool isTablet;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      final admin = controller.adminData.value;
      if (admin == null) {
        return const Center(child: Text("No data available"));
      }

      final bgColorStr = (admin.backgroundColor).trim();
      final bgColor = bgColorStr.isNotEmpty ? HexColor(bgColorStr) : Colors.grey;

      final hasLocalBg = controller.backgroundPath.value.isNotEmpty &&
          File(controller.backgroundPath.value).existsSync();

      final bgNetwork = (admin.backgroundImageHomePage ?? '').trim().isNotEmpty
          ? "https://api.menu.sy/storage${admin.backgroundImageHomePage}"
          : null;

      return SizedBox.expand(
        child: Stack(
          children: [
            // ✅ مؤثرات موسمية
            const Positioned.fill(child: SeasonalAnimations()),

            // ✅ الخلفية
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  color: bgColor,
                  image: (hasLocalBg || bgNetwork != null)
                      ? DecorationImage(
                    image: hasLocalBg
                        ? FileImage(File(controller.backgroundPath.value))
                        : NetworkImage(bgNetwork!) as ImageProvider,
                    fit: BoxFit.cover,
                  )
                      : null,
                ),
              ),
            ),

            // ✅ المحتوى
            SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 10),

                  // ✅ cover
                  _CoverCard(
                    isTablet: isTablet,
                    backgroundColor: bgColorStr,
                    localPath: controller.coverPath.value,
                    networkUrl: "https://api.menu.sy/storage${admin.cover}",
                  ),

                  const SizedBox(height: 20),

                  // ✅ social icons
                  _SocialRow(admin: admin, isTablet: isTablet),

                  const SizedBox(height: 40),

                  // ✅ message
                  if ((admin.messageInHomePage ?? '').trim().isNotEmpty)
                    Text(
                      admin.messageInHomePage!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: isTablet ? 24 : 18,
                        color: admin.color.isNotEmpty
                            ? HexColor(admin.color)
                            : Colors.black,
                        fontFamily: admin.font.isNotEmpty
                            ? admin.font
                            : 'Satisfy',
                      ),
                    ),

                  const SizedBox(height: 30),

                  // ✅ logo
                  Center(
                    child: AnimatedLogo(
                      localPath: controller.logoHomePagePath.value.isNotEmpty
                          ? controller.logoHomePagePath.value
                          : controller.logoPath.value,
                      networkUrl:
                      "https://api.menu.sy/storage${admin.logoHomePage ?? ''}",
                      isTablet: isTablet,
                      logoShape: (admin.logoShape == null)
                          ? "circle"
                          : admin.logoShape == 1
                          ? "circle"
                          : admin.logoShape == 2
                          ? "rectangle"
                          : "square",
                    ),
                  ),

                  const SizedBox(height: 40),

                  // ✅ next
                  ElevatedButton(
                    onPressed: () => Get.toNamed('/admin-categories'),
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(
                        horizontal: isTablet ? 80 : 50,
                        vertical: isTablet ? 20 : 15,
                      ),
                      backgroundColor: admin.color.isNotEmpty
                          ? HexColor(admin.color)
                          : Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 3,
                    ),
                    child: Text(
                      "NEXT",
                      style: TextStyle(
                        fontSize: isTablet ? 20 : 16,
                        fontWeight: FontWeight.bold,
                        fontFamily: admin.font.isNotEmpty
                            ? admin.font
                            : 'Roboto',
                        color: admin.backgroundColor.isNotEmpty
                            ? HexColor(admin.backgroundColor)
                            : Colors.white,
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }
}

class _CoverCard extends StatelessWidget {
  const _CoverCard({
    required this.isTablet,
    required this.backgroundColor,
    required this.localPath,
    required this.networkUrl,
  });

  final bool isTablet;
  final String backgroundColor;
  final String localPath;
  final String networkUrl;

  @override
  Widget build(BuildContext context) {
    final bg = backgroundColor.isNotEmpty ? HexColor(backgroundColor) : Colors.grey;

    return Container(
      height: isTablet ? 300 : 200,
      width: double.infinity,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: _loadImageWidget(localPath, networkUrl),
    );
  }

  Widget _loadImageWidget(String localPath, String networkUrl) {
    final localOk = localPath.isNotEmpty && File(localPath).existsSync();

    if (localOk) {
      return Image.file(
        File(localPath),
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) =>
        const Center(child: Icon(Icons.broken_image, color: Colors.red)),
      );
    }

    if (networkUrl.trim().isEmpty) {
      return const Center(child: Icon(Icons.image_not_supported));
    }

    return Image.network(
      networkUrl,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return const Center(child: CircularProgressIndicator());
      },
      errorBuilder: (_, __, ___) =>
      const Center(child: Icon(Icons.broken_image, color: Colors.red)),
    );
  }
}

class _SocialRow extends StatelessWidget {
  const _SocialRow({
    required this.admin,
    required this.isTablet,
  });

  final dynamic admin; // نفس نوع admin عندك
  final bool isTablet;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        if ((admin.facebookUrl ?? '').toString().trim().isNotEmpty)
          _buildSocialIcon(
            FontAwesomeIcons.facebook,
            admin.facebookUrl,
            admin,
            isTablet: isTablet,
          ),
        SizedBox(width: isTablet ? 20 : 10),
        if ((admin.instagramUrl ?? '').toString().trim().isNotEmpty)
          _buildSocialIcon(
            FontAwesomeIcons.instagram,
            admin.instagramUrl,
            admin,
            isTablet: isTablet,
          ),
        SizedBox(width: isTablet ? 20 : 10),
        if ((admin.whatsappPhone ?? '').toString().trim().isNotEmpty)
          _buildSocialIcon(
            FontAwesomeIcons.whatsapp,
            "https://wa.me/${admin.whatsappPhone}",
            admin,
            isTablet: isTablet,
          ),
      ],
    );
  }

  Widget _buildSocialIcon(
      IconData icon,
      String url,
      admin, {
        bool isTablet = false,
      }) {
    final iconSize = isTablet ? 36.0 : 24.0;

    return IconButton(
      icon: FaIcon(icon, size: iconSize),
      color: admin.color.isNotEmpty ? HexColor(admin.color) : Colors.black,
      onPressed: () async {
        final formattedUrl =
        url.startsWith('http') ? url : 'https://$url';
        if (await canLaunchUrlString(formattedUrl)) {
          await launchUrlString(
            formattedUrl,
            mode: LaunchMode.externalApplication,
          );
        }
      },
    );
  }
}
