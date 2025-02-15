import 'dart:convert';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../Configuration/app_config.dart';
import '../models/admin_model.dart';
import 'package:http/http.dart' as http;
import '../services/admin_service.dart';

class HomeController extends GetxController {
  var adminData = Rxn<AdminModel>();
  var isLoading = true.obs;
  var isOfflineMode = false.obs;

  var logoPath = ''.obs;
  var coverPath = ''.obs;
  var backgroundPath = ''.obs;
  var backgroundImageCategoryPath = ''.obs;
  var backgroundImageSubPath = ''.obs;
  var backgroundImageItemPath = ''.obs;

  var fontName = ''.obs;
  var fontColor = ''.obs;
  var backgroundColor = ''.obs;

  final logger = Logger();

  @override
  Future<void> onInit() async {
    super.onInit();

    print("🟢 HomeController Initialized");

    ever(AppConfig.adminName, (newName) async {
      print("🔄 تم تغيير اسم المطعم إلى: $newName");

      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('adminData');
      await prefs.setString('adminName', newName.toString());

      // ✅ حذف كل البيانات المؤقتة عند تغيير اسم المطعم
      await clearCachedData();

      print("💾 تم مسح الكاش بالكامل، الآن سيتم تحميل بيانات المطعم الجديدة: $newName");

      await fetchAdminData();
      update();
    });

    checkAndLoadAdminData();
  }

  Future<void> checkAndLoadAdminData() async {
    isLoading(true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedAdminName = prefs.getString('adminName') ?? '';
      AppConfig.updateAdminName(savedAdminName);

      bool isConnected = await isConnectedToInternet();
      if (isConnected) {
        print("🌐 Connected to the internet. Fetching admin data.");
        await fetchAdminData();
        isOfflineMode(false);
      } else {
        print("📴 No internet connection. Loading admin data from local storage.");
        await loadLocalAdminData();
        isOfflineMode(true);
      }
    } catch (e) {
      print("❗ Error in checkAndLoadAdminData: $e");
      await loadLocalAdminData();
      isOfflineMode(true);
    } finally {
      isLoading(false);
    }
  }

  Future<bool> isConnectedToInternet() async {
    try {
      var connectivityResult = await Connectivity().checkConnectivity();
      if (connectivityResult == ConnectivityResult.none) {
        return false;
      }
      final result = await InternetAddress.lookup('example.com');
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (e) {
      print("⚠️ Error checking internet connection: $e");
      return false;
    }
  }

  Future<void> fetchAdminData() async {
    try {
      final adminService = AdminService(language: 'en');
      final adminDataResult = await adminService.fetchAdminData();

      if (adminDataResult != null) {
        adminData.value = adminDataResult;
        final directory = await getApplicationDocumentsDirectory();

        // ✅ تحميل الشعار والغلاف من جديد
        if (adminDataResult.logo.isNotEmpty) {
          final logoUrl = completeUrl(adminDataResult.logo);
          logoPath.value = await downloadAndSaveImage(logoUrl, '${directory.path}/logo.png') ?? '';
        }

        if (adminDataResult.cover.isNotEmpty) {
          final coverUrl = completeUrl(adminDataResult.cover);
          coverPath.value = await downloadAndSaveImage(coverUrl, '${directory.path}/cover.png') ?? '';
        }

        // ✅ تحميل الخلفيات وإجبار تحديثها
        await _downloadBackgroundImage(adminDataResult.backgroundImageHomePage, 'background_home', backgroundPath);
        await _downloadBackgroundImage(adminDataResult.backgroundImageCategory, 'background_category', backgroundImageCategoryPath);
        await _downloadBackgroundImage(adminDataResult.backgroundImageSub, 'background_sub', backgroundImageSubPath);
        await _downloadBackgroundImage(adminDataResult.backgroundImageItem, 'background_item', backgroundImageItemPath);

        // ✅ حفظ البيانات الجديدة محليًا
        await saveLocalAdminData(adminDataResult);

        update();
      } else {
        print("❗ No data received from server. Loading local data.");
        await loadLocalAdminData();
      }
    } catch (e) {
      print("❗ Error fetching admin data: $e");
      await loadLocalAdminData();
    }
  }





  String _getImageExtension(String url) {
    final uri = Uri.parse(url);
    final segments = uri.pathSegments;
    if (segments.isNotEmpty) {
      final lastSegment = segments.last;
      if (lastSegment.contains('.')) {
        return lastSegment.substring(lastSegment.lastIndexOf('.'));
      }
    }
    return '.jpg'; // ✅ الافتراضي JPG إذا لم يتم العثور على امتداد
  }



  Future<void> _downloadBackgroundImage(String? url, String fileName, RxString pathVariable) async {
    if (url != null && url.isNotEmpty) {
      final fullUrl = completeUrl(url);
      final extension = _getImageExtension(fullUrl);
      final directory = await getApplicationDocumentsDirectory();
      final filePath = '${directory.path}/$fileName$extension';
      pathVariable.value = await downloadAndSaveImage(fullUrl, filePath) ?? '';
    }
  }
  Future<void> saveImagePathToCache(String key, String path) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, path);
  }

  Future<String?> getImagePathFromCache(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(key);
  }


  Future<void> clearCachedData() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final files = directory.listSync();

      for (var file in files) {
        if (file is File) {
          await file.delete(); // 🔥 حذف جميع الصور
        }
      }

      print("🗑️ جميع البيانات والصور المخزنة مؤقتًا تم حذفها بالكامل.");

      final prefs = await SharedPreferences.getInstance();
      await prefs.clear(); // 🔥 حذف جميع البيانات المؤقتة من SharedPreferences

      // ✅ إعادة تعيين قيم الصور إلى فراغ
      logoPath.value = '';
      coverPath.value = '';
      backgroundPath.value = '';
      backgroundImageCategoryPath.value = '';
      backgroundImageSubPath.value = '';
      backgroundImageItemPath.value = '';

      print("🔄 تمت إعادة ضبط جميع البيانات، وسيتم تحميل صور جديدة بعد ذلك.");
    } catch (e) {
      print("❗ خطأ أثناء مسح بيانات الكاش: $e");
    }
  }





  String completeUrl(String url) {
    return url.startsWith('http') ? url : 'https://api.menu.sy/storage$url';
  }

  Future<String?> downloadAndSaveImage(String url, String filePath) async {
    try {
      final file = File(filePath);

      // ✅ حذف الصورة القديمة قبل تحميل الجديدة
      if (file.existsSync()) {
        await file.delete(); // 🔥 حذف الصورة القديمة قبل تنزيل الجديدة
        print("🗑️ Deleted old image: $filePath");
      }

      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        await file.writeAsBytes(response.bodyBytes);
        print("✅ New image saved at: $filePath");
        return filePath;
      } else {
        print("❗ Failed to download image: Status Code ${response.statusCode}");
        return null;
      }
    } catch (e) {
      print("❗ Error downloading or saving image: $e");
      return null;
    }
  }





  Future<void> loadLocalAdminData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final adminJson = prefs.getString('adminData');

      if (adminJson != null) {
        final localData = AdminModel.fromJson(json.decode(adminJson));
        adminData.value = localData;
        final directory = await getApplicationDocumentsDirectory();

        // ✅ تحميل الصور المحلية للخلفيات إذا كانت متوفرة
        final logoFile = File('${directory.path}/logo.png');
        final coverFile = File('${directory.path}/cover.png');
        final backgroundFile = File('${directory.path}/background_home.jpg');
        final backgroundCategoryFile = File('${directory.path}/background_category.jpg');
        final backgroundSubFile = File('${directory.path}/background_sub.jpg');
        final backgroundItemFile = File('${directory.path}/background_item.jpg');

        logoPath.value = logoFile.existsSync() ? logoFile.path : '';
        coverPath.value = coverFile.existsSync() ? coverFile.path : '';
        backgroundPath.value = backgroundFile.existsSync() ? backgroundFile.path : '';
        backgroundImageCategoryPath.value = backgroundCategoryFile.existsSync() ? backgroundCategoryFile.path : '';
        backgroundImageSubPath.value = backgroundSubFile.existsSync() ? backgroundSubFile.path : '';
        backgroundImageItemPath.value = backgroundItemFile.existsSync() ? backgroundItemFile.path : '';

        print("📂 Admin data and backgrounds loaded from local storage.");
      } else {
        print("❗ No admin data found in local storage.");
      }
    } catch (e) {
      print("❗ Error loading admin data: $e");
    }
  }




  Future<void> saveLocalAdminData(AdminModel data) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('adminData', json.encode(data.toJson()));
      print("💾 Admin data saved locally.");
    } catch (e) {
      print("❗ Error saving admin data locally: $e");
    }
  }
  Future<void> refreshData() async {
    try {
      isLoading(true);
      if (await isConnectedToInternet()) {
        await fetchAdminData();
        isOfflineMode(false);
      } else {
        await loadLocalAdminData();
        isOfflineMode(true);
      }
    } catch (e) {
      print("❗ Error refreshing data: $e");
      await loadLocalAdminData();
    } finally {
      isLoading(false);
    }
  }

}