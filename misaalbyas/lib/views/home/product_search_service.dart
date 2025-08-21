import 'dart:async';
import 'package:misaalbyas/data/model/product_model.dart';

class ProductSearchService {
  final List<Product> allProducts;
  Timer? _debounce;
  final Duration debounceDuration;

  double minPrice = 0;
  double maxPrice = 10000;

  ProductSearchService({
    required List<Product> allProducts,
    this.debounceDuration = const Duration(milliseconds: 300),
  }) : allProducts = List.from(allProducts); // create mutable copy

  /// Normalize text for consistent comparison
  String _normalize(String text) {
    return text.toLowerCase().trim();
  }

  /// Filter products based on search query and price range
  List<Product> search(String query) {
    final normalizedQuery = _normalize(query);
    return allProducts.where((product) {
      final name = _normalize(product.name);
      final categoryWords = product.categories
          .expand((c) => _normalize(c.name).split(' '))
          .toSet();
      final price = product.price;

      final matchesQuery = normalizedQuery.isEmpty ||
          name.contains(normalizedQuery) ||
          categoryWords.any((word) => word.contains(normalizedQuery));

      final matchesPrice = price >= minPrice && price <= maxPrice;

      return matchesQuery && matchesPrice;
    }).toList();
  }

  /// Debounced search with callback
  void searchWithDebounce({
    required String query,
    required void Function(List<Product>) onResult,
  }) {
    _debounce?.cancel();
    _debounce = Timer(debounceDuration, () {
      final results = search(query);
      onResult(results);
    });
  }

  /// Update price range for filtering
  void setPriceRange(double min, double max) {
    minPrice = min;
    maxPrice = max;
  }

  /// Update the list of products if needed
  void updateProductList(List<Product> products) {
    allProducts
      ..clear()
      ..addAll(products);
  }

  /// Cancel any ongoing search debounce
  void cancelSearch() {
    _debounce?.cancel();
  }

  /// Dispose the debounce timer when no longer needed
  void dispose() {
    _debounce?.cancel();
  }
}
