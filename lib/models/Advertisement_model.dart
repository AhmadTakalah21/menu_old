class Advertisement {
  final int id;
  final String imageUrl;
  final String title;
  final String fromDate;
  final String toDate;
  final int isPanorama;
  final int hideDate;
  String localImagePath; // متغير لتخزين المسار المحلي للصورة

  Advertisement({
    required this.id,
    required this.imageUrl,
    required this.title,
    required this.fromDate,
    required this.toDate,
    required this.isPanorama,
    required this.hideDate,
    this.localImagePath = '', // قيمة افتراضية إذا لم تكن الصورة مخزنة محليًا
  });

  factory Advertisement.fromJson(Map<String, dynamic> json) {
    return Advertisement(
      id: json['id'],
      imageUrl: json['image_url'],
      title: json['title'] ?? "",
      fromDate: json['from_date'],
      toDate: json['to_date'],
      isPanorama: json['is_panorama'],
      hideDate: json['hide_date'],
      localImagePath: '', // سيتم تحديثه لاحقًا عند تخزين الصورة محليًا
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'image_url': imageUrl,
      'title': title,
      'from_date': fromDate,
      'to_date': toDate,
      'is_panorama': isPanorama,
      'hide_date': hideDate,
      'local_image_path': localImagePath, // التأكد من تضمينه عند الحفظ
    };
  }
}
