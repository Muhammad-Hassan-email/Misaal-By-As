import 'dart:convert';
import 'package:dio/dio.dart';

class OrderFetchProvider {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'https://misaalbyas.com/wp-json/wc/v3',
      headers: {
        'Authorization': 'Basic ${base64Encode(
          utf8.encode('ck_49a59e1f2d562a7b4e2d008653618746b053db8d:cs_0153085b3d0bf4d609c3d02709a28363992782b2'),
        )}',
        'Content-Type': 'application/json',
      },
    ),
  );

  Future<Map<String, dynamic>?> getOrderById(int orderId) async {
    try {
      final response = await _dio.get('/orders/$orderId');
      return response.data;
    } catch (e) {
      print('Error fetching order by ID: $e');
      return null;
    }
  }

  Future<int?> getWooCustomerIdByEmail(String email) async {
    try {
      final response = await _dio.get('/customers', queryParameters: {'email': email});
      final data = response.data;
      if (data is List && data.isNotEmpty) {
        return data[0]['id'];
      } else {
        print('No WooCommerce customer found for email: $email');
        return null;
      }
    } catch (e) {
      print('Error fetching WooCommerce ID: $e');
      return null;
    }
  }

  Future<List<dynamic>> getOrdersByCustomerId(int customerId) async {
    try {
      final response = await _dio.get(
        '/orders',
        queryParameters: {'customer': customerId, 'per_page': 20},
      );
      return response.data;
    } catch (e) {
      print('Error fetching orders: $e');
      return [];
    }
  }
}
