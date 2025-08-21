class MenuItemModel {
  final int id;
  final String title;
  final String url;
  final int parent;
  final int order;
  final String type;
  final String object;
  final int objectId; // ← This is the WooCommerce category ID

  MenuItemModel({
    required this.id,
    required this.title,
    required this.url,
    required this.parent,
    required this.order,
    required this.type,
    required this.object,
    required this.objectId,
  });

  factory MenuItemModel.fromJson(Map<String, dynamic> json) {
    return MenuItemModel(
      id: json['id'],
      title: json['title'],
      url: json['url'],
      parent: int.parse(json['parent']),
      order: json['order'],
      type: json['type'],
      object: json['object'],
      objectId: int.parse(json['object_id']),
    );
  }
}
