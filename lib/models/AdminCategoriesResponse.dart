class AdminCategoriesResponse {
  final int currentPage;
  final List<AdminCategory> categories;
  final String? nextPageUrl;
  final String? prevPageUrl;

  AdminCategoriesResponse({
    required this.currentPage,
    required this.categories,
    this.nextPageUrl,
    this.prevPageUrl,
  });

  factory AdminCategoriesResponse.fromJson(Map<String, dynamic> json) {
    return AdminCategoriesResponse(
      currentPage: json['current_page'] ?? 0,
      categories: (json['data'] as List)
          .map((category) => AdminCategory.fromJson(category))
          .toList(),
      nextPageUrl: json['next_page_url'],
      prevPageUrl: json['prev_page_url'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'current_page': currentPage,
      'data': categories.map((category) => category.toJson()).toList(),
      'next_page_url': nextPageUrl,
      'prev_page_url': prevPageUrl,
    };
  }
}

class AdminCategory {
  final int id;
  final String name;
  final String name2;
  final String nameAr;
  final String nameEn;
  final String imageUrl;
  final int index;
  final int isSub;
  final int isActive;
  final int content;
  String localImagePath; // متغير لتخزين المسار المحلي للصورة

  AdminCategory({
    required this.id,
    required this.name,
    required this.name2,
    required this.nameAr,
    required this.nameEn,
    required this.imageUrl,
    required this.index,
    required this.isSub,
    required this.isActive,
    required this.content,
    this.localImagePath = '', // قيمة افتراضية إذا لم تكن الصورة مخزنة محليًا
  });

  factory AdminCategory.fromJson(Map<String, dynamic> json) {
    return AdminCategory(
      id: json['id'],
      name: json['name'] ?? '',
      name2: json['name2'] ?? '',
      nameAr: json['name_ar'] ?? '',
      nameEn: json['name_en'] ?? '',
      imageUrl: json['image_url'] ?? '',
      index: json['index'] ?? 0,
      isSub: json['is_sub'] ?? 0,
      isActive: json['is_active'] ?? 0,
      content: json['content'] ?? 0,
      localImagePath: '', // سيتم تحديثه لاحقًا عند تخزين الصورة محليًا
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'name2': name2,
      'name_ar': nameAr,
      'name_en': nameEn,
      'image_url': imageUrl,
      'index': index,
      'is_sub': isSub,
      'is_active': isActive,
      'content': content,
      'local_image_path': localImagePath, // التأكد من تضمينه عند الحفظ
    };
  }
}
