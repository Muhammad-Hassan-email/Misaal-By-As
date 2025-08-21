import 'package:flutter/material.dart';
import 'package:riverpod/riverpod.dart';

final bottomNavProvider = StateNotifierProvider<BottomNavNotifier, int>(
  (ref) => BottomNavNotifier(),
);

class BottomNavNotifier extends StateNotifier<int> {
  BottomNavNotifier() : super(0);

  void setIndex(int index, BuildContext context) {
    if (state == index) return; // Prevent duplicate navigation

    state = index; // Update the selected tab

  
    // Navigate based on the index
    switch (index) {
      case 0:
        Navigator.pushNamedAndRemoveUntil(context, '/homePage', (route) => false);
        break;
      case 1:
        Navigator.pushNamedAndRemoveUntil(context, '/Notification', (route) => false);
        break;
      case 2:
        Navigator.pushNamedAndRemoveUntil(context, '/wishlistscreen', (route) => false);
        break;
      
      // case 3:
      //   Navigator.pushNamedAndRemoveUntil(context, '/Notification', (route) => false);
      //   break;
      
      case 3:
        Navigator.pushNamedAndRemoveUntil(context, '/accounts', (route) => false);
        break;
      // // case 2:
      // //   //if (isLoggedIn) {
      // //     Navigator.pushNamedAndRemoveUntil(context, '/profile', (route) => false);
      // //   } 
      // //   else {
      // //     Navigator.pushNamedAndRemoveUntil(context, '/loginscreen', (route) => false);
      // //   }
      // break;
    }
  }
  void resetIndex(int index) {
    state = index;
  }
}