import 'dart:convert';
import 'dart:io';

import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../Configuration/app_locale.dart';
import '../models/item_model.dart';
import '../services/item_service.dart';
import 'home_controller.dart';

class ItemController extends GetxController {
  ItemController({ItemService? service}) : _service = service ?? ItemService();

  final ItemService _service;

  final isLoading = true.obs;
  final isSearching = false.obs;

  final items = <Item>[].obs;
  final allItems = <Item>[].obs;

  // UI styling (تأتي من arguments)
  final backgroundColor = ''.obs;
  final fontColor = ''.obs;
  final fontName = ''.obs;

  late final int masterId;
  late final int? subCategoryId;

  final HomeController homeController = Get.find<HomeController>();

  static const _kItemsCache = 'items_cache_v1';
  static const _kItemsUpdatedAt = 'items_cache_updatedAt_v1';

  static const _storageBase = 'https://api.menu.sy/storage';

  @override
  void onInit() {
    super.onInit();

    final args = Get.arguments ?? {};
    masterId = (args['masterId'] ?? 0) as int;
    subCategoryId = args['subCategoryId'];

    backgroundColor.value = (args['backgroundColor'] ?? '#FFFFFF').toString();
    fontColor.value = (args['fontColor'] ?? '#000000').toString();
    fontName.value = (args['fontName'] ?? 'Roboto').toString();

    if (masterId <= 0) {
      isLoading.value = false;
      return;
    }

    ever(AppLocale.language, (_) => loadData());
    loadData();
  }

  Future<void> loadData() async {
    isLoading(true);
    try {
      // 1) عرض الكاش أولاً
      await _loadLocal();

      // 2) تحديث من السيرفر إذا في نت
      final isConnected = await homeController.isConnectedToInternet();
      if (isConnected) {
        final ok = await _fetchFromServer();
        if (!ok) {
          // fallback على الكاش
        }
      }
    } finally {
      isLoading(false);
    }
  }

  String _cacheKey() {
    final lang = AppLocale.language.value; // 'en' أو 'ar'
    return 'items_${masterId}_${subCategoryId ?? 'all'}_$lang';
  }

  // =========================================================
  // ✅ Local Cache (Load/Save)
  // =========================================================

  Future<void> _loadLocal() async {
    final prefs = await SharedPreferences.getInstance();
    final rawAll = prefs.getString(_kItemsCache);
    if (rawAll == null || rawAll.isEmpty) return;

    final map = json.decode(rawAll);
    if (map is! Map) return;

    final raw = map[_cacheKey()];
    if (raw is! String || raw.isEmpty) return;

    final list = (json.decode(raw) as List)
        .map((e) => Item.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();

    // ✅ تحقق من وجود ملفات الصور فعلياً
    await _bindLocalImagesIfExist(list);

    allItems.assignAll(list);
    items.assignAll(list);
  }

  Future<void> _saveLocal(List<Item> list) async {
    final prefs = await SharedPreferences.getInstance();

    final Map<String, dynamic> all = {};
    final rawAll = prefs.getString(_kItemsCache);
    if (rawAll != null && rawAll.isNotEmpty) {
      try {
        all.addAll(json.decode(rawAll) as Map<String, dynamic>);
      } catch (_) {}
    }

    all[_cacheKey()] = json.encode(list.map((e) => e.toJson()).toList());
    await prefs.setString(_kItemsCache, json.encode(all));

    final Map<String, dynamic> updated = {};
    final rawUpdated = prefs.getString(_kItemsUpdatedAt);
    if (rawUpdated != null && rawUpdated.isNotEmpty) {
      try {
        updated.addAll(json.decode(rawUpdated) as Map<String, dynamic>);
      } catch (_) {}
    }
    updated[_cacheKey()] = DateTime.now().toIso8601String();
    await prefs.setString(_kItemsUpdatedAt, json.encode(updated));
  }

  // =========================================================
  // ✅ Server Fetch + Download Images
  // =========================================================

  Future<bool> _fetchFromServer() async {
    final list = await _service.fetchItems(
      masterId: masterId,
      subCategoryId: subCategoryId,
    );

    if (list == null) return false;

    // ✅ نزّل الصور وضع localImagePath قبل الحفظ
    await _downloadAndAttachItemImages(list);

    allItems.assignAll(list);
    items.assignAll(list);
    await _saveLocal(list);
    return true;
  }

  // =========================================================
  // ✅ Images: download + offline binding
  // =========================================================

  Future<void> _downloadAndAttachItemImages(List<Item> list) async {
    final dir = await getApplicationDocumentsDirectory();

    for (final item in list) {
      for (final img in item.itemImages) {
        final raw = img.imageUrl.trim();
        if (raw.isEmpty) continue;

        final url = _completeStorageUrl(raw);
        final fileName = _buildStableFileName(item.id, url);
        final filePath = '${dir.path}/$fileName';

        // إذا موجود لا تعيد تحميل
        if (File(filePath).existsSync()) {
          img.localImagePath = filePath;
          continue;
        }

        final saved = await _downloadImage(url, filePath);
        img.localImagePath = saved ?? '';
      }
    }
  }

  Future<void> _bindLocalImagesIfExist(List<Item> list) async {
    final dir = await getApplicationDocumentsDirectory();

    for (final item in list) {
      for (final img in item.itemImages) {
        final raw = img.imageUrl.trim();
        if (raw.isEmpty) {
          img.localImagePath = '';
          continue;
        }

        // لو localImagePath مخزن وجاهز
        if (img.localImagePath.isNotEmpty && File(img.localImagePath).existsSync()) {
          continue;
        }

        // وإلا احسب نفس اسم الملف الثابت
        final url = _completeStorageUrl(raw);
        final fileName = _buildStableFileName(item.id, url);
        final filePath = '${dir.path}/$fileName';

        img.localImagePath = File(filePath).existsSync() ? filePath : '';
      }
    }
  }

  String _completeStorageUrl(String url) {
    if (url.startsWith('http')) return url;

    // لو API يرجع "/storage/...." لا تضيف storage مرة ثانية
    if (url.startsWith('/storage')) {
      return 'https://api.menu.sy$url';
    }

    final clean = url.startsWith('/') ? url : '/$url';
    return '$_storageBase$clean';
  }

  String _buildStableFileName(int itemId, String fullUrl) {
    // اسم ثابت: item_{id}_{آخر جزء من الرابط}
    final uri = Uri.tryParse(fullUrl);
    final last = (uri != null && uri.pathSegments.isNotEmpty) ? uri.pathSegments.last : 'img.jpg';

    final safe = last.replaceAll(RegExp(r'[^\w\.\-]'), '_');
    return 'item_${itemId}_$safe';
  }

  Future<String?> _downloadImage(String url, String filePath) async {
    try {
      final file = File(filePath);

      final httpClient = HttpClient();
      try {
        final request = await httpClient.getUrl(Uri.parse(url));
        final response = await request.close();
        if (response.statusCode != 200) return null;

        await response.pipe(file.openWrite());
        return file.path;
      } finally {
        httpClient.close(force: true);
      }
    } catch (_) {
      return null;
    }
  }

  // =========================================================
  // Search
  // =========================================================

  void toggleSearch() {
    isSearching.value = !isSearching.value;
    if (!isSearching.value) {
      items.assignAll(allItems);
    }
  }

  void searchItems(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) {
      items.assignAll(allItems);
      return;
    }

    final isAr = (Get.locale?.languageCode ?? 'en') == 'ar';

    items.assignAll(
      allItems.where((item) {
        final name = (isAr ? item.nameAr : item.nameEn).toString().toLowerCase();
        return name.contains(q);
      }).toList(),
    );
  }
}
