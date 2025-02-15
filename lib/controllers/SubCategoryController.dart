import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/Admin_model.dart';
import '../models/SubCategoryResponse.dart';
import '../services/SubCategoryService.dart';
import '../controllers/home_controller.dart';

class SubCategoryController extends GetxController {
  var adminData = Rxn<AdminModel>();
  final isLoading = true.obs;
  final subCategories = <SubCategory>[].obs;
  final backgroundColor = ''.obs;
  final fontColor = ''.obs;
  final fontName = ''.obs;
  final currentLanguage = 'ar'.obs;
  final selectedLanguage = 'AR'.obs;

  late AdminModel adminModel;
  final HomeController homeController = Get.find<HomeController>();

  String get logoPath {
    if (homeController.logoPath.value.isNotEmpty &&
        File(homeController.logoPath.value).existsSync()) {
      return homeController.logoPath.value;
    }
    return ''; // إذا لم يتم تحميل الصورة محليًا
  }

  @override
  void onInit() {
    super.onInit();
    final arguments = Get.arguments ?? {};
    adminModel = AdminModel.fromJson(arguments['adminModel'] ?? {});

    // إعداد القيم الافتراضية
    backgroundColor.value = adminModel.backgroundColor ?? '#FFFFFF';
    fontColor.value = adminModel.fColorSub ?? '#000000';
    fontName.value = adminModel.font ?? 'DefaultFont';

    final masterId = arguments['masterId'] ?? 0;
    if (masterId != 0) {
      loadLocalSubcategories(masterId); // تحميل البيانات المحلية
      fetchSubCategories(masterId); // جلب البيانات من السيرفر
    } else {
      print("Error: Master ID is missing");
    }
  }

  void fetchSubCategories(int masterId) async {
    try {
      isLoading.value = true;

      // التحقق من الاتصال بالإنترنت
      bool isConnected = await homeController.isConnectedToInternet();
      if (isConnected) {
        print("Fetching subcategories from server...");
        final response = await SubCategoryService(currentLanguage.value)
            .fetchSubCategories(masterId);

        // تنزيل الصور وتحديث المسارات المحلية
        for (var subCategory in response.data) {
          subCategory.localImagePath = await downloadAndSaveImage(
            completeUrl(subCategory.imageUrl),
            'subCategory_${subCategory.id}.png',
          );
        }
        subCategories.value = response.data;

        // تخزين البيانات محليًا
        await saveLocalSubcategories(masterId, response.data);
        print("Subcategories fetched from server and saved locally.");
      } else {
        print("No internet connection. Loading subcategories from local storage...");
        await loadLocalSubcategories(masterId);
      }
    } catch (error) {
      print("Error fetching subcategories: $error");
      await loadLocalSubcategories(masterId); // تحميل البيانات المحلية كبديل
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> saveLocalSubcategories(
      int masterId, List<SubCategory> subcategories) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // تحميل البيانات الحالية من التخزين
      final existingDataJson = prefs.getString('subcategoriesData');
      Map<String, dynamic> existingData = {};

      if (existingDataJson != null) {
        existingData = Map<String, dynamic>.from(json.decode(existingDataJson));
      }

      // تحديث البيانات بإضافة أو تعديل المفتاح masterId
      existingData[masterId.toString()] = subcategories.map((e) => e.toJson()).toList();

      // تخزين البيانات المحدثة
      await prefs.setString(
        'subcategoriesData',
        json.encode(existingData),
      );

      print("Subcategories saved locally for masterId: $masterId.");
    } catch (error) {
      print("Error saving subcategories locally: $error");
    }
  }

  Future<void> loadLocalSubcategories(int masterId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final subcategoriesJson = prefs.getString('subcategoriesData');

      if (subcategoriesJson != null) {
        final loadedData = Map<String, dynamic>.from(json.decode(subcategoriesJson));
        if (loadedData.containsKey(masterId.toString())) {
          final localSubcategories = (loadedData[masterId.toString()] as List)
              .map((e) => SubCategory.fromJson(e))
              .toList();

          // تحديث المسارات المحلية للصور
          final directory = await getApplicationDocumentsDirectory();
          for (var subCategory in localSubcategories) {
            final filePath = '${directory.path}/subCategory_${subCategory.id}.png';
            if (File(filePath).existsSync()) {
              subCategory.localImagePath = filePath;
            } else {
              subCategory.localImagePath = '';
            }
          }
          subCategories.value = localSubcategories;
          print("Subcategories loaded from local storage for masterId: $masterId.");
        } else {
          print("No subcategories found for masterId: $masterId.");
        }
      } else {
        print("No local subcategories found.");
      }
    } catch (error) {
      print("Error loading local subcategories: $error");
    }
  }

  Future<String> downloadAndSaveImage(String url, String fileName) async {
    try {
      final completeUrl = url.startsWith('http')
          ? url
          : 'https://api.menu.sy/storage$url';

      final directory = await getApplicationDocumentsDirectory();
      final filePath = '${directory.path}/$fileName';

      if (File(filePath).existsSync()) {
        print("Image already exists locally: $filePath");
        return filePath;
      }

      final response = await HttpClient()
          .getUrl(Uri.parse(Uri.encodeFull(completeUrl)))
          .then((req) => req.close());

      if (response.statusCode != 200) {
        throw Exception("Failed to download image: Status Code ${response.statusCode}");
      }

      final file = File(filePath);
      await response.pipe(file.openWrite());
      print("Image successfully saved at: $filePath");

      return filePath;
    } catch (error) {
      print("Error downloading or saving image: $error");
      return '';
    }
  }

  String completeUrl(String url) {
    if (!url.startsWith('http')) {
      return 'https://api.menu.sy/storage$url';
    }
    return url;
  }

  void updateLanguage(String language) {
    selectedLanguage.value = language;
    final masterId = Get.arguments?['masterId'] ?? 0;
    if (masterId != 0) {
      fetchSubCategories(masterId);
    } else {
      print("Error: Master ID is missing");
    }
  }
}
