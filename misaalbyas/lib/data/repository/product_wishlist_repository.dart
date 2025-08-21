import 'package:misaalbyas/data/model/product_model.dart';
import 'package:misaalbyas/data/providers/product_provider_wishlist.dart';

class ProductRepository {
  final ProductProvider _provider = ProductProvider();

  Future<Product> fetchProductById(int id) => _provider.getProductById(id);
}
