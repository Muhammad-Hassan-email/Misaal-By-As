// lib/data/providers/category_provider.dart
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:misaalbyas/data/model/menu_model.dart';

class CategoryProvider {
  final Dio dio;

  CategoryProvider(this.dio);

  Future<List<MenuItemModel>> fetchCategories() async {
    const consumerKey = 'ck_49a59e1f2d562a7b4e2d008653618746b053db8d';
    const consumerSecret = 'cs_0153085b3d0bf4d609c3d02709a28363992782b2';
    final auth = 'Basic ${base64Encode(utf8.encode('$consumerKey:$consumerSecret'))}';

    final response = await dio.get(
      'https://misaalbyas.com//wp-json/wc/v3/products/categories?per_page=100&consumer_key=ck_49a59e1f2d562a7b4e2d008653618746b053db8d&consumer_secret=cs_0153085b3d0bf4d609c3d02709a28363992782b2',
      options: Options(headers: {
        'Authorization': auth,
        'Accept': 'application/json',
      }),
    );

    final List data = response.data;
    return data.map((json) => MenuItemModel.fromJson(json)).toList();
  }
}
