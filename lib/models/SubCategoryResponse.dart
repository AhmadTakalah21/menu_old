class SubCategoryResponse {
  final int currentPage;
  final List<SubCategory> data;

  SubCategoryResponse({
    required this.currentPage,
    required this.data,
  });

  factory SubCategoryResponse.fromJson(Map<String, dynamic> json) {
    return SubCategoryResponse(
      currentPage: json['current_page'] ?? 1, // قيمة افتراضية إذا كان current_page مفقودًا
      data: (json['data'] as List?)
          ?.map((item) => SubCategory.fromJson(item))
          .toList() ??
          [], // قائمة فارغة إذا كان data null
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'current_page': currentPage,
      'data': data.map((item) => item.toJson()).toList(),
    };
  }
}

class SubCategory {
  final int id;
  final String name;
  final String name2;
  final String nameAr;
  final String nameEn;
  final String imageUrl;
  final int index;
  final int isActive;
  String localImagePath; // متغير لتخزين المسار المحلي للصورة

  SubCategory({
    required this.id,
    required this.name,
    required this.name2,
    required this.nameAr,
    required this.nameEn,
    required this.imageUrl,
    required this.index,
    required this.isActive,
    this.localImagePath = '', // قيمة افتراضية إذا لم تكن الصورة مخزنة محليًا
  });

  factory SubCategory.fromJson(Map<String, dynamic> json) {
    return SubCategory(
      id: json['id'] ?? 0, // قيمة افتراضية إذا كان id مفقودًا
      name: json['name'] ?? 'No Name', // قيمة افتراضية للنصوص
      name2: json['name2'] ?? '',
      nameAr: json['name_ar'] ?? '',
      nameEn: json['name_en'] ?? '',
      imageUrl: json['image_url'] ?? '/default_image.jpg', // صورة افتراضية
      index: json['index'] ?? 0, // قيمة افتراضية
      isActive: json['is_active'] ?? 0, // قيمة افتراضية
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
      'is_active': isActive,
      'local_image_path': localImagePath, // التأكد من تضمينه عند الحفظ
    };
  }
}
