import 'package:misaalbyas/data/model/product_image.dart';

class LineItem {
  final String productName;
  final int productId;
  final int quantity;
  final List<ProductImage> images;
  final double total;

  LineItem({required this.productName ,required this.productId, required this.quantity, required this.images ,required this.total});

  factory LineItem.fromJson(Map<String, dynamic> json) {
    return LineItem(
      productName: json['name']?? 'unknown',
      productId: json['product_id'] ?? 0,
      quantity: json['quantity'] ?? 0,
      images: (json['images'] ?? []).map<ProductImage>((i) => ProductImage.fromJson(i)).toList(),
      total: double.tryParse(json['total'].toString()) ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productName' : productName,
      'product_id': productId,
      'quantity': quantity,
      'images': images.map((i) => i.toJson()).toList(),
      'total' : total,
    };
  }
}
