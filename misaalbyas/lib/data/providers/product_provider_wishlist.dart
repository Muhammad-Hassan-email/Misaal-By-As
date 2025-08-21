import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:misaalbyas/data/model/product_model.dart';

class ProductProvider {
  final Dio _dio = Dio();

  static const String _baseUrl = 'https://misaalbyas.com/wp-json/wc/v3';

  static String get _authHeader => 'Basic ${base64Encode(utf8.encode(
          'ck_49a59e1f2d562a7b4e2d008653618746b053db8d:cs_0153085b3d0bf4d609c3d02709a28363992782b2'))}';

  // 🔹 Fetch one product by ID
  Future<Product> getProductById(int id) async {
    try {
      final response = await _dio.get(
        '$_baseUrl/products/$id',
        options: Options(headers: _headers),
      );
      return Product.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to load product: $e');
    }
  }

  // 🔹 Fetch products by category
  Future<List<Product>> fetchProductsByCategory(int categoryId) async {
    try {
      final response = await _dio.get(
        '$_baseUrl/products?category=$categoryId&per_page=100',
        options: Options(headers: _headers),
      );
      final List data = response.data;
      return data.map((json) => Product.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to load products by category: $e');
    }
  }

  // 🔹 Common headers
  Map<String, String> get _headers => {
        'Authorization': _authHeader,
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };
}
