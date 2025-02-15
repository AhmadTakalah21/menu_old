import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/AdminCategoriesResponse.dart';
import '../models/advertisement_model.dart';
import '../models/admin_model.dart';

class AdminCategoriesService {
  final String language;

  AdminCategoriesService(this.language);

  Future<AdminCategoriesResponse> fetchAdminCategories(int adminId) async {
    final url = Uri.parse('https://api.menu.sy/user_api/show_admin_categories?adminId=$adminId');
    try {
      final response = await http.get(
        url,
        headers: {
          'Accept': 'application/json',
          'language': language, // تمرير اللغة في الهيدر
        },
      );

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        return AdminCategoriesResponse.fromJson(jsonResponse);
      } else {
        throw Exception('Failed to load admin categories: ${response.statusCode}');
      }
    } catch (error) {
      throw Exception('Error fetching admin categories: $error');
    }
  }

  Future<AdminModel> fetchAdminData() async {
    final url = Uri.parse('https://api.menu.sy/user_api/show_admin_by_name?adminName=Versailles%20café');
    try {
      final response = await http.get(
        url,
        headers: {
          'Accept': 'application/json',
          'language': language, // تمرير اللغة في الهيدر
        },
      );

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        return AdminModel.fromJson(jsonResponse['data']);
      } else {
        throw Exception('Failed to fetch admin data: ${response.statusCode}');
      }
    } catch (error) {
      throw Exception('Error fetching admin data: $error');
    }
  }

  Future<List<Advertisement>> fetchAdvertisements(int adminId) async {
    final url = Uri.parse('https://api.menu.sy/user_api/show_advertisements?adminId=$adminId');
    try {
      final response = await http.get(
        url,
        headers: {
          'Accept': 'application/json',
          'language': language, // تمرير اللغة في الهيدر
        },
      );

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        final ads = (jsonResponse['data'] as List)
            .map((ad) => Advertisement.fromJson(ad))
            .toList();
        return ads;
      } else {
        throw Exception('Failed to fetch advertisements: ${response.statusCode}');
      }
    } catch (error) {
      throw Exception('Error fetching advertisements: $error');
    }
  }
}


