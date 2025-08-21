import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:misaalbyas/data/model/product_model.dart';

class WordPressApi {
  static WordPressApi? _instance;
  static WordPressApi get instance => _instance ??= WordPressApi._internal();
  
  final Dio dio;
  
  // Request queue to prevent multiple simultaneous requests
  Future<List<Product>>? _currentProductRequest;

  WordPressApi._internal()
      : dio = Dio(BaseOptions(
          baseUrl: 'https://misaalbyas.com/wp-json/wc/v3/',
          headers: {
            'Authorization': 'Basic ${base64Encode(utf8.encode(
                'ck_49a59e1f2d562a7b4e2d008653618746b053db8d:cs_0153085b3d0bf4d609c3d02709a28363992782b2'))}',
            'Content-Type': 'application/json',
            'Accept': 'application/json',
            'User-Agent': 'MisaalByas-App/1.0',
          },
          receiveTimeout: const Duration(seconds: 30),
          sendTimeout: const Duration(seconds: 30),
        )) {
    // Add logging interceptor
    dio.interceptors.add(LogInterceptor(
      request: true,
      requestHeader: true,
      requestBody: false, // Disable request body logging to reduce noise
      responseHeader: true,
      responseBody: false, // Disable response body logging to reduce noise
      error: true,
    ));
  }

  Future<List<Product>> fetchProducts({int page = 1, int perPage = 100}) async {
    // If there's already a request in progress, wait for it
    if (_currentProductRequest != null) {
      print("Product request already in progress, waiting for completion...");
      return await _currentProductRequest!;
    }

    // Create new request directly without API coordinator
    _currentProductRequest = _fetchProductsInternal(page: page, perPage: perPage);
    try {
      final result = await _currentProductRequest!;
      return result;
    } finally {
      _currentProductRequest = null;
    }
  }

  Future<List<Product>> _fetchProductsInternal({int page = 1, int perPage = 100}) async {
    try {
      print('Fetching products - Page: $page, Per Page: $perPage');
      
      final response = await dio.get(
        'products',
        queryParameters: {
          'page': page,
          'per_page': perPage,
        },
        options: Options(
          validateStatus: (status) {
            // Accept all status codes except 429 (rate limit)
            return status != null && status != 429 && status < 500;
          },
        ),
      );

      print('Response status code: ${response.statusCode}');

      if (response.statusCode == 200) {
        if (response.data is List) {
          final products = (response.data as List)
              .map((item) => Product.fromJson(item))
              .toList();
          print('Successfully fetched ${products.length} products');
          return products;
        } else {
          print('Invalid response format: ${response.data}');
          throw Exception('Invalid response format: expected a list of products');
        }
      } else if (response.statusCode == 429) {
        print('Rate limit hit (429) for products, retrying after delay...');
        await Future.delayed(const Duration(seconds: 10));
        throw Exception('Rate limit exceeded. Please try again later.');
      } else {
        print('Failed to load products: ${response.statusCode} - ${response.statusMessage}');
        throw Exception('Failed to load products: ${response.statusCode} - ${response.statusMessage}');
      }
    } on DioException catch (e) {
      print('DioException: ${e.message}');
      print('Error type: ${e.type}');
      
      if (e.response?.statusCode == 429) {
        print('Rate limit error (429) for products, waiting before retry...');
        await Future.delayed(const Duration(seconds: 15));
        throw Exception('Rate limit exceeded. Please try again later.');
      } else if (e.response?.statusCode == 401) {
        throw Exception('Authentication failed. Please check your API credentials.');
      } else if (e.type == DioExceptionType.connectionTimeout) {
        throw Exception('Connection timeout. Please check your internet connection.');
      } else {
        throw Exception('Error fetching products: ${e.message}');
      }
    } catch (e) {
      print('Unexpected error: $e');
      throw Exception('Unexpected error: $e');
    }
  }

  Future<List<Product>> fetchProductsByCategory(int categoryId, {int perPage = 100}) async {
  try {
    print('Fetching products for category: $categoryId');
    
    final response = await dio.get(
      'products',
      queryParameters: {
        'category': categoryId,
        'per_page': perPage,
      },
    );

    if (response.statusCode == 200 && response.data is List) {
      final products = (response.data as List)
          .map((item) => Product.fromJson(item))
          .toList();
      print('Fetched ${products.length} products for category $categoryId');
      return products;
    } else {
      throw Exception('Failed to load category products: ${response.statusCode}');
    }
  } catch (e) {
    print('Error fetching category products: $e');
    throw Exception('Error fetching category products: $e');
  }
}

Future<List<Product>> fetchProductsByCategories(List<int> ids) async {
  final response = await dio.get(
    'products',
    queryParameters: {
      'category': ids.join(','),
      'per_page': 20,
    },
  );
  final List data = response.data;
  return data.map((item) => Product.fromJson(item)).toList();
}


}
