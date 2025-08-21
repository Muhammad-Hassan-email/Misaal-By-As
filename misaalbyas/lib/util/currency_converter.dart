// lib/utils/currency_converter.dart
import 'package:misaalbyas/data/model/product_model.dart';
import 'package:misaalbyas/data/repository/currency_repository.dart'; // Make sure this path is correct

class CurrencyConverter {
  final CurrencyRepository _currencyRepository;

  CurrencyConverter(this._currencyRepository);

    Future<List<Product>> convertProductPrices(
      List<Product> products, String targetCurrency) async {
    if (products.isEmpty) return [];

    const String baseCurrency = 'PKR';

    if (baseCurrency == targetCurrency) {
      return products;
    }

    try {
      final exchangeRates = await _currencyRepository.fetchExchangeRates(baseCurrency);
      if (!exchangeRates.containsKey(targetCurrency)) {
        print('Error: Exchange rate for $targetCurrency not found.');
        return products;
      }

      final double rate = exchangeRates[targetCurrency]!;

      return products.map((product) {
        return Product(
          id: product.id,
          name: product.name,
          price: product.price * rate,
          salePrice: null,
          stockStatus: product.stockStatus,
          categories: product.categories,
          images: product.images,
          description: product.description,
          availableSizes: product.availableSizes,
        );
      }).toList();
    } catch (e) {
      print('Error converting currency: $e');
      return products;
    }
  }

}            