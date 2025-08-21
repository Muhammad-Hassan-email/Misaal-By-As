import 'package:dio/dio.dart';
import 'dart:async';

class CurrencyRepository {
  final Dio _dio = Dio();
  final String _apiKey = 'f75UYGHCyLOrHtVOqYtZce70Ft7MaI9b';

  final Map<String, Map<String, double>> _cache = {}; // base -> rates

  Future<Map<String, double>> fetchExchangeRates(String base) async {
    if (_cache.containsKey(base)) {
      print('🔁 Returning cached rates for $base');
      return _cache[base]!;
    }

    print('🌐 Fetching exchange rates from API for base: $base');

    final url = 'https://api.apilayer.com/exchangerates_data/latest?base=$base';

    try {
      final response = await _dio.get(
        url,
        options: Options(
          headers: {
            'apikey': _apiKey,
          },
        ),
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data;
        final ratesData = data['rates'];

        if (ratesData != null && ratesData is Map<String, dynamic>) {
          final rates = ratesData.map((key, value) => MapEntry(key, (value as num).toDouble()));
          _cache[base] = rates; // Cache it
          return rates;
        } else {
          throw Exception('Rates data is missing or invalid');
        }
      } else {
        throw Exception('Failed to fetch currency rates');
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 429) {
        print('⚠️ API rate limit reached. Please slow down requests.');
        throw Exception('API rate limit exceeded. Try again later.');
      } else {
        throw Exception('Network error: ${e.message}');
      }
    }
  }
}

