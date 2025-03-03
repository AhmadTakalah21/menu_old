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
  final currentLanguage = 'ar'.obs; // اللغة الافتراضية
  final selectedLanguage = 'AR'.obs; // اللغة الافتراضية العربية
  final logoPath = ''.obs; // المسار المحلي للوغو
  final coverImagePath = ''.obs; // المسار المحلي للغلاف

  final HomeController homeController = Get.find<HomeController>();

  @override
  void onInit() {
    super.onInit();
    const adminId = 137;
    loadLocalData(); // تحميل البيانات المخزنة محليًا عند بدء التطبيق
    fetchAllData(adminId); // جلب البيانات من السيرفر
  }

  // تحديث اللغة
  void updateLanguage(String language) {
    selectedLanguage.value = language;
    const adminId = 137; // معرف المدير
    fetchAllData(adminId);
  }

  // جلب كل البيانات (المسؤول، الأصناف، الإعلانات)
  void fetchAllData(int adminId) async {
    try {
      isLoading(true);

      bool isConnected = await homeController.isConnectedToInternet();
      if (isConnected) {
        await homeController.fetchAdminData();
        await fetchAdminCategories(adminId);
        await fetchAdvertisements(adminId);
        print("All data fetched successfully.");
      } else {
        print("📴 No internet connection. Loading local data.");
        loadLocalData();

        // ✅ إذا لم يكن هناك إعلانات محلية، احذف الكاش
        if (advertisements.isEmpty) {
          print("🗑️ Clearing old advertisements cache in offline mode.");
          await saveLocalAdvertisements([]);
        }
      }
    } catch (error) {
      print("❌ Error fetching all data: $error");
      loadLocalData();
    } finally {
      isLoading(false);
    }
  }


  // جلب بيانات المسؤول
  // Future<void> fetchAdminData() async {
  //   try {
  //     print("Fetching admin data...");
  //     final adminService = AdminService();
  //     final adminDataResult =
  //     await adminService.fetchAdminData().timeout(Duration(seconds: 20));
  //
  //     if (adminDataResult != null) {
  //       // حفظ البيانات في الذاكرة
  //       adminData.value = adminDataResult;
  //
  //       // حفظ البيانات محليًا
  //       saveLocalAdminData(adminDataResult);
  //
  //       // تنزيل وحفظ شعار الشركة (Logo)
  //       // if (adminDataResult.logo.isNotEmpty) {
  //       //   final localLogoPath =
  //       //   await downloadAndSaveImage(adminDataResult.logo, 'logo.png');
  //       //   if (localLogoPath.isNotEmpty) {
  //       //     logoPath.value = localLogoPath; // حفظ المسار في الذاكرة
  //       //     print("Logo saved locally at: $localLogoPath");
  //       //   } else {
  //       //     print("Failed to save logo locally.");
  //       //   }
  //       // }
  //
  //       // تنزيل وحفظ الغلاف (Cover)
  //       // if (adminDataResult.cover.isNotEmpty) {
  //       //   final localCoverPath =
  //       //   await downloadAndSaveImage(adminDataResult.cover, 'cover.png');
  //       //   if (localCoverPath.isNotEmpty) {
  //       //     coverPath.value = localCoverPath; // حفظ المسار في الذاكرة
  //       //     print("Cover saved locally at: $localCoverPath");
  //       //   } else {
  //       //     print("Failed to save cover locally.");
  //       //   }
  //       // }
  //     }
  //   } catch (e) {
  //     print("Error fetching admin data: $e");
  //   }
  // }

// جلب الأصناف
  Future<void> fetchAdminCategories(int adminId) async {
    try {
      final response = await AdminCategoriesService(currentLanguage.value).fetchAdminCategories(adminId);

      // تحديث المسارات المحلية للصور
      for (var category in response.categories) {
        category.localImagePath = await downloadAndSaveImage(
          completeUrl(category.imageUrl), '${category.id}_category.png',
        );
      }

      categories.value = response.categories;
      saveLocalCategories(response.categories); // حفظ الأصناف محليًا
    } catch (error) {
      print("Error fetching categories: $error");
    }
  }

// جلب الإعلانات
  Future<void> fetchAdvertisements(int adminId) async {
    try {
      final adsList = await AdminCategoriesService(currentLanguage.value).fetchAdvertisements(adminId);

      if (adsList.isEmpty) {
        print("ℹ️ No advertisements available for this admin.");

        advertisements.clear(); // ✅ مسح الإعلانات من القائمة
        update(); // ✅ تحديث GetX لضمان عدم ظهور الإعلانات القديمة

        await clearCachedAdsImages(); // ✅ حذف الصور المخزنة
        await saveLocalAdvertisements([]); // ✅ حفظ قائمة فارغة حتى لا يتم تحميل الإعلانات القديمة
        return;
      }

      // ✅ إذا كان هناك إعلانات جديدة، احذف القديمة أولاً
      await clearCachedAdsImages();

      for (var ad in adsList) {
        final adUrl = completeUrl(ad.imageUrl);
        final extension = getImageExtension(adUrl);
        ad.localImagePath = await downloadAndSaveImage(adUrl, '${ad.id}_ad$extension');
      }

      advertisements.value = adsList;
      await saveLocalAdvertisements(adsList); // ✅ حفظ الإعلانات الجديدة
      update(); // ✅ تحديث GetX لضمان عرض الإعلانات الجديدة فقط
    } catch (error) {
      print("❌ Error fetching advertisements: $error");

      // ✅ إذا حدث خطأ، لا تقم بتحميل الإعلانات القديمة من الذاكرة
      advertisements.clear();
      update();
    }
  }



  String getImageExtension(String url) {
    final uri = Uri.parse(url);
    final segments = uri.pathSegments;
    if (segments.isNotEmpty) {
      final lastSegment = segments.last;
      if (lastSegment.contains('.')) {
        return lastSegment.substring(lastSegment.lastIndexOf('.'));
      }
    }
    return '.jpg'; // ✅ افتراضي JPG إذا لم يتم العثور على امتداد
  }


// ✅ دالة لحذف الصور القديمة
  Future<void> clearCachedAdsImages() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final files = directory.listSync();

      for (var file in files) {
        if (file is File && file.path.contains('_ad')) { // ✅ أي صورة تحتوي على "_ad"
          await file.delete();
          print("🗑️ Deleted ad image: ${file.path}");
        }
      }
      print("✅ All cached ad images deleted.");
    } catch (e) {
      print("❗ Error clearing cached ad images: $e");
    }
  }



// دالة إكمال الرابط
  String completeUrl(String url) {
    if (!url.startsWith('http')) {
      return 'https://api.menu.sy/storage$url'; // أكمل الرابط الناقص
    }
    return url;
  }

  // تحميل البيانات المخزنة محليًا
  // تحميل البيانات المحلية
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
        logoPath.value = '${directory.path}/logo.jbg';
        // final directory = await getApplicationDocumentsDirectory();
        final coverFilePath = '${directory.path}/cover.png'; // ✅ استخدم الامتداد الصحيح

// ✅ التحقق من وجود الصورة قبل تعيين المسار
        if (File(coverFilePath).existsSync()) {
          coverImagePath.value = coverFilePath;
        } else {
          print("🚫 Cover image not found locally. Setting empty path.");
          coverImagePath.value = '';
        }


        // التحقق من وجود الصور محليًا
        if (!File(logoPath.value).existsSync()) {
          logoPath.value = ''; // إعادة التعيين إذا لم توجد الصورة
        }
        // if (!File(coverImagePath.value).existsSync()) {
        //   coverImagePath.value = ''; // إعادة التعيين إذا لم توجد الصورة
        // }
      }

      // تحميل الأصناف المخزنة
      categories.value = await loadLocalCategories();

      // تحميل الإعلانات المخزنة
      advertisements.value = await loadLocalAdvertisements();

      print("Local data loaded successfully.");
    } catch (error) {
      print("Error loading local data: $error");
    }
  }

// تحميل الأصناف المخزنة محليًا
  Future<List<AdminCategory>> loadLocalCategories() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final categoriesJson = prefs.getString('categoriesData');
      if (categoriesJson != null) {
        final categories = (json.decode(categoriesJson) as List)
            .map((e) => AdminCategory.fromJson(e))
            .toList();

        // التحقق من الصور المحلية
        final directory = await getApplicationDocumentsDirectory();
        for (var category in categories) {
          category.localImagePath =
          '${directory.path}/${category.id}_category.png';
          if (!File(category.localImagePath).existsSync()) {
            category.localImagePath = ''; // إعادة التعيين إذا لم توجد الصورة
          }
        }

        return categories;
      }
    } catch (error) {
      print("Error loading local categories: $error");
    }
    return [];
  }

// تحميل الإعلانات المخزنة محليًا
  Future<List<Advertisement>> loadLocalAdvertisements() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final adsJson = prefs.getString('advertisementsData');

      if (adsJson != null) {
        final ads = (json.decode(adsJson) as List)
            .map((e) => Advertisement.fromJson(e))
            .toList();

        if (ads.isEmpty) {
          print("ℹ️ No local advertisements found.");
          return [];
        }

        // ✅ التحقق من الصور المحلية
        final directory = await getApplicationDocumentsDirectory();
        List<Advertisement> validAds = [];

        for (var ad in ads) {
          final imageExtensions = ['.jpg', '.jpeg', '.png', '.webp'];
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

        // ✅ إذا لم يتبق أي إعلان صالح، قم بمسح الكاش
        if (validAds.isEmpty) {
          print("🗑️ No valid ads found locally. Clearing old ads.");
          await saveLocalAdvertisements([]); // مسح الكاش لمنع تحميل الإعلانات القديمة
          return [];
        }

        return validAds;
      }
    } catch (error) {
      print("❌ Error loading local advertisements: $error");
    }
    return [];
  }





// حفظ بيانات المسؤول محليًا
  void saveLocalAdminData(AdminModel adminData) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('adminData', json.encode(adminData.toJson()));
      print("Admin data saved locally.");
    } catch (error) {
      print("Error saving admin data locally: $error");
    }
  }

// حفظ الأصناف محليًا
  void saveLocalCategories(List<AdminCategory> categories) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
          'categoriesData',
          json.encode(categories.map((e) => e.toJson()).toList()));
      print("Categories saved locally.");
    } catch (error) {
      print("Error saving categories locally: $error");
    }
  }

// حفظ الإعلانات محليًا
  Future<void> saveLocalAdvertisements(List<Advertisement> ads) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('advertisementsData', json.encode(ads.map((e) => e.toJson()).toList()));

      if (ads.isEmpty) {
        print("🗑️ No advertisements saved, preventing old ones from displaying.");
      } else {
        print("✅ Advertisements saved locally.");
      }
    } catch (error) {
      print("❌ Error saving advertisements locally: $error");
    }
  }


// تنزيل الصور وحفظها محليًا
  Future<String> downloadAndSaveImage(String url, String fileName) async {
    try {
      if (url.isEmpty || !Uri.parse(url).isAbsolute) {
        throw Exception("Invalid URL: $url");
      }

      final directory = await getApplicationDocumentsDirectory();
      final filePath = '${directory.path}/$fileName';

      if (File(filePath).existsSync()) {
        print("Image already exists locally: $filePath");
        return filePath;
      }

      final response = await HttpClient()
          .getUrl(Uri.parse(Uri.encodeFull(url)))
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



}
