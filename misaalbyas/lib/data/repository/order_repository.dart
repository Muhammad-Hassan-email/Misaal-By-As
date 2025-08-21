import 'package:flutter/foundation.dart';
import 'package:misaalbyas/data/model/order_model.dart';
import 'package:misaalbyas/data/providers/orders_provider.dart';

class OrderPlaceRepository {
  final OrderPlaceProvider provider;

  OrderPlaceRepository(this.provider);

  Future<OrderModel> placeOrder(Map<String, dynamic> orderData, int customerId) async {
    try {
      debugPrint('OrderPlaceRepository: Starting order placement');
      debugPrint('OrderPlaceRepository: Customer ID: $customerId');
      debugPrint('OrderPlaceRepository: Order data: ${orderData.toString()}');
      
      orderData['customer_id'] = customerId;
      final response = await provider.placeOrder(orderData);

      debugPrint('OrderPlaceRepository: Received response');
      final data = response.data;
      debugPrint('OrderPlaceRepository: Response data type: ${data.runtimeType}');
      debugPrint('OrderPlaceRepository: Response data: $data');

      if (data is Map<String, dynamic>) {
        final order = OrderModel.fromJson(data);
        debugPrint('OrderPlaceRepository: Successfully created OrderModel with ID: ${order.id}');
        return order;
      } else {
        debugPrint('OrderPlaceRepository: Invalid response format: ${data.runtimeType}');
        throw Exception("Invalid response format: ${data.runtimeType}");
      }
    } catch (e) {
      debugPrint('OrderPlaceRepository: Error placing order: $e');
      throw Exception('Failed to place order: $e');
    }
  }

  Future<List<OrderModel>> getOrdersByCustomerId(int customerId) async {
    try {
      debugPrint('OrderPlaceRepository: Fetching orders for customer: $customerId');
      
      final response = await provider.getOrdersByCustomerId(customerId);
      
      debugPrint('OrderPlaceRepository: Response type: ${response.runtimeType}');
      debugPrint('OrderPlaceRepository: Raw response: $response');
      
      final List<dynamic> data = response;
      final orders = data
          .map((json) => OrderModel.fromJson(json as Map<String, dynamic>))
          .toList();
          
      debugPrint('OrderPlaceRepository: Successfully parsed ${orders.length} orders');
      return orders;
    } catch (e) {
      debugPrint('OrderPlaceRepository: Error fetching orders: $e');
      throw Exception('Failed to fetch orders: $e');
    }
  }
}
