import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:misaalbyas/logic/authentication/authentication_cubit.dart';
import 'package:misaalbyas/logic/authentication/authentication_state.dart';
import 'package:misaalbyas/logic/navigation/navigation_cubit.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BottomNavigationWidget extends ConsumerWidget {
  const BottomNavigationWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedIndex = ref.watch(bottomNavProvider);
    final screenWidth = MediaQuery.of(context).size.width;

    // Responsive values
    final isSmallScreen = screenWidth < 360;
    final iconSize = isSmallScreen ? 18.0 : 24.0;
    final fontSize = isSmallScreen ? 10.0 : 12.0;
    final avatarRadius = isSmallScreen ? 9.0 : 12.0;
    final containerPadding = EdgeInsets.symmetric(
      horizontal: isSmallScreen ? 6 : 8,
      vertical: isSmallScreen ? 2 : 4,
    );

    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        User? user;
        if (state is AuthAuthenticated) {
          user = state.user;
        }

        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.white,
                blurRadius: 10,
              )
            ],
          ),
          child: ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(30),
              topRight: Radius.circular(30),
            ),
            child: BottomNavigationBar(
              backgroundColor: Colors.white,
              selectedItemColor: Colors.black,
              unselectedItemColor: Colors.grey,
              showUnselectedLabels: false,
              currentIndex: selectedIndex,
              type: BottomNavigationBarType.fixed,
              elevation: 0,
              selectedIconTheme: IconThemeData(
                size: iconSize,
              ),
              unselectedIconTheme: IconThemeData(
                size: iconSize,
              ),
              selectedLabelStyle: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: fontSize,
              ),
              onTap: (index) {
                ref.read(bottomNavProvider.notifier).setIndex(index, context);
              },
              items: [
                _navItem(
                  selectedIndex,
                  0,
                  Icons.home,
                  "Home",
                  iconSize,
                  fontSize,
                  containerPadding,
                ),
                _navItem(
                  selectedIndex,
                  1,
                  Icons.notifications,
                  "Notifications",
                  iconSize,
                  fontSize - 2,
                  containerPadding,
                ),
                _navItem(
                  selectedIndex,
                  2,
                  Icons.favorite,
                  "Favorites",
                  iconSize,
                  fontSize,
                  containerPadding,
                ),
                BottomNavigationBarItem(
                  icon: Container(
                    padding: containerPadding,
                    decoration: BoxDecoration(
                      color: selectedIndex == 4 ? Colors.black : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        user != null && user.photoURL != null
                            ? CircleAvatar(
                                backgroundImage: NetworkImage(user.photoURL!),
                                radius: avatarRadius,
                              )
                            : Icon(Icons.account_circle, size: iconSize),
                        if (selectedIndex == 4)
                          Padding(
                            padding: const EdgeInsets.only(left: 4),
                            child: Text(
                              "Profile",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: fontSize,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  label: "",
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  BottomNavigationBarItem _navItem(
    int selectedIndex,
    int index,
    IconData icon,
    String label,
    double iconSize,
    double fontSize,
    EdgeInsets padding,
  ) {
    final isSelected = selectedIndex == index;

    return BottomNavigationBarItem(
      icon: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: isSelected ? Colors.black : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: iconSize,
              color: isSelected ? Colors.white : Colors.grey,
            ),
            if (isSelected)
              const SizedBox(width: 4),
            if (isSelected)
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: fontSize,
                  ),
                ),
              ),
          ],
        ),
      ),
      label: "",
    );
  }
}