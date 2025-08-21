// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:misaalbyas/DTO/OrderHistoryDTO/FetchOrders/fetchorder_repository.dart';
// import 'package:misaalbyas/logic/order/orders_state.dart';

// class OrderFetchCubit extends Cubit<OrderPlaceState> {
//   final OrderFetchRepository repository;

//   OrderFetchCubit(this.repository) : super(OrderInitial());

//   Future<void> fetchOrdersByEmail(String email) async {
//     emit(OrderLoading());

//     try {
//       final customerId = await repository.getWooCustomerIdByEmail(email);
//       if (customerId != null) {
//         final orders = await repository.getOrdersByCustomerId(customerId);
//         emit(OrderSuccess(orders));
//       } else {
//         emit(OrderFailure("No WooCommerce account found for this email."));
//       }
//     } catch (e) {
//       emit(OrderFailure("Failed to fetch orders: $e"));
//     }
//   }

//   Future<void> fetchOrderById(int orderId) async {
//     emit(OrderLoading());
//     try {
//       final order = await repository.getOrderById(orderId);
//       if (order != null) {
//         emit(OrderSuccess([order])); // wrap in a list for consistency
//       } else {
//         emit(OrderFailure("Order not found."));
//       }
//     } catch (e) {
//       emit(OrderFailure("Failed to fetch order by ID: $e"));
//     }
//   }
// }


import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:misaalbyas/DTO/OrderHistoryDTO/FetchOrders/fetchorder_repository.dart';
import 'package:misaalbyas/DTO/OrderHistoryDTO/fetchorder_state.dart'; // 👈 use the correct state file

class OrderFetchCubit extends Cubit<OrderFetchState> {
  final OrderFetchRepository repository;

  OrderFetchCubit(this.repository) : super(OrderFetchInitial());

  Future<void> fetchOrdersByEmail(String email) async {
    emit(OrderFetchLoading());

    try {
      final customerId = await repository.getWooCustomerIdByEmail(email);
      if (customerId != null) {
        final orders = await repository.getOrdersByCustomerId(customerId);
        emit(OrderFetchSuccess(orders)); // 👈 match this state class
      } else {
        emit(OrderFetchFailure("No WooCommerce account found for this email."));
      }
    } catch (e) {
      emit(OrderFetchFailure("Failed to fetch orders: $e"));
    }
  }

  Future<void> fetchOrderById(int orderId) async {
    emit(OrderFetchLoading());
    try {
      final order = await repository.getOrderById(orderId);
      if (order != null) {
        emit(OrderFetchSuccess([order])); // wrap in a list
      } else {
        emit(OrderFetchFailure("Order not found."));
      }
    } catch (e) {
      emit(OrderFetchFailure("Failed to fetch order by ID: $e"));
    }
  }
}
