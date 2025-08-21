// cart_state.dart
import 'package:misaalbyas/data/model/cart_model.dart';



class CartState {
  //final List<Product> cartItems;
  final List<CartModel> cartItems;

  CartState({this.cartItems = const [],});

}