import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:misaalbyas/data/model/cart_model.dart';
import 'package:misaalbyas/data/model/product_model.dart';
import 'cart_state.dart';

class CartCubit extends Cubit<CartState> {
  CartCubit() : super(CartState());

  bool isInCart(int productId) {
    return state.cartItems.any((item) => item.product.id == productId);
  }

  void addToCart(Product product, {String? selectedSize}) {
    if (product.stockStatus == false) {
      return; // Don't add to cart if out of stock
    }
    final updatedCart = List<CartModel>.from(state.cartItems)
      ..add(CartModel.fromProduct(product, size: selectedSize ?? ''));
    emit(CartState(cartItems: updatedCart));
  }

  void removeFromCart(int productId) {
    final updatedCart = state.cartItems.where((item) => item.product.id != productId).toList();
    emit(CartState(cartItems: updatedCart));
  }

  void increaseQuantity(int productId) {
    final updatedCart = List<CartModel>.from(state.cartItems);
    final index = updatedCart.indexWhere((item) => item.product.id == productId);
    if (index != -1) {
      final updatedItem = updatedCart[index].copyWith(
        quantity: updatedCart[index].quantity + 1,
      );
      updatedCart[index] = _applyDiscount(updatedItem); // 👈 apply discount here
      emit(CartState(cartItems: updatedCart));
    }
  }

  void decreaseQuantity(int productId) {
    final updatedCart = List<CartModel>.from(state.cartItems);
    final index = updatedCart.indexWhere((item) => item.product.id == productId);
    if (index != -1) {
      final currentQty = updatedCart[index].quantity;
      if (currentQty > 1) {
        final updatedItem = updatedCart[index].copyWith(
          quantity: currentQty - 1,
        );
        updatedCart[index] = _applyDiscount(updatedItem); // 👈 apply discount here
        emit(CartState(cartItems: updatedCart));
      } else {
        updatedCart.removeAt(index);
        emit(CartState(cartItems: updatedCart));
      }
    }
  }

  void clearCart() {
    emit(CartState(cartItems: []));
  }

  void updateItemSize(int productId, String newSize) {
    final updatedCart = List<CartModel>.from(state.cartItems);
    final index = updatedCart.indexWhere((item) => item.product.id == productId);
    if (index != -1) {
      final updatedItem = updatedCart[index].copyWith(
        selectedSize: newSize,
      );
      updatedCart[index] = updatedItem;
      emit(CartState(cartItems: updatedCart));
    }
  }

  /// 🔥 New private method to apply discount logic
  CartModel _applyDiscount(CartModel item) {
    double discount = 0.0;

    // if quantity is a multiple of 12
    if (item.quantity % 12 == 0) {
      discount = 0.10; // 10% discount
    }

    double discountedPrice = item.product.price;
    if (discount > 0) {
      discountedPrice = item.product.price - (item.product.price * discount);
    }
    return item.copyWith(
      product: Product(
        id: item.product.id,
        name: item.product.name,
        price: discountedPrice,
        salePrice: item.product.salePrice,
        stockStatus: item.product.stockStatus,
        categories: item.product.categories,
        images: item.product.images,
        description: item.product.description,
        availableSizes: item.product.availableSizes,
      ),
    );
  }
}
