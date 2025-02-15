import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/item_model.dart';

class ItemService {
  final String _baseUrl = 'https://api.menu.sy';
  final String language; // إضافة متغير اللغة
  ItemService(this.language);

  Future<List<Item>> fetchItems(int masterId, {int? subCategoryId}) async {
    // تعديل الرابط لدعم `subCategoryId` بشكل اختياري
    final url = Uri.parse(
        '$_baseUrl/user_api/show_items?masterId=$masterId${subCategoryId != null ? '&subId=$subCategoryId' : ''}');

    try {
      final response = await http.get(
        url,
        headers: {
          'Accept': 'application/json',
          'language': language,
        },
      );

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        return (jsonResponse['data'] as List)
            .map((item) => Item.fromJson(item))
            .toList();
      } else {
        throw Exception('Failed to load items: ${response.statusCode}');
      }
    } catch (error) {
      throw Exception('Error fetching items: $error');
    }
  }
}
