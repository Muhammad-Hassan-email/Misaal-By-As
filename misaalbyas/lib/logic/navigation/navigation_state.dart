// import 'package:equatable/equatable.dart';

class NavigationState {
  final int selectedIndex;

  const NavigationState({required this.selectedIndex});

  List<Object?> get props => [selectedIndex];
}
