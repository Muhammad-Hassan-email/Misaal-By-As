// // lib/util/menu_navigation_helper.dart

// import 'package:flutter/material.dart';
// import 'package:misaalbyas/data/model/menu_model.dart';
// import 'package:misaalbyas/routes/routes_name.dart';

// class MenuNavigationHelper {
//   static void navigate(BuildContext context, MenuItemModel item) {
//     final title = item.title.toLowerCase().trim();
//     final url = item.url.toLowerCase();

//     switch (title) {
//       case 'home':
//         Navigator.pushNamed(context, homePage);
//         break;
//       case 'products':
//         Navigator.pushNamed(context, categoryscreen);
//         break;
//       case 'wishlist':
//         Navigator.pushNamed(context, wishlistscreen);
//         break;
//       case 'cart':
//         Navigator.pushNamed(context, cartscreen);
//         break;
//       case 'orders':
//         Navigator.pushNamed(context, orderscreen);
//         break;
//       case 'account':
//       case 'profile':
//         Navigator.pushNamed(context, accounts);
//         break;
//       case 'notifications':
//         Navigator.pushNamed(context, notificationscreen);
//         break;
//       case 'thank you':
//         Navigator.pushNamed(context, thanku);
//         break;
//       default:
//         // Fallback using URL matching
//         if (url.contains('/products')) {
//           Navigator.pushNamed(context, categoryscreen);
//         } else if (url.contains('/wishlist')) {
//           Navigator.pushNamed(context, wishlistscreen);
//         } else if (url.contains('/cart')) {
//           Navigator.pushNamed(context, cartscreen);
//         } else if (url.contains('/order')) {
//           Navigator.pushNamed(context, orderscreen);
//         } else {
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(content: Text("No screen found for '${item.title}'")),
//           );
//         }
//     }
//   }
// }
