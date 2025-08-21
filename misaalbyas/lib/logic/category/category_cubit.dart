import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:misaalbyas/data/model/menu_model.dart';
import 'package:misaalbyas/data/repository/category_repository.dart';

part 'category_state.dart';

class CategoryCubit extends Cubit<CategoryState> {
  final CategoryRepository repository;

  CategoryCubit(this.repository) : super(CategoryInitial());

  Future<void> loadCategories() async {
    emit(CategoryLoading());
    try {
      final categories = await repository.getCategories();
      emit(CategoryLoaded(categories.cast<MenuItemModel>()));
    } catch (e) {
      emit(CategoryError(e.toString()));
    }
  }

  void loadProducts(int id) {}
}
