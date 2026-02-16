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
        iconTheme: const IconThemeData(
          color: Colors.white,
        ),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            PopupMenuButton<String>(
              onSelected: (value) {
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
                FontAwesomeIcons.instagram,
                color: Colors.white,
              ),
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Rating",
                  style: TextStyle(
                    fontSize: isTablet ? 20 : 16,
                    fontWeight: FontWeight.bold,
                    fontFamily: admin!.font.isNotEmpty ? admin.font : 'Roboto',
                    color: admin?.backgroundColor.isNotEmpty == true
                        ? HexColor(admin!.backgroundColor)
                        : Colors.white,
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
                          return const Center(
                              child: CircularProgressIndicator());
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
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: CachedNetworkImage(
                  imageUrl: "https://api.menu.sy/storage${admin?.cover}",
                  width: double.infinity,
                  height: screenHeight * 0.3,
                  fit: BoxFit.cover,
                  placeholder: (context, url) =>
                      const Center(child: CircularProgressIndicator()),
                  errorWidget: (context, url, error) =>
                      const Icon(Icons.error, color: Colors.red),
                ),
              ),
              const SizedBox(height: 80),
              Text(
                "Rate Your Experience",
                style: TextStyle(
                  fontSize: isTablet ? 30 : 24,
                  fontWeight: FontWeight.bold,
                  fontFamily: admin!.font.isNotEmpty ? admin.font : 'Roboto',
                  color: admin?.color.isNotEmpty == true
                      ? HexColor(admin!.color)
                      : Colors.white,
                ),
              ),
              const SizedBox(height: 40),
              GestureDetector(
                onTap: () {
                  String imageUrl = "";

                  if (imageUrl == "perfectImage") {
                    imageUrl =
                        "https://api.menu.sy/storage${admin?.perfectImage}";
                  } else if (imageUrl == "goodImage") {
                    imageUrl = "https://api.menu.sy/storage${admin?.goodImage}";
                  } else if (imageUrl == "badImage") {
                    imageUrl = "https://api.menu.sy/storage${admin?.badImage}";
                  }

                  _showImageDialog(context, imageUrl);
                },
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
                  padding: EdgeInsets.all(10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      GestureDetector(
                        onTap: () {
                          _showImageDialog(context,
                              "https://api.menu.sy/storage${admin?.perfectImage}");
                        },
                        child: CachedNetworkImage(
                          imageUrl:
                              "https://api.menu.sy/storage${admin?.perfectImage}",
                          fit: BoxFit.cover,
                          placeholder: (context, url) =>
                              const CircularProgressIndicator(),
                          errorWidget: (context, url, error) =>
                              const Icon(Icons.error, color: Colors.red),
                          width: isTablet ? 120 : 80,
                          height: isTablet ? 120 : 80,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          _showImageDialog(context,
                              "https://api.menu.sy/storage${admin?.goodImage}");
                        },
                        child: CachedNetworkImage(
                          imageUrl:
                              "https://api.menu.sy/storage${admin?.goodImage}",
                          fit: BoxFit.cover,
                          placeholder: (context, url) =>
                              const CircularProgressIndicator(),
                          errorWidget: (context, url, error) =>
                              const Icon(Icons.error, color: Colors.red),
                          width: isTablet ? 120 : 80,
                          height: isTablet ? 120 : 80,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          _showImageDialog(context,
                              "https://api.menu.sy/storage${admin?.badImage}");
                        },
                        child: CachedNetworkImage(
                          imageUrl:
                              "https://api.menu.sy/storage${admin?.badImage}",
                          fit: BoxFit.cover,
                          placeholder: (context, url) =>
                              const CircularProgressIndicator(),
                          errorWidget: (context, url, error) =>
                              const Icon(Icons.error, color: Colors.red),
                          width: isTablet ? 120 : 80,
                          height: isTablet ? 120 : 80,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 40),
              Center(
                child: ElevatedButton(
                  onPressed: () {
                    Get.toNamed('/admin-categories');
                  },
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(
                      horizontal: isTablet ? 80 : 50,
                      vertical: isTablet ? 20 : 15,
                    ),
                    backgroundColor: admin?.color.isNotEmpty == true
                        ? HexColor(admin!.color)
                        : Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: Text(
                    "NEXT",
                    style: TextStyle(
                      fontSize: isTablet ? 20 : 16,
                      fontWeight: FontWeight.bold,
                      fontFamily:
                          admin!.font.isNotEmpty ? admin.font : 'Roboto',
                      color: admin?.backgroundColor.isNotEmpty == true
                          ? HexColor(admin!.backgroundColor)
                          : Colors.white,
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

  void _showImageDialog(BuildContext context, String imageUrl) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;
    final admin = homeController.adminData.value;

    showDialog(
      context: context,
      builder: (_) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15.0),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CachedNetworkImage(
                    imageUrl: imageUrl,
                    fit: BoxFit.contain,
                    placeholder: (context, url) =>
                        const Center(child: CircularProgressIndicator()),
                    errorWidget: (context, url, error) =>
                        const Icon(Icons.error, color: Colors.red),
                    height: 250,
                  ),
                  const SizedBox(height: 20),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        "Send Your Notes",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 15),
                      TextField(
                        decoration: InputDecoration(
                          labelText: 'Your Notes:',
                          labelStyle: TextStyle(
                            fontSize: 16,
                            color: Colors.black.withOpacity(0.6),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: Colors.grey[200],
                        ),
                        maxLines: 3,
                        style: TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 15),
                      TextField(
                        keyboardType: TextInputType.phone,
                        decoration: InputDecoration(
                          labelText: 'Phone number:',
                          labelStyle: TextStyle(
                            fontSize: 16,
                            color: Colors.black.withOpacity(0.6),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: Colors.grey[200],
                        ),
                        style: TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 20),
                      Center(
                        child: ElevatedButton(
                          onPressed: () {
                            Get.toNamed('/admin-categories');
                          },
                          style: ElevatedButton.styleFrom(
                            padding: EdgeInsets.symmetric(
                              horizontal: isTablet ? 80 : 50,
                              vertical: isTablet ? 20 : 15,
                            ),
                            backgroundColor: admin?.color.isNotEmpty == true
                                ? HexColor(admin!.color)
                                : Colors.black,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          child: Text(
                            "NEXT",
                            style: TextStyle(
                              fontSize: isTablet ? 20 : 16,
                              fontWeight: FontWeight.bold,
                              fontFamily: admin!.font.isNotEmpty
                                  ? admin.font
                                  : 'Roboto',
                              color: admin?.backgroundColor.isNotEmpty == true
                                  ? HexColor(admin!.backgroundColor)
                                  : Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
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

  void _launchURL(String url) async {
    if (await canLaunch(url)) {
      await launch(url);
    } else {
      print("Could not launch $url");
    }
  }
}
