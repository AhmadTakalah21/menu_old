import 'package:get/get.dart';

import '../screens/home_screen.dart';
import '../screens/admin_categories_screen.dart';
import '../screens/SubCategoryScreen.dart';
import '../screens/item_screen.dart';
import '../controllers/home_controller.dart';
import '../controllers/AdminCategoriesController.dart';
import '../controllers/SubCategoryController.dart';
import '../controllers/ItemController.dart';

class AppPages {
  static const initial = Routes.home;

  static final routes = [
    GetPage(
      name: Routes.home,
      page: () => HomeScreen(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<HomeController>()) {
          Get.put<HomeController>(HomeController(), permanent: true);
        }
      }),
    ),
    GetPage(
      name: Routes.adminCategories,
      page: () => AdminCategoriesScreen(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<HomeController>()) {
          Get.put<HomeController>(HomeController(), permanent: true);
        }

        if (!Get.isRegistered<AdminCategoriesController>()) {
          Get.lazyPut<AdminCategoriesController>(
              () => AdminCategoriesController(),
              fenix: true);
        }
      }),
    ),
    GetPage(
      name: Routes.subCategory,
      page: () => SubCategoryScreen(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<HomeController>()) {
          Get.put<HomeController>(HomeController(), permanent: true);
        }

        final args = Get.arguments ?? {};
        final masterId = args['masterId'] ?? 0;

        final tag = 'sub_$masterId';

        if (!Get.isRegistered<SubCategoryController>(tag: tag)) {
          Get.put<SubCategoryController>(SubCategoryController(), tag: tag);
        }
      }),
    ),
    GetPage(
      name: Routes.items,
      page: () => ItemScreen(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<HomeController>()) {
          Get.put<HomeController>(HomeController(), permanent: true);
        }

        final args = Get.arguments ?? {};
        final masterId = args['masterId'] ?? 0;
        final subId = args['subCategoryId'];

        final tag = 'items_${masterId}_${subId ?? "all"}';

        if (!Get.isRegistered<ItemController>(tag: tag)) {
          Get.put<ItemController>(ItemController(), tag: tag);
        }
      }),
    ),
  ];
}

class Routes {
  static const home = '/';
  static const adminCategories = '/admin-categories';
  static const subCategory = '/sub-category';
  static const items = '/items';
}
