import 'package:misaalbyas/DTO/OrderHistoryDTO/FetchOrders/fetchorder_provider.dart';
import 'package:misaalbyas/data/model/order_model.dart';

class OrderFetchRepository {
  final OrderFetchProvider provider;

  OrderFetchRepository(this.provider);

  Future<int?> getWooCustomerIdByEmail(String email) {
    return provider.getWooCustomerIdByEmail(email);
  }

  Future<List<OrderModel>> getOrdersByCustomerId(int customerId) async {
    final response = await provider.getOrdersByCustomerId(customerId);
    return response.map<OrderModel>((json) => OrderModel.fromJson(json)).toList();
  }

  Future<OrderModel?> getOrderById(int orderId) async {
    final json = await provider.getOrderById(orderId);
    if (json != null) {
      return OrderModel.fromJson(json);
    }
    return null;
  }
}
