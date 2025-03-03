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

  var logoHomePagePath = ''.obs; // تأكد من أن هذا متغير من نوع Rx<String>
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

        // ✅ تحميل الشعار والغلاف
        // ✅ تحميل الشعار العام
        logoPath.value = adminDataResult.logo.isNotEmpty
            ? await downloadAndSaveImage(completeUrl(adminDataResult.logo), '${directory.path}/logo.png') ?? ''
            : '';


        // ✅ تحميل الشعار للصفحة الرئيسية
        String logoHomePagePath = adminDataResult.logoHomePage.isNotEmpty
            ? await downloadAndSaveImage(completeUrl(adminDataResult.logoHomePage), '${directory.path}/logo_home_page.png') ?? ''
            : '';
        this.logoHomePagePath.value = logoHomePagePath.isNotEmpty ? logoHomePagePath : this.logoHomePagePath.value;


        coverPath.value = adminDataResult.cover.isNotEmpty
            ? await downloadAndSaveImage(completeUrl(adminDataResult.cover), '${directory.path}/cover.png') ?? ''
            : '';

        // ✅ تحميل الخلفيات فقط إذا كانت متاحة
        backgroundPath.value = (adminDataResult.backgroundImageHomePage?.isNotEmpty ?? false)
            ? await _downloadBackgroundImage(adminDataResult.backgroundImageHomePage, 'background_home') ?? ''
            : '';

        backgroundImageCategoryPath.value = (adminDataResult.backgroundImageCategory?.isNotEmpty ?? false)
            ? await _downloadBackgroundImage(adminDataResult.backgroundImageCategory, 'background_category') ?? ''
            : '';

        backgroundImageSubPath.value = (adminDataResult.backgroundImageSub?.isNotEmpty ?? false)
            ? await _downloadBackgroundImage(adminDataResult.backgroundImageSub, 'background_sub') ?? ''
            : '';

        backgroundImageItemPath.value = (adminDataResult.backgroundImageItem?.isNotEmpty ?? false)
            ? await _downloadBackgroundImage(adminDataResult.backgroundImageItem, 'background_item') ?? ''
            : '';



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



  Future<String?> _downloadBackgroundImage(String? url, String fileName) async {
    if (url == null || url.isEmpty) return null;

    final fullUrl = completeUrl(url);
    final extension = _getImageExtension(fullUrl);
    final directory = await getApplicationDocumentsDirectory();
    final filePath = '${directory.path}/$fileName$extension';

    final downloadedPath = await downloadAndSaveImage(fullUrl, filePath);
    return downloadedPath;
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
          await file.delete();
        }
      }

      print("🗑️ جميع البيانات والصور المخزنة مؤقتًا تم حذفها بالكامل.");

      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      // ✅ إعادة تعيين قيم الخلفيات إلى فراغ
      logoPath.value = '';
      logoHomePagePath.value = '';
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
      if (url.isEmpty || url == "https://api.menu.sy/storage") {
        print("🚫 Invalid URL, skipping download.");
        return null; // ✅ إذا كان الرابط فارغًا، لا تحفظ أي شيء
      }

      final file = File(filePath);

      // ✅ حذف الصورة القديمة قبل تحميل الجديدة
      if (file.existsSync()) {
        await file.delete();
        print("🗑️ Deleted old image: $filePath");
      }

      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        await file.writeAsBytes(response.bodyBytes);
        print("✅ Image saved at: $filePath");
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

        // ✅ تحميل الصور أو حذفها إذا لم تكن متاحة
        logoPath.value = File('${directory.path}/logo.png').existsSync() && localData.logo.isNotEmpty
            ? '${directory.path}/logo.png' : '';

        logoHomePagePath.value = File('${directory.path}/logo_home_page.png').existsSync() && localData.logoHomePage.isNotEmpty
            ? '${directory.path}/logo_home_page.png' : '';

        coverPath.value = File('${directory.path}/cover.png').existsSync() && localData.cover.isNotEmpty
            ? '${directory.path}/cover.png' : '';

        backgroundPath.value = File('${directory.path}/background_home.jpg').existsSync() && (localData.backgroundImageHomePage?.isNotEmpty ?? false)
            ? '${directory.path}/background_home.jpg'
            : '';

        backgroundImageCategoryPath.value = File('${directory.path}/background_category.jpg').existsSync() && (localData.backgroundImageCategory?.isNotEmpty ?? false)
            ? '${directory.path}/background_category.jpg'
            : '';

        backgroundImageSubPath.value = File('${directory.path}/background_sub.jpg').existsSync() && (localData.backgroundImageSub?.isNotEmpty ?? false)
            ? '${directory.path}/background_sub.jpg'
            : '';

        backgroundImageItemPath.value = File('${directory.path}/background_item.jpg').existsSync() && (localData.backgroundImageItem?.isNotEmpty ?? false)
            ? '${directory.path}/background_item.jpg'
            : '';


        print("📂 Admin data and backgrounds loaded from local storage.");
      } else {
        print("❗ No admin data found in local storage.");

        // ✅ إذا لم يكن هناك بيانات محلية، تأكد أن الخلفيات فارغة
        await clearCachedData();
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