class Item {
  final int id;
  final String name;
  final String name2;
  final String nameAr;
  final String nameEn;
  final String? price;
  final String? description;
  final String? description2;
  final int index;
  final List<ImageUrl> itemImages;
  final int isActive;
  final int isPanorama;

  Item({
    required this.id,
    required this.name,
    required this.name2,
    required this.nameAr,
    required this.nameEn,
    this.price,
    this.description,
    this.description2,
    required this.index,
    required this.itemImages,
    required this.isActive,
    required this.isPanorama,
  });

  factory Item.fromJson(Map<String, dynamic> json) {
    return Item(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      name2: json['name2'] ?? '',
      nameAr: json['name_ar'] ?? '',
      nameEn: json['name_en'] ?? '',
      price: json['price'] != null ? json['price'].toString() : null,
      description: json['description'] ?? '',
      description2: json['description2'] ?? '',
      index: json['index'] ?? 0,
      itemImages: (json['item_images'] as List?)
              ?.map((imageJson) => ImageUrl.fromJson(imageJson))
              .toList() ??
          [],
      isActive: json['is_active'] ?? 0,
      isPanorama: json['is_panorama'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'name2': name2,
      'name_ar': nameAr,
      'name_en': nameEn,
      'price': price,
      'description': description,
      'description2': description2,
      'index': index,
      'item_images': itemImages.map((image) => image.toJson()).toList(),
      'is_active': isActive,
      'is_panorama': isPanorama,
    };
  }
}

class ImageUrl {
  final String imageUrl;
  String localImagePath;

  ImageUrl({
    required this.imageUrl,
    this.localImagePath = '',
  });

  factory ImageUrl.fromJson(Map<String, dynamic> json) {
    return ImageUrl(
      imageUrl: json['image_url'] ?? '',
      localImagePath: json['local_image_path'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'image_url': imageUrl,
      'local_image_path': localImagePath.isNotEmpty ? localImagePath : '',
    };
  }
}
