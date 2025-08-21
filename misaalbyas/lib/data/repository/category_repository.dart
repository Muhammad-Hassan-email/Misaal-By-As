import 'package:misaalbyas/data/model/menu_model.dart';
import 'package:misaalbyas/data/providers/category_provider.dart';

class CategoryRepository {
  final CategoryProvider provider;

  CategoryRepository(this.provider);

  Future<List<MenuItemModel>> getCategories() {
    return provider.fetchCategories();
  }
}
