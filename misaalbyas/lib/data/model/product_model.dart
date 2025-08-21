import 'package:misaalbyas/data/model/category_model.dart';
import 'package:misaalbyas/data/model/product_image.dart';

class Product {
  final int id;
  final String name;
  final double price;
  final double? salePrice;
  final String stockStatus; // renamed from manage_stock
  final List<Category> categories;
  final List<ProductImage> images;
  final String description;
  final List<String> availableSizes;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.salePrice,
    required this.stockStatus,
    required this.categories,
    required this.images,
    required this.description,
    required this.availableSizes,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
  List<String> sizes = [];

  if (json['attributes'] != null && json['attributes'] is List) {
    for (var attr in json['attributes']) {
      if (attr is Map<String, dynamic> &&
          attr['name'] == 'Size' &&
          attr['options'] is List) {
        // Ensure each option is a String before adding
        sizes = (attr['options'] as List)
            .whereType<String>()
            .map((e) => e)
            .toList();
        break;
      }
    }
  }


    return Product(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      price: double.tryParse(json['price'].toString()) ?? 0.0,
      salePrice: json['sale_price'] != null && json['sale_price'].toString().isNotEmpty
          ? double.tryParse(json['sale_price'].toString())
          : null,
      stockStatus: json['stock_status'] ?? 'outofstock',
      categories: (json['categories'] ?? []).map<Category>((c) => Category.fromJson(c)).toList(),
      images: (json['images'] ?? []).map<ProductImage>((i) => ProductImage.fromJson(i)).toList(),
      description: _cleanDescription(json['short_description'] ?? ''),
      availableSizes: sizes,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'sale_price': salePrice,
      'stock_status': stockStatus,
      'categories': categories.map((c) => c.toJson()).toList(),
      'images': images.map((i) => i.toJson()).toList(),
      'short_description': description,
      'attributes': [
        {
          'name': 'Size',
          'options': availableSizes,
        }
      ],
    };
  }

  static String _cleanDescription(String raw) {
    String withoutShortcodes = raw.replaceAll(RegExp(r'\[.*?\]'), '');
    String plainText = withoutShortcodes.replaceAll(RegExp(r'<[^>]*>'), ' ');
    return plainText.replaceAll(RegExp(r'\s+'), ' ').trim();
  }
}
