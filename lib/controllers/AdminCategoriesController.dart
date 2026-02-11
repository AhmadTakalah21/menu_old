import 'dart:convert';
import 'dart:io';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/AdminCategoriesResponse.dart';
import '../services/admin_categories_service.dart';
import '../models/admin_model.dart';
import '../models/advertisement_model.dart';
import '../services/admin_service.dart';
import 'home_controller.dart';

class AdminCategoriesController extends GetxController {
  var adminData = Rxn<AdminModel>();
  final isLoading = true.obs;
  final categories = <AdminCategory>[].obs;
  final advertisements = <Advertisement>[].obs;
  final coverImage = ''.obs;
  final logoImage = ''.obs;
  final backgroundColor = ''.obs;
  final fontColor = ''.obs;
  final fontName = ''.obs;
  final currentLanguage = 'en'.obs;
  final selectedLanguage = 'en'.obs;
  final logoPath = ''.obs;
  final coverImagePath = ''.obs;

  final HomeController homeController = Get.find<HomeController>();

  @override
  void onInit() {
    super.onInit();
    const adminId = 137;
    loadLocalData();
    fetchAllData(adminId);
  }

  void updateLanguage(String language) {
    selectedLanguage.value = language;
    currentLanguage.value = language;
    fetchAllData(137);
  }

  Future<void> fetchAllData(int adminId) async {
    try {
      isLoading(true);
      bool isConnected = await homeController.isConnectedToInternet();

      if (isConnected) {
        await homeController.fetchAdminData();
        await fetchAdminCategories(adminId);
        await fetchAdvertisements(adminId);
        print('✅ تم جلب جميع البيانات من السيرفر بنجاح');
      } else {
        print('📴 لا يوجد اتصال بالإنترنت. جاري تحميل البيانات المحلية');
        loadLocalData();
      }
    } catch (error) {
      print('❌ خطأ في جلب البيانات: $error');
      loadLocalData();
    } finally {
      isLoading(false);
    }
  }

  Future<void> fetchAdminCategories(int adminId) async {
    try {
      print('🔍 جلب الأصناف بلغة: ${currentLanguage.value}');
      final response = await AdminCategoriesService(currentLanguage.value)
          .fetchAdminCategories(adminId);

      if (response.categories.isEmpty) {
        print('⚠️ لم يتم استلام أي أصناف من API');
        return;
      }

      // تحديث المسارات المحلية للصور
      for (var category in response.categories) {
        if (category.imageUrl.isNotEmpty) {
          category.localImagePath = await downloadAndSaveImage(
            completeUrl(category.imageUrl),
            '${category.id}_category.png',
          );
          print('🖼️ تم حفظ صورة الصنف محليًا: ${category.localImagePath}');
        }
      }

      categories.value = response.categories;
      saveLocalCategories(response.categories);
      print('✅ تم تحميل ${categories.length} أصناف بنجاح');
    } catch (error) {
      print('❌ خطأ في جلب الأصناف: $error');
      categories.clear();
    }
  }

  Future<void> fetchAdvertisements(int adminId) async {
    try {
      print('🔍 جلب الإعلانات بلغة: ${currentLanguage.value}');
      final adsList = await AdminCategoriesService(currentLanguage.value)
          .fetchAdvertisements(adminId);

      if (adsList.isEmpty) {
        print('ℹ️ لا توجد إعلانات متاحة لهذا المسؤول');
        advertisements.clear();
        await clearCachedAdsImages();
        await saveLocalAdvertisements([]);
        return;
      }

      await clearCachedAdsImages();

      for (var ad in adsList) {
        if (ad.imageUrl.isNotEmpty) {
          final adUrl = completeUrl(ad.imageUrl);
          final extension = getImageExtension(adUrl);
          ad.localImagePath = await downloadAndSaveImage(
            adUrl,
            '${ad.id}_ad$extension',
          );
          print('🖼️ تم حفظ صورة الإعلان محليًا: ${ad.localImagePath}');
        }
      }

      advertisements.value = adsList;
      await saveLocalAdvertisements(adsList);
      print('✅ تم تحميل ${advertisements.length} إعلان بنجاح');
    } catch (error) {
      print('❌ خطأ في جلب الإعلانات: $error');
      advertisements.clear();
    }
  }

  String getImageExtension(String url) {
    try {
      final uri = Uri.parse(url);
      final segments = uri.pathSegments;
      if (segments.isNotEmpty) {
        final lastSegment = segments.last;
        if (lastSegment.contains('.')) {
          return lastSegment.substring(lastSegment.lastIndexOf('.'));
        }
      }
    } catch (e) {
      print('❌ خطأ في تحليل امتداد الصورة: $e');
    }
    return '.jpg';
  }

  Future<void> clearCachedAdsImages() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final files = directory.listSync();

      for (var file in files) {
        if (file is File && file.path.contains('_ad')) {
          await file.delete();
          print('🗑️ تم حذف صورة الإعلان: ${file.path}');
        }
      }
      print('✅ تم حذف جميع صور الإعلانات المخزنة مؤقتًا');
    } catch (e) {
      print('❌ خطأ في حذف الصور المخزنة: $e');
    }
  }

  Future<void> clearOldData() async {
    categories.clear();
    advertisements.clear();
    await saveLocalCategories([]);
    await saveLocalAdvertisements([]);
    print('✅ تم مسح البيانات القديمة');
  }

  String completeUrl(String url) {
    if (url.isEmpty) return '';
    if (!url.startsWith('http')) {
      return 'https://api.menu.sy/storage${url.startsWith('/') ? url : '/$url'}';
    }
    return url;
  }

  void loadLocalData() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // تحميل بيانات المسؤول
      final adminDataJson = prefs.getString('adminData');
      if (adminDataJson != null) {
        final adminData = AdminModel.fromJson(json.decode(adminDataJson));
        coverImage.value = adminData.cover ?? '';
        backgroundColor.value = adminData.backgroundColor ?? 'FFFFFF';
        fontColor.value = adminData.color ?? '000000';
        fontName.value = adminData.font ?? 'DefaultFont';

        // تحميل مسارات الصور المحلية
        final directory = await getApplicationDocumentsDirectory();
        final coverFilePath = '${directory.path}/cover.png';

        if (File(coverFilePath).existsSync()) {
          coverImagePath.value = coverFilePath;
        } else {
          print('🚫 صورة الغلاف غير موجودة محليًا');
          coverImagePath.value = '';
        }
      }

      // تحميل الأصناف المخزنة
      categories.value = await loadLocalCategories();
      print('📁 عدد الأصناف المحملة محليًا: ${categories.length}');

      // تحميل الإعلانات المخزنة
      advertisements.value = await loadLocalAdvertisements();
      print('📁 عدد الإعلانات المحملة محليًا: ${advertisements.length}');

    } catch (error) {
      print('❌ خطأ في تحميل البيانات المحلية: $error');
    }
  }

  Future<List<AdminCategory>> loadLocalCategories() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final categoriesJson = prefs.getString('categoriesData');

      if (categoriesJson == null || categoriesJson.isEmpty) {
        print('ℹ️ لا توجد بيانات محفوظة للأصناف');
        return [];
      }

      final categories = (json.decode(categoriesJson) as List)
          .map((e) => AdminCategory.fromJson(e))
          .toList();

      final directory = await getApplicationDocumentsDirectory();
      for (var category in categories) {
        category.localImagePath = '${directory.path}/${category.id}_category.png';
        if (!File(category.localImagePath).existsSync()) {
          category.localImagePath = '';
        }
      }

      return categories;
    } catch (error) {
      print('❌ خطأ في تحميل الأصناف المحلية: $error');
      return [];
    }
  }

  Future<List<Advertisement>> loadLocalAdvertisements() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final adsJson = prefs.getString('advertisementsData');

      if (adsJson == null || adsJson.isEmpty) {
        print('ℹ️ لا توجد بيانات محفوظة للإعلانات');
        return [];
      }

      final ads = (json.decode(adsJson) as List)
          .map((e) => Advertisement.fromJson(e))
          .toList();

      if (ads.isEmpty) {
        print('ℹ️ لا توجد إعلانات محفوظة محليًا');
        return [];
      }

      final directory = await getApplicationDocumentsDirectory();
      List<Advertisement> validAds = [];
      final imageExtensions = ['.jpg', '.jpeg', '.png', '.webp'];

      for (var ad in ads) {
        ad.localImagePath = '';

        for (var ext in imageExtensions) {
          final potentialPath = '${directory.path}/${ad.id}_ad$ext';
          if (File(potentialPath).existsSync()) {
            ad.localImagePath = potentialPath;
            validAds.add(ad);
            break;
          }
        }
      }

      if (validAds.isEmpty) {
        print('🗑️ لا توجد إعلانات صالحة محليًا. جاري مسح البيانات القديمة');
        await saveLocalAdvertisements([]);
      }

      return validAds;
    } catch (error) {
      print('❌ خطأ في تحميل الإعلانات المحلية: $error');
      return [];
    }
  }

  Future<void> saveLocalAdminData(AdminModel adminData) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('adminData', json.encode(adminData.toJson()));
      print('✅ تم حفظ بيانات المسؤول محليًا');
    } catch (error) {
      print('❌ خطأ في حفظ بيانات المسؤول: $error');
    }
  }

  Future<void> saveLocalCategories(List<AdminCategory> categories) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        'categoriesData',
        json.encode(categories.map((e) => e.toJson()).toList()),
      );
      print('✅ تم حفظ ${categories.length} أصناف محليًا');
    } catch (error) {
      print('❌ خطأ في حفظ الأصناف محليًا: $error');
    }
  }

  Future<void> saveLocalAdvertisements(List<Advertisement> ads) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        'advertisementsData',
        json.encode(ads.map((e) => e.toJson()).toList()),
      );
      print('✅ تم حفظ ${ads.length} إعلان محليًا');
    } catch (error) {
      print('❌ خطأ في حفظ الإعلانات محليًا: $error');
    }
  }

  Future<String> downloadAndSaveImage(String url, String fileName) async {
    try {
      if (url.isEmpty) {
        print('⚠️ رابط الصورة فارغ');
        return '';
      }

      if (!Uri.parse(url).isAbsolute) {
        print('⚠️ رابط الصورة غير صالح: $url');
        return '';
      }

      final directory = await getApplicationDocumentsDirectory();
      final filePath = '${directory.path}/$fileName';

      if (File(filePath).existsSync()) {
        print('🖼️ الصورة موجودة بالفعل محليًا: $filePath');
        return filePath;
      }

      final httpClient = HttpClient();
      final request = await httpClient.getUrl(Uri.parse(url));
      final response = await request.close();

      if (response.statusCode != 200) {
        print('⚠️ فشل تنزيل الصورة. كود الحالة: ${response.statusCode}');
        return '';
      }

      final file = File(filePath);
      await response.pipe(file.openWrite());
      print('✅ تم حفظ الصورة بنجاح في: $filePath');

      return filePath;
    } catch (error) {
      print('❌ خطأ في تنزيل أو حفظ الصورة: $error');
      return '';
    } finally {
    }
  }

  Future<void> clearCacheAndReload() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('categoriesData');
      await prefs.remove('advertisementsData');
      await clearCachedAdsImages();
      print('✅ تم مسح الذاكرة المؤقتة بنجاح');
      fetchAllData(123);
    } catch (error) {
      print('❌ خطأ في مسح الذاكرة المؤقتة: $error');
    }
  }
}