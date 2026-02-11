class AdminModel {
  final int id;
  final String name;
  final String logo;
  final String color;
  final String backgroundColor;
  final String fColorCategory;
  final String fColorSub;
  final String fColorItem;
  final String fColorRating;
  final String font;
  final String facebookUrl;
  final String instagramUrl;
  final String whatsappPhone;
  final String cover;
  final String note;
  final String? messageBad;
  final String? messageGood;
  final String? messagePerfect;
  final int countSms;
  final int isSms;
  final int isSmsBad;
  final int isSmsGood;
  final int isSmsPerfect;
  final String? messageSms;
  final String userName;
  final String date;
  final int isRate;
  final int rateFormat;
  final int isTable;
  final double? latitude;
  final double? longitude;
  final String welcome;
  final String question;
  final String ifAnswerNo;
  final int isWelcomeMessage;
  final int isSubMove;
  final int visited;
  final int imageOrColor;
  final String? backgroundImageHomePage;
  final String? backgroundImageCategory;
  final String? backgroundImageSub;
  final String? backgroundImageItem;
  final double? rateOpacity;
  final double? subOpacity;
  final int imageOrWrite;
  final int showMoreThanOnePrice;
  final int? logoShape;
  final String? messageInHomePage;
  final String logoHomePage;
  final String favLang;
  final double? fontSizeWelcome;
  final String fontWelcome;
  final double? fontSizeCategory;
  final String fontCategory;
  final String fontItem;
  final double? fontSizeItem;
  final String? fontBoldCategory;
  final String? fontBoldItem;
  final String? emptyImage;
  final double? homeOpacity;
  final int menuId;
  final String menuName;
  final int emojiId;
  final String emojiName;
  final String badImage;
  final String goodImage;
  final String perfectImage;
  String localImagePath; // متغير لتخزين المسار المحلي للصورة

  AdminModel({
    required this.id,
    required this.name,
    required this.logo,
    required this.color,
    required this.backgroundColor,
    required this.fColorCategory,
    required this.fColorSub,
    required this.fColorItem,
    required this.fColorRating,
    required this.font,
    required this.facebookUrl,
    required this.instagramUrl,
    required this.whatsappPhone,
    required this.cover,
    required this.note,
    this.messageBad,
    this.messageGood,
    this.messagePerfect,
    required this.countSms,
    required this.isSms,
    required this.isSmsBad,
    required this.isSmsGood,
    required this.isSmsPerfect,
    this.messageSms,
    required this.userName,
    required this.date,
    required this.isRate,
    required this.rateFormat,
    required this.isTable,
    this.latitude,
    this.longitude,
    required this.welcome,
    required this.question,
    required this.ifAnswerNo,
    required this.isWelcomeMessage,
    required this.isSubMove,
    required this.visited,
    required this.imageOrColor,
    this.backgroundImageHomePage,
    this.backgroundImageCategory,
    this.backgroundImageSub,
    this.backgroundImageItem,
    this.rateOpacity,
    this.subOpacity,
    required this.imageOrWrite,
    required this.showMoreThanOnePrice,
    required this.logoShape,
    this.messageInHomePage,
    required this.logoHomePage,
    required this.favLang,
    this.fontSizeWelcome,
    required this.fontWelcome,
    this.fontSizeCategory,
    required this.fontCategory,
    required this.fontItem,
    this.fontSizeItem,
    this.fontBoldCategory,
    this.fontBoldItem,
    this.emptyImage,
    this.homeOpacity,
    required this.menuId,
    required this.menuName,
    required this.emojiId,
    required this.emojiName,
    required this.badImage,
    required this.goodImage,
    required this.perfectImage,
    this.localImagePath = '', // قيمة افتراضية إذا لم تكن الصورة مخزنة محليًا
  });

  factory AdminModel.fromJson(Map<String, dynamic> json) {
    return AdminModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      name: json['name'] ?? '',
      logo: json['logo']?.toString() ?? '',  // ✅ التأكد من تحويله إلى String
      color: json['color']?.toString() ?? '#FFFFFF',
      backgroundColor: json['background_color']?.toString() ?? '#FFFFFF',
      fColorCategory: json['f_color_category']?.toString() ?? '#000000',
      fColorSub: json['f_color_sub']?.toString() ?? '#000000',
      fColorItem: json['f_color_item']?.toString() ?? '#000000',
      fColorRating: json['f_color_rating']?.toString() ?? '#000000',
      font: json['font']?.toString() ?? 'Arial',
      facebookUrl: json['facebook_url']?.toString() ?? '',
      instagramUrl: json['instagram_url']?.toString() ?? '',
      whatsappPhone: json['whatsapp_phone']?.toString() ?? '',
      cover: json['cover']?.toString() ?? '',
      note: json['note']?.toString() ?? '',
      messageBad: json['message_bad']?.toString() ?? '',
      messageGood: json['message_good']?.toString() ?? '',
      messagePerfect: json['message_perfect']?.toString() ?? '',
      countSms: json['count_sms'] is int ? json['count_sms'] : int.tryParse(json['count_sms'].toString()) ?? 0,
      isSms: json['is_sms'] is int ? json['is_sms'] : int.tryParse(json['is_sms'].toString()) ?? 0,
      isSmsBad: json['is_sms_bad'] is int ? json['is_sms_bad'] : int.tryParse(json['is_sms_bad'].toString()) ?? 0,
      isSmsGood: json['is_sms_good'] is int ? json['is_sms_good'] : int.tryParse(json['is_sms_good'].toString()) ?? 0,
      isSmsPerfect: json['is_sms_perfect'] is int ? json['is_sms_perfect'] : int.tryParse(json['is_sms_perfect'].toString()) ?? 0,
      messageSms: json['message_sms']?.toString() ?? '',
      userName: json['user_name']?.toString() ?? '',
      date: json['date']?.toString() ?? '',
      isRate: json['is_rate'] is int ? json['is_rate'] : int.tryParse(json['is_rate'].toString()) ?? 0,
      rateFormat: json['rate_format'] is int ? json['rate_format'] : int.tryParse(json['rate_format'].toString()) ?? 0,
      isTable: json['is_table'] is int ? json['is_table'] : int.tryParse(json['is_table'].toString()) ?? 0,
      latitude: json['latitude'] != null ? double.tryParse(json['latitude'].toString()) : null,
      longitude: json['longitude'] != null ? double.tryParse(json['longitude'].toString()) : null,
      welcome: json['welcome']?.toString() ?? '',
      question: json['question']?.toString() ?? '',
      ifAnswerNo: json['if_answer_no']?.toString() ?? '',
      isWelcomeMessage: json['is_welcome_message'] is int ? json['is_welcome_message'] : int.tryParse(json['is_welcome_message'].toString()) ?? 0,
      isSubMove: json['is_sub_move'] is int ? json['is_sub_move'] : int.tryParse(json['is_sub_move'].toString()) ?? 0,
      visited: json['visited'] is int ? json['visited'] : int.tryParse(json['visited'].toString()) ?? 0,
      imageOrColor: json['image_or_color'] is int ? json['image_or_color'] : int.tryParse(json['image_or_color'].toString()) ?? 0,
      backgroundImageHomePage: json['background_image_home_page']?.toString() ?? '',
      backgroundImageCategory: json['background_image_category']?.toString() ?? '',
      backgroundImageSub: json['background_image_sub']?.toString() ?? '',
      backgroundImageItem: json['background_image_item']?.toString() ?? '',
      rateOpacity: json['rate_opacity'] != null ? double.tryParse(json['rate_opacity'].toString()) : null,
      subOpacity: json['sub_opacity'] != null ? double.tryParse(json['sub_opacity'].toString()) : null,
      imageOrWrite: json['image_or_write'] is int ? json['image_or_write'] : int.tryParse(json['image_or_write'].toString()) ?? 0,
      showMoreThanOnePrice: json['show_more_than_one_price'] is int ? json['show_more_than_one_price'] : int.tryParse(json['show_more_than_one_price'].toString()) ?? 0,
      logoShape: json['logo_shape'] is int
          ? json['logo_shape']
          : int.tryParse(json['logo_shape'].toString()) ?? 1, // Use 0 as default if parsing fails

      messageInHomePage: json['message_in_home_page']?.toString() ?? '',
      logoHomePage: json['logo_home_page']?.toString() ?? '',
      favLang: json['fav_lang']?.toString() ?? '',
      fontSizeWelcome: json['font_size_welcome'] != null ? double.tryParse(json['font_size_welcome'].toString()) : null,
      fontWelcome: json['font_welcome']?.toString() ?? 'Arial',
      fontSizeCategory: json['font_size_category'] != null ? double.tryParse(json['font_size_category'].toString()) : null,
      fontCategory: json['font_category']?.toString() ?? 'Arial',
      fontItem: json['font_item']?.toString() ?? 'Arial',
      fontSizeItem: json['font_size_item'] != null ? double.tryParse(json['font_size_item'].toString()) : null,
      fontBoldCategory: json['font_bold_category']?.toString() ?? '',
      fontBoldItem: json['font_bold_item']?.toString() ?? '',
      emptyImage: json['empty_image']?.toString() ?? '',
      homeOpacity: json['home_opacity'] != null ? double.tryParse(json['home_opacity'].toString()) : null,
      menuId: json['menu_id'] is int ? json['menu_id'] : int.tryParse(json['menu_id'].toString()) ?? 0,
      menuName: json['menu_name']?.toString() ?? '',
      emojiId: json['emoji_id'] is int ? json['emoji_id'] : int.tryParse(json['emoji_id'].toString()) ?? 0,
      emojiName: json['emoji_name']?.toString() ?? '',
      badImage: json['bad_image']?.toString() ?? '',
      goodImage: json['good_image']?.toString() ?? '',
      perfectImage: json['perfect_image']?.toString() ?? '',
      localImagePath: '', // ✅ سيتم تحديثه لاحقًا عند تخزين الصورة محليًا
    );
  }


  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'logo': logo,
      'color': color,
      'background_color': backgroundColor,
      'f_color_category': fColorCategory,
      'f_color_sub': fColorSub,
      'f_color_item': fColorItem,
      'f_color_rating': fColorRating,
      'font': font,
      'facebook_url': facebookUrl,
      'instagram_url': instagramUrl,
      'whatsapp_phone': whatsappPhone,
      'cover': cover,
      'note': note,
      'message_bad': messageBad,
      'message_good': messageGood,
      'message_perfect': messagePerfect,
      'count_sms': countSms,
      'is_sms': isSms,
      'is_sms_bad': isSmsBad,
      'is_sms_good': isSmsGood,
      'is_sms_perfect': isSmsPerfect,
      'message_sms': messageSms,
      'user_name': userName,
      'date': date,
      'is_rate': isRate,
      'rate_format': rateFormat,
      'is_table': isTable,
      'latitude': latitude,
      'longitude': longitude,
      'welcome': welcome,
      'question': question,
      'if_answer_no': ifAnswerNo,
      'is_welcome_message': isWelcomeMessage,
      'is_sub_move': isSubMove,
      'visited': visited,
      'image_or_color': imageOrColor,
      'background_image_home_page': backgroundImageHomePage,
      'background_image_category': backgroundImageCategory,
      'background_image_sub': backgroundImageSub,
      'background_image_item': backgroundImageItem,
      'rate_opacity': rateOpacity,
      'sub_opacity': subOpacity,
      'image_or_write': imageOrWrite,
      'show_more_than_one_price': showMoreThanOnePrice,
      'logo_shape': logoShape,
      'message_in_home_page': messageInHomePage,
      'logo_home_page': logoHomePage,
      'fav_lang': favLang,
      'font_size_welcome': fontSizeWelcome,
      'font_welcome': fontWelcome,
      'font_size_category': fontSizeCategory,
      'font_category': fontCategory,
      'font_item': fontItem,
      'font_size_item': fontSizeItem,
      'font_bold_category': fontBoldCategory,
      'font_bold_item': fontBoldItem,
      'empty_image': emptyImage,
      'home_opacity': homeOpacity,
      'menu_id': menuId,
      'menu_name': menuName,
      'emoji_id': emojiId,
      'emoji_name': emojiName,
      'bad_image': badImage,
      'good_image': goodImage,
      'perfect_image': perfectImage,
      'local_image_path': localImagePath, // التأكد من تضمينه عند الحفظ
    };
  }

}
