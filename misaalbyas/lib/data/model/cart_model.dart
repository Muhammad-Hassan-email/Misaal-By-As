import 'package:misaalbyas/data/model/product_model.dart';

class CartModel {
  final Product product;
  final int quantity;
  final String selectedSize;

  CartModel({
    required this.product,
    required this.quantity,
    required this.selectedSize,
  });

  /// Factory constructor from Product
  factory CartModel.fromProduct(Product product, {int quantity = 1, String size = ''}) {
    return CartModel(
      product: product,
      quantity: quantity,
      selectedSize: size.isNotEmpty ? size : (product.availableSizes.isNotEmpty ? product.availableSizes.first : ''),
    );
  }

  /// Total as computed field
  String get total => (product.price * quantity).toStringAsFixed(2);

  /// Discounted price as computed field
  double get discountedPrice => product.salePrice ?? product.price;

  /// JSON serialization
  Map<String, dynamic> toJson() {
    return {
      'product': product.toJson(),
      'quantity': quantity,
      'selectedSize': selectedSize,
    };
  }

  /// JSON deserialization
  factory CartModel.fromJson(Map<String, dynamic> json) {
    return CartModel(
      product: Product.fromJson(json['product']),
      quantity: json['quantity'],
      selectedSize: json['selectedSize'] ?? '',
    );
  }

  /// Optional: copyWith method
  CartModel copyWith({
    Product? product,
    int? quantity,
    String? selectedSize,
  }) {
    return CartModel(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
      selectedSize: selectedSize ?? this.selectedSize,
    );
  }
}
