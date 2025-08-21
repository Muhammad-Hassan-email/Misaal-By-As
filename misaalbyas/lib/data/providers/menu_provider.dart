import 'package:dio/dio.dart';
import 'package:misaalbyas/data/model/menu_model.dart';

class MenuProvider {
  static final instance = MenuProvider._(Dio());
  final Dio dio;

  MenuProvider._(this.dio);

  Future<List<MenuItemModel>> fetchMenuItems() async {
    final response = await dio.get(
      'https://misaalbyas.com/wp-json/custom/v1/menus/primary-menu',
      options: Options(headers: {'Accept': 'application/json'}),
    );

    final List data = response.data;
    return data.map((json) => MenuItemModel.fromJson(json)).toList();
  }
}
