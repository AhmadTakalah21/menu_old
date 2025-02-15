import 'dart:convert';
import 'dart:io';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';
import '../models/Admin_model.dart';
import '../models/item_model.dart';
import '../services/item_service.dart';
import 'home_controller.dart';
import 'package:http/http.dart' as http;

class ItemController extends GetxController {
  var adminData = Rxn<AdminModel>();
  final isLoading = true.obs;
  final items = <Item>[].obs;
  final allItems = <Item>[].obs;
  final isSearching = false.obs;

  final backgroundColor = ''.obs;
  final fontColor = ''.obs;
  final fontName = ''.obs;
  final logoPath = ''.obs;

  final currentLanguage = 'ar'.obs;
  final selectedLanguage = 'AR'.obs;

  final HomeController homeController = Get.find<HomeController>();

  @override
  void onInit() {
    super.onInit();

    final arguments = Get.arguments ?? {};
    final masterId = arguments['masterId'] ?? 0;
    final subCategoryId = arguments['subCategoryId'];

    backgroundColor.value = arguments['backgroundColor'] ?? '#FFFFFF';
    fontColor.value = arguments['fontColor'] ?? '#000000';
    fontName.value = arguments['fontName'] ?? 'Arial';
    logoPath.value = arguments['logoPath'] ?? '';

    if (masterId == 0) {
      print("Error: masterId is missing");
    } else {
      loadLocalItems(masterId, subCategoryId); // تحميل البيانات المحلية
      fetchAndLoadItems(masterId, subCategoryId: subCategoryId); // جلب البيانات من السيرفر
    }
  }

  // جلب العناصر من السيرفر
  void fetchAndLoadItems(int masterId, {int? subCategoryId}) async {
    try {
      isLoading.value = true;

      final prefs = await SharedPreferences.getInstance();
      final key = generateStorageKey(masterId, subCategoryId);
      final directory = await getApplicationDocumentsDirectory();
      final directoryPath = directory.path;

      bool isConnected = await homeController.isConnectedToInternet();

      if (isConnected) {
        // جلب البيانات من الإنترنت
        final fetchedItems = await ItemService(currentLanguage.value)
            .fetchItems(masterId, subCategoryId: subCategoryId);

        for (var item in fetchedItems) {
          for (var image in item.itemImages) {
            final extension = _sanitizeExtension(image.imageUrl.split('.').last);
            final filePath = '$directoryPath/${item.id}_${image.imageUrl.hashCode}.$extension';

            // إذا كانت الصورة موجودة محليًا، استخدمها
            if (File(filePath).existsSync()) {
              image.localImagePath = filePath;
            } else {
              // تنزيل الصورة إذا لم تكن موجودة
              try {
                final downloadedPath = await downloadAndSaveImage(
                  completeUrl(image.imageUrl),
                  filePath,
                );
                image.localImagePath = downloadedPath.isNotEmpty
                    ? downloadedPath
                    : completeUrl(image.imageUrl); // إذا فشل التنزيل، استخدم رابط الإنترنت
              } catch (e) {
                print("Error downloading image: $e");
                image.localImagePath = completeUrl(image.imageUrl); // إذا حدث خطأ، استخدم الإنترنت
              }
            }
          }
        }

        // حفظ البيانات محليًا
        await prefs.setString(
          key,
          json.encode(fetchedItems.map((e) => e.toJson()).toList()),
        );
        print("Items saved locally with key: $key");

        allItems.value = fetchedItems;
        items.value = fetchedItems;
      } else {
        // تحميل البيانات من التخزين المحلي
        print("No internet connection. Loading items from local storage.");
        final itemsJson = prefs.getString(key);

        if (itemsJson != null) {
          final decodedItems = (json.decode(itemsJson) as List)
              .map((e) => Item.fromJson(e))
              .toList();

          for (var item in decodedItems) {
            for (var image in item.itemImages) {
              final extension = _sanitizeExtension(image.imageUrl.split('.').last);
              final filePath = '$directoryPath/${item.id}_${image.imageUrl.hashCode}.$extension';

              // تحقق من وجود الصورة محليًا
              if (File(filePath).existsSync()) {
                image.localImagePath = filePath;
              } else {
                image.localImagePath = completeUrl(image.imageUrl); // الصورة من الإنترنت
              }
            }
          }

          allItems.value = decodedItems;
          items.value = decodedItems;
          print("Loaded items from local storage with key: $key");
        } else {
          print("No local items found for key: $key");
        }
      }
    } catch (e) {
      print("Error fetching or loading items: $e");
    } finally {
      isLoading.value = false;
    }
  }



  // حفظ العناصر محليًا
  Future<void> saveLocalItems(
      int masterId, int? subCategoryId, List<Item> items) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = generateStorageKey(masterId, subCategoryId);
      await prefs.setString(
        key,
        json.encode(items.map((e) => e.toJson()).toList()),
      );
      print("Items saved locally with key: $key");
    } catch (e) {
      print("Error saving items locally: $e");
    }
  }

  // تحميل العناصر من التخزين المحلي
  void loadLocalItems(int masterId, int? subCategoryId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = generateStorageKey(masterId, subCategoryId);
      final itemsJson = prefs.getString(key);

      if (itemsJson != null) {
        final decodedItems = (json.decode(itemsJson) as List)
            .map((e) => Item.fromJson(e))
            .toList();

        final directory = await getApplicationDocumentsDirectory();
        final directoryPath = directory.path;

        for (var item in decodedItems) {
          for (var image in item.itemImages) {
            final extension = _sanitizeExtension(image.imageUrl.split('.').last);
            final filePath = '$directoryPath/${item.id}_${image.imageUrl.hashCode}.$extension';

            if (File(filePath).existsSync()) {
              image.localImagePath = filePath;
            } else {
              image.localImagePath = completeUrl(image.imageUrl); // صورة الإنترنت
            }
          }
        }

        allItems.value = decodedItems;
        items.value = decodedItems;
        print("Loaded items from local storage with key: $key");
      } else {
        print("No local items found for key: $key");
      }
    } catch (e) {
      print("Error loading local items: $e");
    }
  }

  // تحميل الصور وحفظها
  Future<String> downloadAndSaveImage(String url, String filePath) async {
    try {
      final response = await http.get(Uri.parse(completeUrl(url)));
      if (response.statusCode == 200) {
        final file = File(filePath);
        await file.writeAsBytes(response.bodyBytes);
        print("Image saved at: $filePath");
        return filePath;
      } else {
        print("Failed to download image: ${response.statusCode}");
        return '';
      }
    } catch (e) {
      print("Error downloading image: $e");
      return '';
    }
  }

  // دالة لإكمال الرابط
  String completeUrl(String url) {
    if (!url.startsWith('http')) {
      if (!url.contains('/storage')) {
        url = '/storage$url';
      }
      return 'https://api.menu.sy$url';
    }
    return url;
  }

  String _sanitizeExtension(String extension) {
    return extension.replaceAll(RegExp(r'[^\w]'), '');
  }

  // البحث عن العناصر
  void searchItems(String query) {
    if (query.isEmpty) {
      items.value = allItems;
    } else {
      final filteredItems = allItems.where((item) {
        final nameToSearch =
        currentLanguage.value == 'ar' ? item.nameAr : item.nameEn;
        return nameToSearch.toLowerCase().contains(query.toLowerCase());
      }).toList();
      items.value = filteredItems;
    }
  }

  void resetSearch() {
    items.value = allItems;
  }

  String generateStorageKey(int masterId, int? subCategoryId) {
    return 'itemsData_${masterId}_${subCategoryId ?? 'all'}';
  }

  void toggleSearch() {
    isSearching.value = !isSearching.value;
    if (!isSearching.value) resetSearch();
  }

  void updateLanguage(String language) {
    selectedLanguage.value = language;
    final masterId = Get.arguments['masterId'] ?? 0;
    final subCategoryId = Get.arguments['subCategoryId'];
    fetchAndLoadItems(masterId, subCategoryId: subCategoryId);
  }
}


// void fetchItems(int masterId, {int? subCategoryId}) async {
//   try {
//     isLoading.value = true;
//
//     bool isConnected = await homeController.isConnectedToInternet();
//     if (isConnected) {
//       final fetchedItems = await ItemService(currentLanguage.value)
//           .fetchItems(masterId, subCategoryId: subCategoryId);
//
//       for (var item in fetchedItems) {
//         for (var image in item.itemImages) {
//           final extension = image.imageUrl.split('.').last;
//           final fileName = '${item.id}_${image.imageUrl.hashCode}.$extension';
//
//           final localPath = await downloadAndSaveImage(
//             completeUrl(image.imageUrl), fileName,
//           );
//           image.localImagePath = localPath;
//         }
//       }
//
//       allItems.value = fetchedItems;
//       items.value = fetchedItems;
//
//       saveLocalItems(masterId, subCategoryId, fetchedItems); // حفظ البيانات محليًا
//     } else {
//       print("No internet connection. Loading items from local storage.");
//       loadLocalItems(masterId, subCategoryId); // تحميل البيانات المحلية
//     }
//   } catch (e) {
//     print("Error fetching items: $e");
//     loadLocalItems(masterId, subCategoryId); // تحميل البيانات المحلية في حالة الفشل
//   } finally {
//     isLoading.value = false;
