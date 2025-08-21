import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:misaalbyas/DTO/order%20DTO_files/order_request_dto.dart';
import 'package:misaalbyas/data/repository/order_repository.dart';
import 'package:misaalbyas/logic/authentication/authentication_cubit.dart';
import 'package:misaalbyas/logic/authentication/authentication_state.dart';
import 'package:misaalbyas/logic/order/orders_state.dart';

class OrdersPlaceCubit extends Cubit<OrderPlaceState> {
  final OrderPlaceRepository orderRepository;
  //final AuthCubit authCubit;

  OrdersPlaceCubit(this.orderRepository, AuthCubit read) : super(OrderInitial());

  Future<void> placeOrder(CreateOrderRequestDto orderData, int customerId, dynamic authCubit) async {
    debugPrint('OrdersPlaceCubit: Starting order placement process');
    emit(OrderLoading());
    
    try {
      final authState = authCubit.state;
      debugPrint('OrdersPlaceCubit: Auth state type: ${authState.runtimeType}');
      
      if (authState is AuthAuthenticated) {
        debugPrint('OrdersPlaceCubit: User is authenticated, userId: ${authState.userId}');
        orderData.customerId = authState.userId!;
        debugPrint('OrdersPlaceCubit: Order data prepared: ${orderData.toJson()}');

        final order = await orderRepository.placeOrder(orderData.toJson(), orderData.customerId);
        debugPrint('OrdersPlaceCubit: Order placed successfully: ${order.id}');
        
        emit(OrderPlaced(order));
      } else {
        debugPrint('OrdersPlaceCubit: User not authenticated');
        emit(OrderFailure('User not authenticated'));
      }
    } catch (e) {
      debugPrint('OrdersPlaceCubit: Error placing order: $e');
      emit(OrderFailure('Failed to place order: $e'));
    }
  }
}
