import 'package:equatable/equatable.dart';
import 'package:misaalbyas/data/model/order_model.dart'; // Adjust path if needed

abstract class OrderFetchState extends Equatable {
  const OrderFetchState();

  @override
  List<Object?> get props => [];
}

class OrderFetchInitial extends OrderFetchState {}

class OrderFetchLoading extends OrderFetchState {}

class OrderFetchSuccess extends OrderFetchState {
  final List<OrderModel> orders;

  const OrderFetchSuccess(this.orders);

  @override
  List<Object?> get props => [orders];
}

class OrderFetchFailure extends OrderFetchState {
  final String error;

  const OrderFetchFailure(this.error);

  @override
  List<Object?> get props => [error];
}
