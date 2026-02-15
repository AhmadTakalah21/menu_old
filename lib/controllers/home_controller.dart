import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../Configuration/app_config.dart';
import '../models/admin_model.dart';
import '../services/admin_service.dart';

class HomeController extends GetxController {
  final logger = Logger();
  final _service = AdminService();

  final adminData = Rxn<AdminModel>();
  final isLoading = true.obs;
  final isOfflineMode = false.obs;

  /// ✅ paths (من CacheManager)
  final logoHomePagePath = ''.obs;
  final logoPath = ''.obs;
  final coverPath = ''.obs;

  final backgroundPath = ''.obs;
  final backgroundImageCategoryPath = ''.obs;
  final backgroundImageSubPath = ''.obs;
  final backgroundImageItemPath = ''.obs;

  /// مدة صلاحية الكاش (مثلاً 6 ساعات)
  final Duration cacheTtl = const Duration(hours: 6);

  Worker? _adminNameWorker;

  // ✅ مفاتيح حسب اسم المطعم (حتى لا تختلط بيانات مطعم مع آخر)
  String _keyAdminJson(String admin) => 'adminData_$admin';
  String _keyAdminCacheTime(String admin) => 'adminData_cached_at_$admin';

  @override
  void onInit() {
    super.onInit();

    // راقب تغيير adminName (لو تغيّر بأي مكان)
    _adminNameWorker = ever<String>(AppConfig.adminName, (newName) async {
      await _onAdminNameChanged(newName);
    });

    _bootstrap();
  }

  @override
  void onClose() {
    _adminNameWorker?.dispose();
    super.onClose();
  }

  Future<void> _bootstrap() async {
    // ✅ لا تقرأ adminName هنا إذا أنت تتحكم به من main يدوياً
    // فقط اعرض الكاش بسرعة ثم حدث
    await _loadLocalAdminData();
    await refreshData();
  }

  // =========================================================
  // ✅ تغيير المطعم وإعادة التحميل فوراً (استدعها إذا عندك شاشة تغيير مطعم)
  // =========================================================
  Future<void> changeAdminAndReload(String newAdminName) async {
    final name = newAdminName.trim();
    if (name.isEmpty) return;

    // أوقف Worker مؤقتاً حتى لا يصير double refresh
    _adminNameWorker?.dispose();
    _adminNameWorker = null;

    try {
      await AppConfig.updateAdminName(name);

      // صفّر الواجهة
      adminData.value = null;
      _resetImagePaths();

      // اجلب بيانات جديدة فوراً
      await refreshData(force: true);
    } finally {
      _adminNameWorker = ever<String>(AppConfig.adminName, (newName) async {
        await _onAdminNameChanged(newName);
      });
    }
  }

  Future<void> _onAdminNameChanged(String newName) async {
    final name = newName.trim();
    if (name.isEmpty) return;

    // ✅ لا تمسح كاش كل التطبيق (حتى لا تقتل offline)
    adminData.value = null;
    _resetImagePaths();

    await refreshData(force: true);
  }

  void _resetImagePaths() {
    logoPath.value = '';
    logoHomePagePath.value = '';
    coverPath.value = '';
    backgroundPath.value = '';
    backgroundImageCategoryPath.value = '';
    backgroundImageSubPath.value = '';
    backgroundImageItemPath.value = '';
  }

  Future<bool> isConnectedToInternet() async {
    try {
      final r = await Connectivity().checkConnectivity();
      return r != ConnectivityResult.none;
    } catch (_) {
      return false;
    }
  }

  String completeUrl(String url) {
    final u = url.trim();
    if (u.isEmpty) return '';
    if (u.startsWith('http')) return u;
    final fixed = u.startsWith('/') ? u : '/$u';
    return 'https://api.menu.sy/storage$fixed';
  }

  Future<String> _cacheImageAndGetPath(String rawUrl) async {
    final url = completeUrl(rawUrl);
    if (url.isEmpty) return '';
    try {
      final file = await DefaultCacheManager().getSingleFile(url);
      return file.path;
    } catch (_) {
      return '';
    }
  }

  bool _isCacheFresh(DateTime? cachedAt) {
    if (cachedAt == null) return false;
    return DateTime.now().difference(cachedAt) < cacheTtl;
  }

  Future<DateTime?> _getCachedAt(String adminName) async {
    final prefs = await SharedPreferences.getInstance();
    final ms = prefs.getInt(_keyAdminCacheTime(adminName));
    if (ms == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(ms);
  }

  Future<void> _setCachedAtNow(String adminName) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyAdminCacheTime(adminName), DateTime.now().millisecondsSinceEpoch);
  }

  // =========================================================
  // ✅ refreshData
  // =========================================================
  Future<void> refreshData({bool force = false}) async {
    isLoading(true);
    try {
      final adminName = AppConfig.adminName.value.trim();
      if (adminName.isEmpty) return;

      final hasInternet = await isConnectedToInternet();

      if (!hasInternet) {
        isOfflineMode(true);
        await _loadLocalAdminData(); // من نفس المطعم
        return;
      }

      isOfflineMode(false);

      if (!force) {
        final cachedAt = await _getCachedAt(adminName);
        if (_isCacheFresh(cachedAt)) {
          await _loadLocalAdminData();
          await _fetchAdminDataFromServerAndCache();
          return;
        }
      }

      await _fetchAdminDataFromServerAndCache();
    } catch (e) {
      isOfflineMode(true);
      await _loadLocalAdminData();
      logger.w("refreshData error: $e");
    } finally {
      isLoading(false);
    }
  }

  Future<void> _fetchAdminDataFromServerAndCache() async {
    final name = AppConfig.adminName.value.trim();
    if (name.isEmpty) return;

    final result = await _service.fetchAdminData(adminName: name);
    if (result == null) {
      await _loadLocalAdminData();
      return;
    }

    adminData.value = result;

    // صور الأدمن
    logoPath.value = await _cacheImageAndGetPath(result.logo);
    logoHomePagePath.value = await _cacheImageAndGetPath(result.logoHomePage);
    coverPath.value = await _cacheImageAndGetPath(result.cover);

    backgroundPath.value = await _cacheImageAndGetPath(result.backgroundImageHomePage ?? '');
    backgroundImageCategoryPath.value = await _cacheImageAndGetPath(result.backgroundImageCategory ?? '');
    backgroundImageSubPath.value = await _cacheImageAndGetPath(result.backgroundImageSub ?? '');
    backgroundImageItemPath.value = await _cacheImageAndGetPath(result.backgroundImageItem ?? '');

    await _saveLocalAdminData(result);
    await _setCachedAtNow(name);
  }

  Future<void> _saveLocalAdminData(AdminModel data) async {
    final prefs = await SharedPreferences.getInstance();
    final adminName = AppConfig.adminName.value.trim();
    if (adminName.isEmpty) return;

    await prefs.setString(_keyAdminJson(adminName), json.encode(data.toJson()));
  }

  Future<void> _loadLocalAdminData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final adminName = AppConfig.adminName.value.trim();
      if (adminName.isEmpty) return;

      final adminJson = prefs.getString(_keyAdminJson(adminName));
      if (adminJson == null || adminJson.trim().isEmpty) return;

      final local = AdminModel.fromJson(json.decode(adminJson));
      adminData.value = local;

      // رجّع paths من كاش الصور
      logoPath.value = await _cacheImageAndGetPath(local.logo);
      logoHomePagePath.value = await _cacheImageAndGetPath(local.logoHomePage);
      coverPath.value = await _cacheImageAndGetPath(local.cover);

      backgroundPath.value = await _cacheImageAndGetPath(local.backgroundImageHomePage ?? '');
      backgroundImageCategoryPath.value = await _cacheImageAndGetPath(local.backgroundImageCategory ?? '');
      backgroundImageSubPath.value = await _cacheImageAndGetPath(local.backgroundImageSub ?? '');
      backgroundImageItemPath.value = await _cacheImageAndGetPath(local.backgroundImageItem ?? '');
    } catch (e) {
      logger.w("loadLocalAdminData error: $e");
    }
  }
}
