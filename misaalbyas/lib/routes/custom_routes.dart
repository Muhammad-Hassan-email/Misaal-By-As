import 'package:flutter/material.dart';
import 'package:misaalbyas/data/model/cart_model.dart';
import 'package:misaalbyas/data/model/product_model.dart';
import 'package:misaalbyas/routes/routes_name.dart';
import 'package:misaalbyas/views/account/accounts.dart';
import 'package:misaalbyas/views/authentication/signup/welcome_screen.dart';
import 'package:misaalbyas/views/cart/cart.dart';
import 'package:misaalbyas/views/home/home_page.dart';
import 'package:misaalbyas/views/invoice/invoicescreen.dart';
import 'package:misaalbyas/views/notificationscreen/notification_screen.dart';
import 'package:misaalbyas/views/order/order_history.dart';
import 'package:misaalbyas/views/order/orderdetailscreen.dart';
import 'package:misaalbyas/views/product_detail_screen.dart';
import 'package:misaalbyas/views/summaryscreen/summary.dart';
import 'package:misaalbyas/views/thanku/thankyou.dart';
import 'package:misaalbyas/views/wishlist/wishlistscreen.dart';

class CustomRoutes {
  static Route<dynamic> allRoutes(RouteSettings setting) {
    switch (setting.name) {
      // case "/": // Add default root route
      //   return MaterialPageRoute(builder: (_) => const SplashScreen());
      case '/':
        return MaterialPageRoute(builder: (_) =>  WelcomeScreen());
      
      case homePage:
        return MaterialPageRoute(builder: (_) => HomePage());
      
      case detailscreen:
        final product = setting.arguments as Product;
        return MaterialPageRoute(
          builder: (_) => ProductDetailScreen(product: product),
        );

      case cartscreen:
        return MaterialPageRoute(builder: (_) => CartScreen());

      case wishlistscreen:
        return MaterialPageRoute(builder: (_) => WishlistScreen());

      case summary:
        //final cartItems = setting.arguments as List<CartModel>;
        return MaterialPageRoute(builder: (_) => SummaryScreen(cartItems: []));

      case invoicescreen:
        final cartItems = setting.arguments as List<CartModel>;
        return MaterialPageRoute(builder: (_) => InvoiceScreen(cartItems: cartItems));

      case notificationscreen:
        //final cartItems = setting.arguments as List<CartModel>;
        return MaterialPageRoute(
          builder: (_) => NotificationScreen(),
        );

      case accounts:
        return MaterialPageRoute(builder: (_) => AccountsScreen());

      case orderscreen:
        return MaterialPageRoute(builder: (_) => OrderHistoryScreen());

      case orderdetialscreen:
        return MaterialPageRoute(builder: (_) => OrderDetailScreen());

      case thanku:
        return MaterialPageRoute(builder: (_) => ThankYouScreen());

  //     case 'categoryscreen':
  //       final args = setting.arguments;
  //       if (args is MenuItemModel) {
  //         return MaterialPageRoute(
  //           builder: (_) => CategoryScreen(
              
  //           ),
  //         );
  //       } else {
  //         return MaterialPageRoute(
  //           builder: (_) => const Scaffold(
  //       body: Center(child: Text("❌ Invalid or missing category")),
  //     ),
  //   );
  // }

  


      default:
        throw Exception('Route not found: ${setting.name}');
    }
  }
}
