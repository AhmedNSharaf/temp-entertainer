import 'dart:convert';
import 'package:enter_tainer/app/models/category_model.dart';
import 'package:http/http.dart' as http;
import 'package:neuss_utils/utils/utils.dart';

class CategoryService {
  static const String baseUrl = 'http://194.164.201.35:5000/api';

  static Future<List<CategoryModel>> fetchCategories(String token) async {
    if (token.isEmpty) {
      mPrint('⚠️ Token is empty');
      throw Exception('Token is required');
    }

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/categories'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      mPrint('Status Code: ${response.statusCode}');
      mPrint('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);

        if (jsonResponse['data'] == null || jsonResponse['data'] is! List) {
          throw Exception('Invalid data format received from server');
        }

        final List<dynamic> data = jsonResponse['data'];
        return data.map((e) => CategoryModel.fromJson(e)).toList();
      } else if (response.statusCode == 401) {
        mPrint('❌ Unauthorized - Invalid or expired token');
        throw Exception('Unauthorized: Invalid or expired token');
      } else {
        throw Exception('Server responded with status ${response.statusCode}: ${response.reasonPhrase}');
      }
    } catch (e, stackTrace) {
      mPrint('❌ Fetch categories error: $e\n$stackTrace');
      throw Exception('Unexpected error while fetching categories');
    }
  }
}
