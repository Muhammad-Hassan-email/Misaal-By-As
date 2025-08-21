// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:misaalbyas/data/model/menu_model.dart';
// import '../../data/repository/menu_repository.dart';

// abstract class MenuState {}

// class MenuInitial extends MenuState {}
// class MenuLoading extends MenuState {}
// class MenuLoaded extends MenuState {
//   final List<MenuItem> menu;
//   MenuLoaded(this.menu);
// }
// class MenuError extends MenuState {
//   final String message;
//   MenuError(this.message);
// }

// class MenuCubit extends Cubit<MenuState> {
//   final MenuRepository repository;

//   MenuCubit(this.repository) : super(MenuInitial());

//   Future<void> loadMenu() async {
//     emit(MenuLoading());
//     try {
//       final menu = await repository.getMenu();
//       emit(MenuLoaded(menu));
//     } catch (e) {
//       emit(MenuError(e.toString()));
//     }
//   }
// }
