import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;
import '../models/Admin_model.dart';
import '../models/item_model.dart';
import '../services/item_service.dart';
import 'home_controller.dart';

class ItemController extends GetxController {
  // State variables
  final adminData = Rxn<AdminModel>();
  final isLoading = true.obs;
  final items = <Item>[].obs;
  final allItems = <Item>[].obs;
  final isSearching = false.obs;

  // UI styling
  final backgroundColor = ''.obs;
  final fontColor = ''.obs;
  final fontName = ''.obs;
  final logoPath = ''.obs;

  // Language management
  final currentLanguage = 'EN'.obs;
  final selectedLanguage = 'EN'.obs;

  // Dependencies
  final HomeController homeController = Get.find<HomeController>();
  late final int masterId;
  late final int? subCategoryId;

  // Cache and connectivity
  final _prefs = SharedPreferences.getInstance();
  final _imageCache = <String, String>{};
  static const _baseUrl = 'https://api.menu.sy';
  static const _storagePrefix = '/storage';

  @override
  void onInit() {
    super.onInit();
    _initializeFromArguments();
    _loadInitialData();
  }

  void _initializeFromArguments() {
    final arguments = Get.arguments ?? {};
    masterId = arguments['masterId'] ?? 0;
    subCategoryId = arguments['subCategoryId'];

    backgroundColor.value = arguments['backgroundColor'] ?? '#FFFFFF';
    fontColor.value = arguments['fontColor'] ?? '#000000';
    fontName.value = arguments['fontName'] ?? 'Arial';
    logoPath.value = arguments['logoPath'] ?? '';
  }

  Future<void> _loadInitialData() async {
    if (masterId == 0) {
      print("Error: masterId is missing");
      isLoading.value = false;
      return;
    }

    try {
      isLoading.value = true;
      await _loadLocalItems(); // Load cached data first for quick display
      await _fetchAndLoadItems(); // Then fetch fresh data
    } catch (e) {
      print("Error loading initial data: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _fetchAndLoadItems() async {
    try {
      final isConnected = await homeController.isConnectedToInternet();
      if (!isConnected) return;

      final fetchedItems = await ItemService(currentLanguage.value)
          .fetchItems(masterId, subCategoryId: subCategoryId);

      await _processItemImages(fetchedItems);
      await _saveItemsLocally(fetchedItems);

      allItems.value = fetchedItems;
      items.value = fetchedItems;
    } catch (e) {
      print("Error fetching items: $e");
      rethrow;
    }
  }

  Future<void> _processItemImages(List<Item> items) async {
    final directory = await getApplicationDocumentsDirectory();

    await Future.wait(items.map((item) async {
      await Future.wait(item.itemImages.map((image) async {
        final cacheKey = '${item.id}_${image.imageUrl.hashCode}';

        if (_imageCache.containsKey(cacheKey)) {
          image.localImagePath = _imageCache[cacheKey]!;
          return;
        }

        final extension = _sanitizeExtension(image.imageUrl.split('.').last);
        final filePath = '${directory.path}/$cacheKey.$extension';

        if (File(filePath).existsSync()) {
          _imageCache[cacheKey] = filePath;
          image.localImagePath = filePath;
        } else {
          try {
            final downloadedPath = await _downloadAndSaveImage(
              _completeUrl(image.imageUrl),
              filePath,
            );

            if (downloadedPath.isNotEmpty) {
              _imageCache[cacheKey] = downloadedPath;
              image.localImagePath = downloadedPath;
            } else {
              image.localImagePath = _completeUrl(image.imageUrl);
            }
          } catch (e) {
            print("Error processing image: $e");
            image.localImagePath = _completeUrl(image.imageUrl);
          }
        }
      }));
    }));
  }

  Future<void> _saveItemsLocally(List<Item> items) async {
    try {
      final prefs = await _prefs;
      final key = _generateStorageKey();
      await prefs.setString(
        key,
        json.encode(items.map((e) => e.toJson()).toList()),
      );
      print("Items saved locally with key: $key");
    } catch (e) {
      print("Error saving items locally: $e");
    }
  }

  Future<void> _loadLocalItems() async {
    try {
      final prefs = await _prefs;
      final key = _generateStorageKey();
      final itemsJson = prefs.getString(key);

      if (itemsJson == null) return;

      final decodedItems = (json.decode(itemsJson) as List)
          .map((e) => Item.fromJson(e))
          .toList();

      await _processLocalItemImages(decodedItems);

      allItems.value = decodedItems;
      items.value = decodedItems;
    } catch (e) {
      print("Error loading local items: $e");
    }
  }

  Future<void> _processLocalItemImages(List<Item> items) async {
    final directory = await getApplicationDocumentsDirectory();

    for (var item in items) {
      for (var image in item.itemImages) {
        final cacheKey = '${item.id}_${image.imageUrl.hashCode}';
        final extension = _sanitizeExtension(image.imageUrl.split('.').last);
        final filePath = '${directory.path}/$cacheKey.$extension';

        if (File(filePath).existsSync()) {
          _imageCache[cacheKey] = filePath;
          image.localImagePath = filePath;
        } else {
          image.localImagePath = _completeUrl(image.imageUrl);
        }
      }
    }
  }

  Future<String> _downloadAndSaveImage(String url, String filePath) async {
    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode != 200) {
        print("Failed to download image: ${response.statusCode}");
        return '';
      }

      final file = File(filePath);
      await file.writeAsBytes(response.bodyBytes);
      return filePath;
    } catch (e) {
      print("Error downloading image: $e");
      return '';
    }
  }

  String _completeUrl(String url) {
    if (url.isEmpty) return '';
    if (url.startsWith('http')) return url;

    if (!url.startsWith(_storagePrefix)) {
      url = '$_storagePrefix${url.startsWith('/') ? url : '/$url'}';
    }

    return '$_baseUrl$url';
  }

  String _sanitizeExtension(String extension) {
    return extension.replaceAll(RegExp(r'[^\w]'), '').toLowerCase();
  }

  String _generateStorageKey() {
    return 'itemsData_${masterId}_${subCategoryId ?? 'all'}';
  }

  // Search functionality
  void searchItems(String query) {
    if (query.isEmpty) {
      items.value = allItems;
      return;
    }

    items.value = allItems.where((item) {
      final nameToSearch = currentLanguage.value == 'ar' ? item.nameAr : item.nameEn;
      return nameToSearch.toLowerCase().contains(query.toLowerCase());
    }).toList();
  }

  void resetSearch() {
    items.value = allItems;
    isSearching.value = false;
  }

  void toggleSearch() {
    isSearching.value = !isSearching.value;
    if (!isSearching.value) resetSearch();
  }

  void updateLanguage(String language) {
    if (selectedLanguage.value == language) return;

    selectedLanguage.value = language;
    currentLanguage.value = language;
    _fetchAndLoadItems();
  }
}