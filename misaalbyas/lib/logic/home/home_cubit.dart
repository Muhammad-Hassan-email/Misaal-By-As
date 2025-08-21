// ✅ Updated ProductCubit to support both all and category-specific product loading
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:misaalbyas/data/model/menu_model.dart';
import 'package:misaalbyas/data/model/product_model.dart';
import 'package:misaalbyas/data/repository/home_repository.dart';
import 'package:misaalbyas/logic/home/home_state.dart';

class ProductCubit extends Cubit<ProductState> {
  final ProductRepository repository;
  final List<Product> _allProducts = [];
  int _currentPage = 1;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  DateTime? _lastLoadTime;
  static const Duration _cacheDuration = Duration(hours: 24);

  ProductCubit(this.repository) : super(ProductInitial());

  Future<void> loadInitialProducts() async {
    if (_allProducts.isNotEmpty && _lastLoadTime != null) {
      final timeSinceLastLoad = DateTime.now().difference(_lastLoadTime!);
      if (timeSinceLastLoad < _cacheDuration) {
        emit(ProductLoaded(List.from(_allProducts)));
        return;
      }
    }

    if (_allProducts.isEmpty) {
      emit(ProductLoading());
    }

    _currentPage = 1;
    _hasMore = true;

    try {
      final products = await repository.getProducts(page: _currentPage);
      _allProducts.clear();
      _allProducts.addAll(products);
      _lastLoadTime = DateTime.now();

      if (products.isEmpty) _hasMore = false;

      emit(ProductLoaded(List.from(_allProducts)));
    } catch (e) {
      if (_allProducts.isEmpty) {
        emit(HomeError(e.toString()));
      }
    }
  }

  Future<void> loadMoreProducts() async {
    if (_isLoadingMore || !_hasMore) return;

    _isLoadingMore = true;
    _currentPage++;

    try {
      final products = await repository.getProducts(page: _currentPage);
      if (products.isEmpty) {
        _hasMore = false;
      } else {
        _allProducts.addAll(products);
        emit(ProductLoaded(List.from(_allProducts)));
      }
    } catch (_) {
      _hasMore = false;
    } finally {
      _isLoadingMore = false;
    }
  }

  Future<void> forceRefresh() async {
    _lastLoadTime = null;
    await loadInitialProducts();
  }

  // ✅ New method to load products by category
//   Future<void> loadProductsByCategory(int categoryId) async {
//   emit(ProductLoading());
//   try {
//     final products = await repository.getProductsByCategory(categoryId); // ✅ Now filtered
//     emit(ProductLoaded(products));
//   } catch (e) {
//     emit(HomeError(e.toString()));
//   }
// }

void loadProductsByCategoryIds(List<int> categoryIds, {required MenuItemModel category}) async {
  emit(ProductLoading());
  try {
    final products = await repository.getProductsByCategories(categoryIds);
    emit(ProductLoaded(products));
  } catch (e) {
    emit(HomeError('Failed to load products by categories'));
  }
}


}
