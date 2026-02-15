import 'dart:convert';
import 'dart:io';

import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../Configuration/app_locale.dart';
import '../models/Admin_model.dart';
import '../models/SubCategoryResponse.dart';
import '../services/SubCategoryService.dart';
import '../controllers/home_controller.dart';

class SubCategoryController extends GetxController {
  SubCategoryController({SubCategoryService? service})
      : _service = service ?? SubCategoryService();

  final SubCategoryService _service;

  final isLoading = true.obs;
  final subCategories = <SubCategory>[].obs;
  final errorMessage = RxnString();

  final backgroundColor = ''.obs;
  final fontColor = ''.obs;
  final fontName = ''.obs;

  late final int masterId;
  late final AdminModel adminModel;

  final HomeController homeController = Get.find<HomeController>();

  // ✅ مفاتيح الكاش
  static const _kSubcategoriesData = 'subcategoriesData_v1'; // خليه versioned
  static const _kSubcategoriesUpdatedAt = 'subcategoriesUpdatedAt_v1';

  String get _storageBase => 'https://api.menu.sy/storage';

  @override
  void onInit() {
    super.onInit();

    final args = Get.arguments;

    // ✅ 1) args ممكن يكون null أو مش Map
    final Map<String, dynamic> mapArgs =
    (args is Map) ? Map<String, dynamic>.from(args) : <String, dynamic>{};

    // ✅ 2) adminModel: تحويل آمن من Map<dynamic,dynamic> إلى Map<String,dynamic>
    final dynamic rawAdmin = mapArgs['adminModel'];

    if (rawAdmin is AdminModel) {
      adminModel = rawAdmin;
    } else if (rawAdmin is Map) {
      adminModel = AdminModel.fromJson(Map<String, dynamic>.from(rawAdmin));
    } else {
      adminModel = AdminModel.fromJson(<String, dynamic>{});
    }

    // ✅ 3) masterId: تحويل آمن (قد يأتي String أو int أو null)
    final dynamic rawMasterId = mapArgs['masterId'];
    masterId = int.tryParse(rawMasterId?.toString() ?? '') ?? 0;

    backgroundColor.value = (adminModel.backgroundColor ?? '#FFFFFF').toString();
    fontColor.value = (adminModel.fColorSub ?? '#000000').toString();
    fontName.value = (adminModel.font ?? 'Roboto').toString();

    if (masterId <= 0) {
      errorMessage.value = 'Master ID is missing';
      isLoading.value = false;
      return;
    }

    // ✅ لا تعمل ever داخل onInit بدون حفظ الـworker (حتى لا يتكرر)
    ever(AppLocale.language, (_) => initializeData());

    initializeData();
  }


  Future<void> initializeData() async {
    isLoading(true);
    errorMessage.value = null;

    try {
      final isConnected = await homeController.isConnectedToInternet();

      if (isConnected) {
        final ok = await _fetchFromServer();
        if (!ok) {
          await _loadFromLocal(); // fallback
        }
      } else {
        await _loadFromLocal();
      }
    } catch (e) {
      errorMessage.value = 'Failed to load data';
      await _loadFromLocal();
    } finally {
      isLoading(false);
    }
  }

  Future<bool> _fetchFromServer() async {
    final response = await _service.fetchSubCategories(masterId: masterId);
    if (response == null) return false;

    final list = response.data;
    if (list.isEmpty) {
      subCategories.clear();
      await _saveToLocal([]);
      return true;
    }

    // ✅ تنزيل الصور محليًا (بدون حذف القديم إذا موجود)
    for (final s in list) {
      final img = s.imageUrl.toString();
      if (img.trim().isEmpty) continue;

      final netUrl = _completeStorageUrl(img);
      final ext = _getImageExtension(netUrl);
      final fileName = 'subCategory_${s.id}$ext';

      final localPath = await _downloadAndCacheImage(netUrl, fileName);
      s.localImagePath = localPath ?? '';
    }

    subCategories.assignAll(list);
    await _saveToLocal(list);
    return true;
  }

  Future<void> _saveToLocal(List<SubCategory> list) async {
    final prefs = await SharedPreferences.getInstance();

    // نخزن Map: { masterId: [..] }
    final Map<String, dynamic> all = {};

    final existing = prefs.getString(_kSubcategoriesData);
    if (existing != null && existing.isNotEmpty) {
      try {
        all.addAll(json.decode(existing) as Map<String, dynamic>);
      } catch (_) {}
    }

    all[masterId.toString()] = list.map((e) => e.toJson()).toList();
    await prefs.setString(_kSubcategoriesData, json.encode(all));

    // updatedAt per masterId
    final Map<String, dynamic> updated = {};
    final existingUpdated = prefs.getString(_kSubcategoriesUpdatedAt);
    if (existingUpdated != null && existingUpdated.isNotEmpty) {
      try {
        updated.addAll(json.decode(existingUpdated) as Map<String, dynamic>);
      } catch (_) {}
    }
    updated[masterId.toString()] = DateTime.now().toIso8601String();
    await prefs.setString(_kSubcategoriesUpdatedAt, json.encode(updated));
  }

  Future<void> _loadFromLocal() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kSubcategoriesData);

    if (raw == null || raw.isEmpty) {
      subCategories.clear();
      errorMessage.value ??= 'No local data';
      return;
    }

    final all = json.decode(raw) as Map<String, dynamic>;
    final data = all[masterId.toString()];

    if (data == null || data is! List) {
      subCategories.clear();
      errorMessage.value ??= 'No local data for this category';
      return;
    }

    final list = data
        .map((e) => SubCategory.fromJson(e as Map<String, dynamic>))
        .toList();

    // ✅ ربط صور محلية إن وجدت
    final dir = await getApplicationDocumentsDirectory();
    for (final s in list) {
      final img = s.imageUrl.toString();
      if (img.trim().isEmpty) {
        s.localImagePath = '';
        continue;
      }

      // نفس اسم الملف اللي نخزّنه
      final netUrl = _completeStorageUrl(img);
      final ext = _getImageExtension(netUrl);
      final fileName = 'subCategory_${s.id}$ext';
      final filePath = '${dir.path}/$fileName';

      s.localImagePath = File(filePath).existsSync() ? filePath : '';
    }

    subCategories.assignAll(list);
  }

  String _completeStorageUrl(String url) {
    if (url.startsWith('http')) return url;
    // غالباً API يرجع "/Admin/..." ضمن storage
    final clean = url.startsWith('/') ? url : '/$url';
    return '$_storageBase$clean';
  }

  String _getImageExtension(String url) {
    try {
      final uri = Uri.parse(url);
      final last = uri.pathSegments.isNotEmpty ? uri.pathSegments.last : '';
      if (last.contains('.')) return last.substring(last.lastIndexOf('.'));
    } catch (_) {}
    return '.jpg';
  }

  Future<String?> _downloadAndCacheImage(String url, String fileName) async {
    try {
      if (url.trim().isEmpty) return null;

      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/$fileName');

      // ✅ إذا موجودة مسبقاً لا تعيد تحميل
      if (file.existsSync()) return file.path;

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

  Future<void> retryLoading() => initializeData();
}
