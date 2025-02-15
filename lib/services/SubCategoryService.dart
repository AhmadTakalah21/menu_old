import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/SubCategoryResponse.dart';

class SubCategoryService {
  final String _baseUrl = 'https://api.menu.sy';
  final String language; // إضافة متغير اللغة

  // تمرير اللغة عند إنشاء الكائن
  SubCategoryService(this.language);

  Future<SubCategoryResponse> fetchSubCategories(int masterId) async {
    final url = Uri.parse('$_baseUrl/user_api/show_master_categories?masterId=$masterId');
    print("API URL: $url"); // طباعة الرابط
    try {
      final response = await http.get(
        url,
        headers: {
          'Accept': 'application/json', // تحديد نوع الاستجابة المطلوبة
          'language': language, // استخدام اللغة الديناميكية
        },
      );
      print("API Response: ${response.body}"); // طباعة محتوى الاستجابة

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        return SubCategoryResponse.fromJson(jsonResponse);
      } else {
        throw Exception('Failed to load subcategories: ${response.statusCode}');
      }
    } catch (error) {
      throw Exception('Error fetching subcategories: $error');
    }
  }
}
