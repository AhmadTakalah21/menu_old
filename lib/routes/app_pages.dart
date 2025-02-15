import 'package:get/get.dart';
import '../screens/SubCategoryScreen.dart';
import '../screens/admin_categories_screen.dart';
import '../screens/home_screen.dart';
import '../screens/item_screen.dart';

class AppPages {
  static const initial = Routes.home;

  static final routes = [
    GetPage(
      name: Routes.home,
      page: () => HomeScreen(),
    ),
    GetPage(
      name: Routes.adminCategories,
      page: () => AdminCategoriesScreen(),
    ),

    GetPage(
      name: Routes.subCategory,
      page: () => SubCategoryScreen(),
      arguments: {'masterId': null}, // إضافة معرّف الفئة الرئيسية للفئات الفرعية
    ),
    GetPage(
      name: Routes.items,
      page: () => ItemScreen(),
        arguments: {'masterId': null}// شاشة العناصر
    ),

  ];
}

class Routes {
  static const home = '/';
  static const adminCategories = '/admin-categories';
  static const subCategory = '/sub-category';
  static const items = '/items';

}
