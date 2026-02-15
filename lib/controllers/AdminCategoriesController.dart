import 'dart:convert';
import 'dart:io';

import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/AdminCategoriesResponse.dart';
import '../models/admin_model.dart';
import '../models/advertisement_model.dart';
import '../services/admin_categories_service.dart';
import 'home_controller.dart';

class AdminCategoriesController extends GetxController {
  AdminCategoriesController({AdminCategoriesService? service})
      : _service = service ?? AdminCategoriesService();

  final AdminCategoriesService _service;

  final isLoading = true.obs;
  final categories = <AdminCategory>[].obs;
  final advertisements = <Advertisement>[].obs;

  final coverImagePath = ''.obs;
  final logoPath = ''.obs;

  final currentLanguage = 'en'.obs;
  final selectedLanguage = 'en'.obs;

  final RxInt adIndex = 0.obs;

  final HomeController homeController = Get.find<HomeController>();
  int get adminId => homeController.adminData.value?.id ?? 0;

  String _catsKey(int adminId) => 'categoriesData_admin_$adminId';
  String _adsKey(int adminId) => 'advertisementsData_admin_$adminId';

  @override
  void onInit() {
    super.onInit();
    loadLocalData();   // fast
    fetchAllData();    // server
  }

  void updateLanguage(String lang) async {
    selectedLanguage.value = lang;
    currentLanguage.value = lang;
    await fetchAllData();
  }

  Future<void> fetchAllData() async {
    if (adminId == 0) {
      isLoading(false);
      return;
    }

    isLoading(true);
    try {
      final isConnected = await homeController.isConnectedToInternet();

      if (!isConnected) {
        await loadLocalData(); // أوفلاين => استخدم الكاش
        return;
      }

      // ✅ أونلاين => لا تُظهر بيانات كاش قديمة
      advertisements.clear();
      adIndex.value = 0;

      await Future.wait([
        _fetchCategories(adminId),
        _fetchAdvertisements(adminId),
      ]);
    } catch (e) {
      // إذا فشل الجلب أثناء الأونلاين:
      // إمّا تبقى فاضية (أصح لتجنب إعلانات قديمة)
      // أو fallback للكاش فقط إذا بدك:
      // await loadLocalData();
      // ignore: avoid_print
      print('🔴 fetchAllData error: $e');
    } finally {
      isLoading(false);
    }
  }



  // =========================
  // Fetch + Cache
  // =========================

  Future<void> _fetchCategories(int adminId) async {
    final response = await _service.fetchAdminCategories(adminId: adminId);
    if (response == null) return;

    // ✅ إذا السيرفر رجع فاضي (يعني ما في أصناف) امسح محلياً لهذا المطعم
    if (response.categories.isEmpty) {
      categories.clear();
      await _saveLocalCategories(adminId, []);
      return;
    }

    final dir = await getApplicationDocumentsDirectory();

    for (final c in response.categories) {
      final img = c.imageUrl.trim();
      if (img.isEmpty) continue;

      final url = completeUrl(img);
      final ext = _getImageExtension(url);
      final localPath = '${dir.path}/${adminId}_${c.id}_category$ext';

      final downloaded = await _downloadIfMissing(url, localPath);
      c.localImagePath = downloaded.isNotEmpty
          ? downloaded
          : await _findExistingImagePath(dir.path, '${adminId}_${c.id}_category');
    }

    categories.value = response.categories;
    await _saveLocalCategories(adminId, response.categories);
  }

  Future<void> _fetchAdvertisements(int adminId) async {
    final ads = await _service.fetchAdvertisements(adminId: adminId);

    // فشل/استثناء => لا تلمس الموجود (خلي الموجود كما هو)
    if (ads == null) return;

    // ✅ فلترة الإعلانات المنتهية (حسب to_date)
    final now = DateTime.now();
    final filtered = ads.where((ad) {
      final toStr = ad.toDate.trim();
      if (toStr.isEmpty) return true; // لو ما في تاريخ، خلّيه يظهر
      final toDate = DateTime.tryParse(toStr);
      if (toDate == null) return true; // لو صيغة غلط، خلّيه يظهر
      // إذا انتهى قبل اليوم => لا تعرض
      return !toDate.isBefore(DateTime(now.year, now.month, now.day));
    }).toList();

    // ✅ إذا بعد الفلترة صارت فاضية => لازم نمسح
    if (filtered.isEmpty) {
      advertisements.clear();
      adIndex.value = 0;
      await _saveLocalAdvertisements(adminId, []);
      // ignore: avoid_print
      print('🟧 [ADS] server returned EMPTY(after filter) => cleared for admin=$adminId');
      return;
    }

    final dir = await getApplicationDocumentsDirectory();

    for (final ad in filtered) {
      final img = ad.imageUrl.trim();
      if (img.isEmpty) continue;

      final url = completeUrl(img);
      final ext = _getImageExtension(url);
      final localPath = '${dir.path}/${adminId}_${ad.id}_ad$ext';

      final downloaded = await _downloadIfMissing(url, localPath);
      ad.localImagePath = downloaded.isNotEmpty
          ? downloaded
          : await _findExistingImagePath(dir.path, '${adminId}_${ad.id}_ad');

      // ignore: avoid_print
      print('🟦 [ADS CACHE] admin=$adminId id=${ad.id} to=${ad.toDate} local=${ad.localImagePath}');
    }

    advertisements.value = filtered;
    await _saveLocalAdvertisements(adminId, filtered);
  }


  // =========================
  // Local Storage
  // =========================

  Future<void> loadLocalData() async {
    try {
      final id = adminId;
      if (id == 0) return;

      categories.value = await _loadLocalCategories(id);
      advertisements.value = await _loadLocalAdvertisements(id);

      // ✅ إذا الإعلانات فاضية رجّع المؤشر للصفر
      if (advertisements.isEmpty) adIndex.value = 0;
    } catch (_) {}
  }

  Future<List<AdminCategory>> _loadLocalCategories(int adminId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_catsKey(adminId));
      if (raw == null || raw.isEmpty) return [];

      final decoded = json.decode(raw);
      if (decoded is! List) return [];

      final dir = await getApplicationDocumentsDirectory();

      final list = decoded
          .whereType<Map>()
          .map((e) => AdminCategory.fromJson(Map<String, dynamic>.from(e)))
          .toList();

      for (final c in list) {
        final saved = (c.localImagePath ?? '').toString().trim();
        if (saved.isNotEmpty && File(saved).existsSync()) continue;

        c.localImagePath =
        await _findExistingImagePath(dir.path, '${adminId}_${c.id}_category');
      }
      return list;
    } catch (_) {
      return [];
    }
  }

  Future<List<Advertisement>> _loadLocalAdvertisements(int adminId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_adsKey(adminId));
      if (raw == null || raw.isEmpty) return [];

      final decoded = json.decode(raw);
      if (decoded is! List) return [];

      final dir = await getApplicationDocumentsDirectory();

      final list = decoded
          .whereType<Map>()
          .map((e) => Advertisement.fromJson(Map<String, dynamic>.from(e)))
          .toList();

      for (final ad in list) {
        final saved = ad.localImagePath.trim();
        if (saved.isNotEmpty && File(saved).existsSync()) continue;

        ad.localImagePath =
        await _findExistingImagePath(dir.path, '${adminId}_${ad.id}_ad');
      }

      // ignore: avoid_print
      print('🟪 [ADS OFFLINE] admin=$adminId loaded=${list.length}');
      return list;
    } catch (_) {
      return [];
    }
  }

  Future<void> _saveLocalCategories(int adminId, List<AdminCategory> list) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _catsKey(adminId),
      json.encode(list.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> _saveLocalAdvertisements(int adminId, List<Advertisement> list) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _adsKey(adminId),
      json.encode(list.map((e) => e.toJson()).toList()),
    );
  }

  // =========================
  // Utils
  // =========================

  String completeUrl(String url) {
    final u = url.trim();
    if (u.isEmpty) return '';
    if (u.startsWith('http')) return u;
    return 'https://api.menu.sy/storage${u.startsWith('/') ? u : '/$u'}';
  }

  String _getImageExtension(String url) {
    try {
      final uri = Uri.parse(url);
      final last = uri.pathSegments.isNotEmpty ? uri.pathSegments.last : '';
      if (last.contains('.')) return last.substring(last.lastIndexOf('.'));
    } catch (_) {}
    return '.jpg';
  }

  Future<String> _downloadIfMissing(String url, String filePath) async {
    try {
      final file = File(filePath);

      if (file.existsSync() && file.lengthSync() > 0) return filePath;

      final res = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 15));
      if (res.statusCode != 200 || res.bodyBytes.isEmpty) return '';

      await file.writeAsBytes(res.bodyBytes);
      return filePath;
    } catch (_) {
      return '';
    }
  }

  Future<String> _findExistingImagePath(String dirPath, String baseName) async {
    final exts = ['.jpg', '.jpeg', '.png', '.webp'];
    for (final ext in exts) {
      final p = '$dirPath/$baseName$ext';
      if (File(p).existsSync()) return p;
    }
    return '';
  }
}
