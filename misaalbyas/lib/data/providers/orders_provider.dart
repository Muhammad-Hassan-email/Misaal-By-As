import 'dart:convert';
import 'package:dio/dio.dart';

class OrderPlaceProvider {
  final Dio dio;

  OrderPlaceProvider()
      : dio = Dio(
          BaseOptions(
            baseUrl: 'https://misaalbyas.com/wp-json/wc/v3/',
            headers: {
              'Authorization': 'Basic ${base64Encode(utf8.encode(
                  'ck_49a59e1f2d562a7b4e2d008653618746b053db8d:cs_0153085b3d0bf4d609c3d02709a28363992782b2'))}',
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            validateStatus: (status) => status != null && status < 500,
          ),
        );

  Future<Response> placeOrder(Map<String, dynamic> orderData) async {
    try {
      final response = await dio.post(
        'orders',
        data: orderData,
      );

      print('✅ Order response status: ${response.statusCode}');
      print('✅ Order response body: ${response.data}');
      return response;
    } on DioException catch (e) {
      print('❌ Dio error: $e');
      print('❌ Dio error: ${e.message}');
      print('❌ Response status: ${e.response?.statusCode}');
      print('❌ Response data: ${e.response?.data}');
      rethrow;
    }
  }

  Future<List<dynamic>> getOrdersByCustomerId(int customerId) async {
    try {
      final response = await dio.get(
        'orders',
        queryParameters: {
          'customer': customerId,
        },
      );
      return response.data;
    } catch (e) {
      throw Exception("Failed to fetch orders: $e");
    }
  }
}
