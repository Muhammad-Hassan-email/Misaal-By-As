
import 'package:misaalbyas/line_item.dart';

class OrderModel {
  final int id; // WooCommerce sends this as int
  final String status;
  final String total;
  final List<LineItem> lineItems;

  OrderModel({
    required this.id,
    required this.status,
    required this.total,
    required this.lineItems, required productName,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
  final lineItemsJson = json['line_items'] as List<dynamic>? ?? [];
  print('LINE ITEMS RAW JSON: $lineItemsJson');

  return OrderModel(
    id: json['id'] ?? 0,
    productName: json['name'] ?? "unknown",
    status: json['status'] ?? 'pending',
    total: json['total'] ?? "0.0",
    lineItems: lineItemsJson.map((e) => LineItem.fromJson(e)).toList(),
  );
}


  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'status': status,
      'total': total,
      'line_items': lineItems.map((e) => e.toJson()).toList(),
    };
  }
}
