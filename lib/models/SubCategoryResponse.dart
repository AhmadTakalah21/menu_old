class SubCategoryResponse {
  final int currentPage;
  final List<SubCategory> data;

  SubCategoryResponse({
    required this.currentPage,
    required this.data,
  });

  factory SubCategoryResponse.fromJson(Map<String, dynamic> json) {
    return SubCategoryResponse(
      currentPage: json['current_page'] ?? 1,
      data: (json['data'] as List?)
              ?.map((item) => SubCategory.fromJson(item))
              .toList() ??
          [],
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
  String localImagePath;

  SubCategory({
    required this.id,
    required this.name,
    required this.name2,
    required this.nameAr,
    required this.nameEn,
    required this.imageUrl,
    required this.index,
    required this.isActive,
    this.localImagePath = '',
  });

  factory SubCategory.fromJson(Map<String, dynamic> json) {
    return SubCategory(
      id: json['id'] ?? 0,
      name: json['name'] ?? 'No Name',
      name2: json['name2'] ?? '',
      nameAr: json['name_ar'] ?? '',
      nameEn: json['name_en'] ?? '',
      imageUrl: json['image_url'] ?? '/default_image.jpg',
      index: json['index'] ?? 0,
      isActive: json['is_active'] ?? 0,
      localImagePath: '',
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
      'local_image_path': localImagePath,
    };
  }
}
