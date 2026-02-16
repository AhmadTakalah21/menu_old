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

  final logoHomePagePath = ''.obs;
  final logoPath = ''.obs;
  final coverPath = ''.obs;

  final backgroundPath = ''.obs;
  final backgroundImageCategoryPath = ''.obs;
  final backgroundImageSubPath = ''.obs;
  final backgroundImageItemPath = ''.obs;

  final Duration cacheTtl = const Duration(hours: 6);

  Worker? _adminNameWorker;

  String _keyAdminJson(String admin) => 'adminData_$admin';
  String _keyAdminCacheTime(String admin) => 'adminData_cached_at_$admin';

  @override
  void onInit() {
    super.onInit();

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
    await _loadLocalAdminData();
    await refreshData();
  }

  Future<void> changeAdminAndReload(String newAdminName) async {
    final name = newAdminName.trim();
    if (name.isEmpty) return;

    _adminNameWorker?.dispose();
    _adminNameWorker = null;

    try {
      await AppConfig.updateAdminName(name);

      adminData.value = null;
      _resetImagePaths();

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
    await prefs.setInt(
        _keyAdminCacheTime(adminName), DateTime.now().millisecondsSinceEpoch);
  }

  Future<void> refreshData({bool force = false}) async {
    isLoading(true);
    try {
      final adminName = AppConfig.adminName.value.trim();
      if (adminName.isEmpty) return;

      final hasInternet = await isConnectedToInternet();

      if (!hasInternet) {
        isOfflineMode(true);
        await _loadLocalAdminData();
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

    logoPath.value = await _cacheImageAndGetPath(result.logo);
    logoHomePagePath.value = await _cacheImageAndGetPath(result.logoHomePage);
    coverPath.value = await _cacheImageAndGetPath(result.cover);

    backgroundPath.value =
        await _cacheImageAndGetPath(result.backgroundImageHomePage ?? '');
    backgroundImageCategoryPath.value =
        await _cacheImageAndGetPath(result.backgroundImageCategory ?? '');
    backgroundImageSubPath.value =
        await _cacheImageAndGetPath(result.backgroundImageSub ?? '');
    backgroundImageItemPath.value =
        await _cacheImageAndGetPath(result.backgroundImageItem ?? '');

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

      logoPath.value = await _cacheImageAndGetPath(local.logo);
      logoHomePagePath.value = await _cacheImageAndGetPath(local.logoHomePage);
      coverPath.value = await _cacheImageAndGetPath(local.cover);

      backgroundPath.value =
          await _cacheImageAndGetPath(local.backgroundImageHomePage ?? '');
      backgroundImageCategoryPath.value =
          await _cacheImageAndGetPath(local.backgroundImageCategory ?? '');
      backgroundImageSubPath.value =
          await _cacheImageAndGetPath(local.backgroundImageSub ?? '');
      backgroundImageItemPath.value =
          await _cacheImageAndGetPath(local.backgroundImageItem ?? '');
    } catch (e) {
      logger.w("loadLocalAdminData error: $e");
    }
  }
}
