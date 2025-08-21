import 'package:misaalbyas/apifiles/api.dart';
import 'package:misaalbyas/data/model/product_model.dart';

class ProductRepository {
  final WordPressApi api;

  ProductRepository({required this.api});

  Future<List<Product>> getProducts({int page = 1}) async {
    try {
      return await api.fetchProducts(page: page);
    } catch (e) {
      throw Exception('Failed to load products: $e');
    }
  }

  // ✅ Add this method:
  Future<List<Product>> getProductsByCategory(int categoryId) async {
  try {
    return await api.fetchProductsByCategory(categoryId); // ✅ Correct call
  } catch (e) {
    throw Exception('Failed to load category products: $e');
  }
}
Future<List<Product>> getProductsByCategories(List<int> ids) async {
  return await api.fetchProductsByCategories(ids);
}


}
