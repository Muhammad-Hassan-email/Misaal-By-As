// import 'package:dio/dio.dart';
// import 'package:flutter/foundation.dart';
// import 'package:misaalbyas/DTO/order%20DTO_files/order_request_dto.dart';

// class OrderService {
//   final Dio dio;

//   OrderService(this.dio);

//   Future<Response> createOrder(CreateOrderRequestDto order) async {
//     try {
//       debugPrint('OrderService: Creating order with data: ${order.toJson()}');
      
//       final response = await dio.post(
//         'orders',  // Remove the /wp-json/wc/v3/ prefix as it should be in baseUrl
//         data: order.toJson(),
//       );

//       debugPrint('OrderService: Order creation response status: ${response.statusCode}');
//       debugPrint('OrderService: Order creation response data: ${response.data}');

//       return response;
//     } catch (e) {
//       debugPrint('OrderService: Order creation failed: $e');
//       if (e is DioException) {
//         debugPrint('OrderService: DioError details:');
//         debugPrint('  Type: ${e.type}');
//         debugPrint('  Message: ${e.message}');
//         debugPrint('  Response: ${e.response?.data}');
//       }
//       rethrow;
//     }
//   }
// }
