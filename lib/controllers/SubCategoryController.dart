import 'dart:convert';
import 'dart:io';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/Admin_model.dart';
import '../models/SubCategoryResponse.dart';
import '../services/SubCategoryService.dart';
import '../controllers/home_controller.dart';

class SubCategoryController extends GetxController {
  final isLoading = true.obs;
  final subCategories = <SubCategory>[].obs;
  final errorMessage = ''.obs;
  final backgroundColor = ''.obs;
  final fontColor = ''.obs;
  final fontName = ''.obs;
  final currentLanguage = 'en'.obs; // تعيين اللغة الافتراضية
  final selectedLanguage = 'en'.obs;

  late final int masterId;
  late final AdminModel adminModel;
  final HomeController homeController = Get.find<HomeController>();

  @override
  void onInit() {
    super.onInit();
    final arguments = Get.arguments ?? {};
    adminModel = AdminModel.fromJson(arguments['adminModel'] ?? {});    masterId = arguments['masterId'] ?? 0;

    // إعداد القيم الافتراضية
    backgroundColor.value = adminModel.backgroundColor ?? '#FFFFFF';
    fontColor.value = adminModel.fColorSub ?? '#000000';
    fontName.value = adminModel.font ?? 'DefaultFont';

    if (masterId != 0) {
      initializeData();
    } else {
      errorMessage.value = 'Master ID is missing';
      isLoading.value = false;
    }
  }

  Future<void> initializeData() async {
    try {
      isLoading(true);
      errorMessage('');

      bool isConnected = await homeController.isConnectedToInternet();
      if (isConnected) {
        await fetchSubCategoriesFromServer();
      } else {
        await loadLocalSubcategories();
      }
    } catch (e) {
      errorMessage.value = 'Failed to load data: ${e.toString()}';
      print('Error initializing data: $e');
    } finally {
      isLoading(false);
    }
  }

  Future<void> fetchSubCategoriesFromServer() async {
    try {
      print('Fetching subcategories for masterId: $masterId');
      final response = await SubCategoryService(currentLanguage.value)
          .fetchSubCategories(masterId);

      if (response.data.isEmpty) {
        print('No subcategories found for masterId: $masterId');
        return;
      }

      // تنزيل الصور وتحديث المسارات المحلية
      for (var subCategory in response.data) {
        if (subCategory.imageUrl.isNotEmpty) {
          subCategory.localImagePath = await downloadAndSaveImage(
            completeUrl(subCategory.imageUrl),
            'subCategory_${subCategory.id}.png',
          );
        }
      }

      subCategories.assignAll(response.data);
      await saveLocalSubcategories(response.data);
      print('Successfully loaded ${response.data.length} subcategories');
    } catch (e) {
      errorMessage.value = 'Server error: ${e.toString()}';
      print('Error fetching subcategories: $e');
      await loadLocalSubcategories(); // Fallback to local data
    }
  }

  Future<void> saveLocalSubcategories(List<SubCategory> categories) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final Map<String, dynamic> allData = {};

      // تحميل البيانات الحالية إذا وجدت
      final existingData = prefs.getString('subcategoriesData');
      if (existingData != null) {
        allData.addAll(json.decode(existingData));
      }

      // تحديث البيانات الحالية
      allData[masterId.toString()] = categories.map((e) => e.toJson()).toList();

      await prefs.setString('subcategoriesData', json.encode(allData));
      print('Saved ${categories.length} subcategories locally for masterId: $masterId');
    } catch (e) {
      print('Error saving subcategories locally: $e');
    }
  }

  Future<void> loadLocalSubcategories() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final subcategoriesJson = prefs.getString('subcategoriesData');

      if (subcategoriesJson == null || subcategoriesJson.isEmpty) {
        print('No local subcategories data found');
        return;
      }

      final allData = Map<String, dynamic>.from(json.decode(subcategoriesJson));
      final categoriesJson = allData[masterId.toString()];

      if (categoriesJson == null) {
        print('No subcategories found for masterId: $masterId');
        return;
      }

      final localSubcategories = (categoriesJson as List)
          .map((e) => SubCategory.fromJson(e))
          .toList();

      // التحقق من وجود الصور المحلية
      final directory = await getApplicationDocumentsDirectory();
      for (var subCategory in localSubcategories) {
        final filePath = '${directory.path}/subCategory_${subCategory.id}.png';
        subCategory.localImagePath = File(filePath).existsSync() ? filePath : '';
      }

      subCategories.assignAll(localSubcategories);
      print('Loaded ${localSubcategories.length} subcategories from local storage');
    } catch (e) {
      errorMessage.value = 'Error loading local data';
      print('Error loading local subcategories: $e');
    }
  }

  Future<String> downloadAndSaveImage(String url, String fileName) async {
    try {
      if (url.isEmpty) return '';

      final completeUrl = url.startsWith('http')
          ? url
          : 'https://api.menu.sy/storage${url.startsWith('/') ? url : '/$url'}';

      final directory = await getApplicationDocumentsDirectory();
      final filePath = '${directory.path}/$fileName';

      if (File(filePath).existsSync()) {
        return filePath;
      }

      final httpClient = HttpClient();
      try {
        final request = await httpClient.getUrl(Uri.parse(completeUrl));
        final response = await request.close();

        if (response.statusCode != 200) {
          throw Exception('Failed to download image: ${response.statusCode}');
        }

        await response.pipe(File(filePath).openWrite());
        return filePath;
      } finally {
        httpClient.close();
      }
    } catch (e) {
      print('Error downloading image: $e');
      return '';
    }
  }

  String completeUrl(String url) {
    if (url.isEmpty) return '';
    if (!url.startsWith('http')) {
      return 'https://api.menu.sy/storage${url.startsWith('/') ? url : '/$url'}';
    }
    return url;
  }

  void updateLanguage(String language) {
    selectedLanguage.value = language;
    currentLanguage.value = language;
    if (masterId != 0) {
      initializeData();
    }
  }

  Future<void> retryLoading() async {
    if (masterId != 0) {
      await initializeData();
    }
  }
}