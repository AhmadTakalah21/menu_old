import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:menu_user7/widgets/SharedPreferences.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'routes/app_pages.dart';
import 'controllers/home_controller.dart';
import 'Configuration/app_config.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LoadingApp()); // عرض شاشة تحميل مبدئية
  // ✅ تحميل اسم المسؤول المحفوظ
  await AppConfig.loadAdminName();

  // ✅ تغيير اسم المسؤول هنا فقط
  await AppConfig.updateAdminName('Galliard Resto-Lounge');

  try {
    final test = TestSharedPreferences();
    await test.saveTestObject(); // حفظ الكائن
    final loadedObject = await test.loadTestObject(); // استرجاع الكائن
    print("Test SharedPreferences Result: $loadedObject");

    final prefs = await SharedPreferences.getInstance();
    final savedLanguage = prefs.getString('language') ?? 'en';
    final savedAdminName = prefs.getString('adminName') ?? 'Sah El Nom';

    // ✅ تحميل اسم المسؤول المحفوظ
    await AppConfig.updateAdminName(savedAdminName);
    print("✅ Admin name loaded: ${AppConfig.adminName.value}");

    Get.updateLocale(Locale(savedLanguage));

    final HomeController homeController = Get.put(HomeController());
    await homeController.loadLocalAdminData();

    bool isConnected = await homeController.isConnectedToInternet();
    print("Internet connection status: $isConnected");

    if (isConnected) {
      try {
        print("Refreshing data from server...");
        await homeController.refreshData();
        print("Data refreshed successfully.");
      } catch (e) {
        print("Error refreshing data: $e");
        print("Using local data.");
      }
    } else {
      print("No internet connection. Using local data.");
    }

    runApp(MyApp(savedLanguage: savedLanguage));
  } catch (e) {
    print("Error during initialization: $e");
    runApp(const MyApp(savedLanguage: 'ar'));
  }
}

class LoadingApp extends StatelessWidget {
  const LoadingApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      ),
    );
  }
}

class MyApp extends StatelessWidget {
  final String savedLanguage;

  const MyApp({Key? key, required this.savedLanguage}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Menu App',
      initialRoute: AppPages.initial,
      getPages: AppPages.routes,
      theme: ThemeData(
        primarySwatch: Colors.amber,
      ),
      locale: Locale(savedLanguage),
      translationsKeys: AppTranslations.translations,
    );
  }
}

class AppTranslations extends Translations {
  static final Map<String, Map<String, String>> translations = {
    'en': {
      'welcome': 'Welcome',
      'no_internet': 'No internet connection.',
      'using_local_data': 'Using local data.',
      'refreshing_data': 'Refreshing data from server...',
      'data_refreshed': 'Data refreshed successfully.',
      'error_refreshing': 'Error refreshing data. Using local data.',
    },
    'ar': {
      'welcome': 'مرحبا',
      'no_internet': 'لا يوجد اتصال بالإنترنت.',
      'using_local_data': 'يتم استخدام البيانات المحلية.',
      'refreshing_data': 'جارٍ تحديث البيانات من الخادم...',
      'data_refreshed': 'تم تحديث البيانات بنجاح.',
      'error_refreshing': 'حدث خطأ أثناء تحديث البيانات. يتم استخدام البيانات المحلية.',
    },
  };

  @override
  Map<String, Map<String, String>> get keys => translations;
}
//import 'dart:convert';
// import 'dart:io';
// import 'package:connectivity_plus/connectivity_plus.dart';
// import 'package:get/get.dart';
// import 'package:logger/logger.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import '../Configuration/app_config.dart';
// import '../models/admin_model.dart';
// import 'package:http/http.dart' as http;
// import '../services/admin_service.dart';
//
// class HomeController extends GetxController {
//   var adminData = Rxn<AdminModel>();
//   var isLoading = true.obs;
//   var isOfflineMode = false.obs;
//
//   var logoPath = ''.obs;
//   var coverPath = ''.obs;
//   var backgroundPath = ''.obs;
//   var backgroundImageCategoryPath = ''.obs;
//   var backgroundImageSubPath = ''.obs;
//   var backgroundImageItemPath = ''.obs;
//
//   var fontName = ''.obs;
//   var fontColor = ''.obs;
//   var backgroundColor = ''.obs;
//
//   final logger = Logger();
//
//   @override
//   Future<void> onInit() async {
//     super.onInit();
//
//     print("🟢 HomeController Initialized");
//
//     ever(AppConfig.adminName, (newName) async {
//       print("🔄 تم تغيير اسم المطعم إلى: $newName");
//
//       final prefs = await SharedPreferences.getInstance();
//       await prefs.remove('adminData');
//       await prefs.setString('adminName', newName.toString());
//
//       // ✅ حذف كل البيانات المؤقتة عند تغيير اسم المطعم
//       await clearCachedData();
//
//       print("💾 تم مسح الكاش بالكامل، الآن سيتم تحميل بيانات المطعم الجديدة: $newName");
//
//       await fetchAdminData();
//       update();
//     });
//
//     checkAndLoadAdminData();
//   }
//
//   Future<void> checkAndLoadAdminData() async {
//     isLoading(true);
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       final savedAdminName = prefs.getString('adminName') ?? '';
//       AppConfig.updateAdminName(savedAdminName);
//
//       bool isConnected = await isConnectedToInternet();
//       if (isConnected) {
//         print("🌐 Connected to the internet. Fetching admin data.");
//         await fetchAdminData();
//         isOfflineMode(false);
//       } else {
//         print("📴 No internet connection. Loading admin data from local storage.");
//         await loadLocalAdminData();
//         isOfflineMode(true);
//       }
//     } catch (e) {
//       print("❗ Error in checkAndLoadAdminData: $e");
//       await loadLocalAdminData();
//       isOfflineMode(true);
//     } finally {
//       isLoading(false);
//     }
//   }
//
//   Future<bool> isConnectedToInternet() async {
//     try {
//       var connectivityResult = await Connectivity().checkConnectivity();
//       if (connectivityResult == ConnectivityResult.none) {
//         return false;
//       }
//       final result = await InternetAddress.lookup('example.com');
//       return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
//     } catch (e) {
//       print("⚠️ Error checking internet connection: $e");
//       return false;
//     }
//   }
//
//   Future<void> fetchAdminData() async {
//     try {
//       final adminService = AdminService(language: 'en');
//       final adminDataResult = await adminService.fetchAdminData();
//
//       if (adminDataResult != null) {
//         adminData.value = adminDataResult;
//
//         // ✅ تحديث مسار الشعار (التحقق من الامتداد)
//         if (adminDataResult.logo.isNotEmpty) {
//           final logoUrl = completeUrl(adminDataResult.logo);
//           final extension = _getImageExtension(logoUrl);
//           logoPath.value = await downloadAndSaveImage(logoUrl, 'logo$extension') ?? '';
//         }
//
//         // ✅ تحديث الخلفيات (مع التأكد من عدم وجود Null)
//         await _downloadBackgroundImage(adminDataResult.backgroundImageHomePage, 'background_home', backgroundPath);
//         await _downloadBackgroundImage(adminDataResult.backgroundImageCategory, 'background_category', backgroundImageCategoryPath);
//         await _downloadBackgroundImage(adminDataResult.backgroundImageSub, 'background_sub', backgroundImageSubPath);
//         await _downloadBackgroundImage(adminDataResult.backgroundImageItem, 'background_item', backgroundImageItemPath);
//
//         // ✅ تحديث مسار الغلاف
//         if (adminDataResult.cover.isNotEmpty) {
//           final coverUrl = completeUrl(adminDataResult.cover);
//           final extension = _getImageExtension(coverUrl);
//           coverPath.value = await downloadAndSaveImage(coverUrl, 'cover$extension') ?? '';
//         }
//
//         // ✅ حفظ البيانات محليًا
//         await saveLocalAdminData(adminDataResult);
//       } else {
//         print("❗ No data received from server. Loading local data.");
//         await loadLocalAdminData();
//       }
//     } catch (e) {
//       print("❗ Error fetching admin data: $e");
//       await loadLocalAdminData();
//     }
//   }
//   String _getImageExtension(String url) {
//     final uri = Uri.parse(url);
//     final segments = uri.pathSegments;
//     if (segments.isNotEmpty) {
//       final lastSegment = segments.last;
//       if (lastSegment.contains('.')) {
//         return lastSegment.substring(lastSegment.lastIndexOf('.'));
//       }
//     }
//     return '.jpg'; // ✅ الافتراضي JPG إذا لم يتم العثور على امتداد
//   }
//
//
//   Future<void> _downloadBackgroundImage(String? url, String fileName, RxString pathVariable) async {
//     if (url != null && url.isNotEmpty) {
//       final fullUrl = completeUrl(url);
//       pathVariable.value = await downloadAndSaveImage(fullUrl, fileName) ?? '';
//     }
//   }
//
//   Future<void> clearCachedData() async {
//     try {
//       final directory = await getApplicationDocumentsDirectory();
//       final files = directory.listSync();
//
//       for (var file in files) {
//         if (file is File) {
//           await file.delete();
//         }
//       }
//
//       print("🗑️ جميع البيانات المخزنة مؤقتًا تم حذفها.");
//
//       logoPath.value = '';
//       coverPath.value = '';
//       backgroundPath.value = '';
//       backgroundImageCategoryPath.value = '';
//       backgroundImageSubPath.value = '';
//       backgroundImageItemPath.value = '';
//
//       final prefs = await SharedPreferences.getInstance();
//       await prefs.clear();
//
//       fontName.value = '';
//       fontColor.value = '';
//       backgroundColor.value = '';
//
//       print("🔄 تمت إعادة ضبط جميع البيانات.");
//     } catch (e) {
//       print("❗ خطأ أثناء مسح بيانات الكاش: $e");
//     }
//   }
//
//   String completeUrl(String url) {
//     return url.startsWith('http') ? url : 'https://api.menu.sy/storage$url';
//   }
//
//   Future<String?> downloadAndSaveImage(String url, String fileName) async {
//     try {
//       final directory = await getApplicationDocumentsDirectory();
//       final filePath = '${directory.path}/$fileName'; // ✅ حفظ بنفس الاسم مع الامتداد الصحيح
//
//       final file = File(filePath);
//       if (file.existsSync()) {
//         print("📦 Image already exists locally: $filePath");
//         return filePath;
//       }
//
//       final response = await http.get(Uri.parse(url));
//       if (response.statusCode == 200) {
//         await file.writeAsBytes(response.bodyBytes);
//         print("✅ Image saved at: $filePath");
//         return filePath;
//       } else {
//         print("❗ Failed to download image: Status Code ${response.statusCode}");
//         return null;
//       }
//     } catch (e) {
//       print("❗ Error downloading or saving image: $e");
//       return null;
//     }
//   }
//
//
//   Future<void> loadLocalAdminData() async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       final adminJson = prefs.getString('adminData');
//
//       if (adminJson != null) {
//         final localData = AdminModel.fromJson(json.decode(adminJson));
//         adminData.value = localData;
//       } else {
//         print("❗ No admin data found in local storage.");
//       }
//     } catch (e) {
//       print("❗ Error loading admin data: $e");
//     }
//   }
//   Future<void> saveLocalAdminData(AdminModel data) async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       await prefs.setString('adminData', json.encode(data.toJson()));
//       print("💾 Admin data saved locally.");
//     } catch (e) {
//       print("❗ Error saving admin data locally: $e");
//     }
//   }
//   Future<void> refreshData() async {
//     try {
//       isLoading(true);
//       if (await isConnectedToInternet()) {
//         await fetchAdminData();
//         isOfflineMode(false);
//       } else {
//         await loadLocalAdminData();
//         isOfflineMode(true);
//       }
//     } catch (e) {
//       print("❗ Error refreshing data: $e");
//       await loadLocalAdminData();
//     } finally {
//       isLoading(false);
//     }
//   }
//
// }

///اhome controller import 'dart:convert';
// import 'dart:io';
// import 'package:connectivity_plus/connectivity_plus.dart';
// import 'package:get/get.dart';
// import 'package:logger/logger.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import '../Configuration/app_config.dart';
// import '../models/admin_model.dart';
// import 'package:http/http.dart' as http;
// import '../services/admin_service.dart';
//
// class HomeController extends GetxController {
//   var adminData = Rxn<AdminModel>();
//   var isLoading = true.obs;
//   var isOfflineMode = false.obs;
//
//   var logoPath = ''.obs;
//   var coverPath = ''.obs;
//   var backgroundPath = ''.obs;
//   var backgroundImageCategoryPath = ''.obs;
//   var backgroundImageSubPath = ''.obs;
//   var backgroundImageItemPath = ''.obs;
//
//   var fontName = ''.obs;
//   var fontColor = ''.obs;
//   var backgroundColor = ''.obs;
//
//   final logger = Logger();
//
//   @override
//   Future<void> onInit() async {
//     super.onInit();
//
//     print("🟢 HomeController Initialized");
//
//     ever(AppConfig.adminName, (newName) async {
//       print("🔄 تم تغيير اسم المطعم إلى: $newName");
//
//       final prefs = await SharedPreferences.getInstance();
//       await prefs.remove('adminData');
//       await prefs.setString('adminName', newName.toString());
//
//       // ✅ حذف كل البيانات المؤقتة عند تغيير اسم المطعم
//       await clearCachedData();
//
//       print("💾 تم مسح الكاش بالكامل، الآن سيتم تحميل بيانات المطعم الجديدة: $newName");
//
//       await fetchAdminData();
//       update();
//     });
//
//     checkAndLoadAdminData();
//   }
//
//   Future<void> checkAndLoadAdminData() async {
//     isLoading(true);
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       final savedAdminName = prefs.getString('adminName') ?? '';
//       AppConfig.updateAdminName(savedAdminName);
//
//       bool isConnected = await isConnectedToInternet();
//       if (isConnected) {
//         print("🌐 Connected to the internet. Fetching admin data.");
//         await fetchAdminData();
//         isOfflineMode(false);
//       } else {
//         print("📴 No internet connection. Loading admin data from local storage.");
//         await loadLocalAdminData();
//         isOfflineMode(true);
//       }
//     } catch (e) {
//       print("❗ Error in checkAndLoadAdminData: $e");
//       await loadLocalAdminData();
//       isOfflineMode(true);
//     } finally {
//       isLoading(false);
//     }
//   }
//
//   Future<bool> isConnectedToInternet() async {
//     try {
//       var connectivityResult = await Connectivity().checkConnectivity();
//       if (connectivityResult == ConnectivityResult.none) {
//         return false;
//       }
//       final result = await InternetAddress.lookup('example.com');
//       return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
//     } catch (e) {
//       print("⚠️ Error checking internet connection: $e");
//       return false;
//     }
//   }
//
//   Future<void> fetchAdminData() async {
//     try {
//       final adminService = AdminService(language: 'en');
//       final adminDataResult = await adminService.fetchAdminData();
//
//       if (adminDataResult != null) {
//         adminData.value = adminDataResult;
//         final directory = await getApplicationDocumentsDirectory();
//
//         // ✅ تحميل الشعار والغلاف إذا كان متاحًا
//         logoPath.value = adminDataResult.logo.isNotEmpty
//             ? await downloadAndSaveImage(completeUrl(adminDataResult.logo), '${directory.path}/logo.png') ?? ''
//             : '';
//
//         coverPath.value = adminDataResult.cover.isNotEmpty
//             ? await downloadAndSaveImage(completeUrl(adminDataResult.cover), '${directory.path}/cover.png') ?? ''
//             : '';
//
//         // ✅ تحميل الخلفيات أو عرض اللون فقط
//         backgroundPath.value = await _handleBackgroundImage(adminDataResult.backgroundImageHomePage, 'background_home');
//         backgroundImageCategoryPath.value = await _handleBackgroundImage(adminDataResult.backgroundImageCategory, 'background_category');
//         backgroundImageSubPath.value = await _handleBackgroundImage(adminDataResult.backgroundImageSub, 'background_sub');
//         backgroundImageItemPath.value = await _handleBackgroundImage(adminDataResult.backgroundImageItem, 'background_item');
//
//         // ✅ حفظ البيانات الجديدة محليًا
//         await saveLocalAdminData(adminDataResult);
//         update();
//       } else {
//         print("❗ No data received from server. Loading local data.");
//         await loadLocalAdminData();
//       }
//     } catch (e) {
//       print("❗ Error fetching admin data: $e");
//       await loadLocalAdminData();
//     }
//   }
//
//
//
//
//
//
//   String _getImageExtension(String url) {
//     final uri = Uri.parse(url);
//     final segments = uri.pathSegments;
//     if (segments.isNotEmpty) {
//       final lastSegment = segments.last;
//       if (lastSegment.contains('.')) {
//         return lastSegment.substring(lastSegment.lastIndexOf('.'));
//       }
//     }
//     return '.jpg'; // ✅ الافتراضي JPG إذا لم يتم العثور على امتداد
//   }
//
//   Future<String> _handleBackgroundImage(String? imageUrl, String fileName) async {
//     if (imageUrl != null && imageUrl.isNotEmpty) {
//       final directory = await getApplicationDocumentsDirectory();
//       final fullUrl = completeUrl(imageUrl);
//       final filePath = '${directory.path}/$fileName.jpg';
//       return await downloadAndSaveImage(fullUrl, filePath) ?? '';
//     }
//     return ''; // ✅ إذا لم تكن هناك صورة، سيتم عرض اللون فقط
//   }
//
//
//   Future<String> _loadLocalBackgroundImage(String filePath) async {
//     final file = File(filePath);
//     return file.existsSync() ? file.path : ''; // ✅ إذا لم توجد صورة، لا تأخذ صورة المطعم السابق
//   }
//
//   Future<void> saveImagePathToCache(String key, String path) async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setString(key, path);
//   }
//
//   Future<String?> getImagePathFromCache(String key) async {
//     final prefs = await SharedPreferences.getInstance();
//     return prefs.getString(key);
//   }
//
//
//   Future<void> clearCachedData() async {
//     try {
//       final directory = await getApplicationDocumentsDirectory();
//       final files = directory.listSync();
//
//       for (var file in files) {
//         if (file is File) {
//           await file.delete();
//         }
//       }
//
//       print("🗑️ جميع البيانات والصور المخزنة مؤقتًا تم حذفها بالكامل.");
//
//       final prefs = await SharedPreferences.getInstance();
//       await prefs.clear();
//
//       // ✅ إعادة تعيين قيم الخلفيات، وعرض اللون فقط إذا لم تكن هناك صور
//       logoPath.value = '';
//       coverPath.value = '';
//       backgroundPath.value = '';
//       backgroundImageCategoryPath.value = '';
//       backgroundImageSubPath.value = '';
//       backgroundImageItemPath.value = '';
//
//       print("🔄 تمت إعادة ضبط جميع البيانات، وسيتم تحميل صور جديدة بعد ذلك.");
//     } catch (e) {
//       print("❗ خطأ أثناء مسح بيانات الكاش: $e");
//     }
//   }
//
//
//
//
//
//
//   String completeUrl(String url) {
//     return url.startsWith('http') ? url : 'https://api.menu.sy/storage$url';
//   }
//
//   Future<String?> downloadAndSaveImage(String url, String filePath) async {
//     try {
//       final file = File(filePath);
//
//       // ✅ حذف الصورة القديمة قبل تحميل الجديدة
//       if (file.existsSync()) {
//         await file.delete(); // 🔥 حذف الصورة القديمة قبل تنزيل الجديدة
//         print("🗑️ Deleted old image: $filePath");
//       }
//
//       final response = await http.get(Uri.parse(url));
//       if (response.statusCode == 200) {
//         await file.writeAsBytes(response.bodyBytes);
//         print("✅ New image saved at: $filePath");
//         return filePath;
//       } else {
//         print("❗ Failed to download image: Status Code ${response.statusCode}");
//         return null;
//       }
//     } catch (e) {
//       print("❗ Error downloading or saving image: $e");
//       return null;
//     }
//   }
//
//
//
//
//
//   Future<void> loadLocalAdminData() async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       final adminJson = prefs.getString('adminData');
//
//       if (adminJson != null) {
//         final localData = AdminModel.fromJson(json.decode(adminJson));
//         adminData.value = localData;
//         final directory = await getApplicationDocumentsDirectory();
//
//         // ✅ تحميل الخلفيات المحلية أو الاحتفاظ بلون الخلفية فقط
//         backgroundPath.value = await _loadLocalBackgroundImage('${directory.path}/background_home.jpg');
//         backgroundImageCategoryPath.value = await _loadLocalBackgroundImage('${directory.path}/background_category.jpg');
//         backgroundImageSubPath.value = await _loadLocalBackgroundImage('${directory.path}/background_sub.jpg');
//         backgroundImageItemPath.value = await _loadLocalBackgroundImage('${directory.path}/background_item.jpg');
//
//         print("📂 Admin data and backgrounds loaded from local storage.");
//       } else {
//         print("❗ No admin data found in local storage.");
//       }
//     } catch (e) {
//       print("❗ Error loading admin data: $e");
//     }
//   }
//
//
//
//
//
//   Future<void> saveLocalAdminData(AdminModel data) async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       await prefs.setString('adminData', json.encode(data.toJson()));
//       print("💾 Admin data saved locally.");
//     } catch (e) {
//       print("❗ Error saving admin data locally: $e");
//     }
//   }
//   Future<void> refreshData() async {
//     try {
//       isLoading(true);
//       if (await isConnectedToInternet()) {
//         await fetchAdminData();
//         isOfflineMode(false);
//       } else {
//         await loadLocalAdminData();
//         isOfflineMode(true);
//       }
//     } catch (e) {
//       print("❗ Error refreshing data: $e");
//       await loadLocalAdminData();
//     } finally {
//       isLoading(false);
//     }
//   }
//
// }