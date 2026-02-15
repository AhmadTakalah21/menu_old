import 'package:Menu/widgets/hex_color.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'routes/app_pages.dart';
import 'controllers/home_controller.dart';
import 'Configuration/app_config.dart';
import 'Configuration/app_locale.dart';

const String? kManualRestaurantName = 'Galliard Resto-Lounge';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();

  // ✅ لغة التطبيق
  final savedLanguage = (prefs.getString('language') ?? 'en').trim();
  AppLocale.setLanguage(savedLanguage);

  // ✅ اسم المطعم (من مكان واحد فقط)
  await AppConfig.init(
    manualAdminName: kManualRestaurantName, // ✅ هنا تتحكم يدويًا
    fallback: 'Galliard-Resto-Lounge',                 // ✅ fallback لو ما في أي قيمة
  );

  // ✅ HomeController واحد دائم للتطبيق
  Get.put(HomeController(), permanent: true);

  runApp(MyApp(savedLanguage: savedLanguage));
}

class MyApp extends StatelessWidget {
  final String savedLanguage;
  const MyApp({super.key, required this.savedLanguage});

  @override
  Widget build(BuildContext context) {
    final HomeController homeController = Get.find<HomeController>();

    return Obx(() {
      final admin = homeController.adminData.value;

      final loaderColor = admin?.color != null && admin!.color!.isNotEmpty
          ? HexColor(admin.color!)
          : Colors.white;

      return GetMaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Menu App',

        initialRoute: AppPages.initial,
        getPages: AppPages.routes,

        // ✅ Theme ديناميكي حسب المطعم
        theme: ThemeData(
          primarySwatch: Colors.amber,

          progressIndicatorTheme: ProgressIndicatorThemeData(
            color: loaderColor, // 🔥 لون اللودينغ حسب المطعم
          ),
        ),

        locale: Locale(savedLanguage),
        fallbackLocale: const Locale('en'),
        translations: AppTranslations(),
      );
    });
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
