import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:misaalbyas/DTO/OrderHistoryDTO/FetchOrders/fetchorder_cubit.dart';
import 'package:misaalbyas/DTO/OrderHistoryDTO/FetchOrders/fetchorder_provider.dart';
import 'package:misaalbyas/DTO/OrderHistoryDTO/FetchOrders/fetchorder_repository.dart';
import 'package:misaalbyas/apifiles/api.dart';
import 'package:misaalbyas/data/providers/category_provider.dart';
import 'package:misaalbyas/data/providers/navigation_provider.dart';
import 'package:misaalbyas/data/providers/orders_provider.dart';
import 'package:misaalbyas/data/repository/authentication_repository.dart';
import 'package:misaalbyas/data/repository/category_repository.dart';
import 'package:misaalbyas/data/repository/currency_repository.dart';
import 'package:misaalbyas/data/repository/home_repository.dart';
import 'package:misaalbyas/data/repository/navigation_provider.dart';
import 'package:misaalbyas/data/repository/order_repository.dart';
import 'package:misaalbyas/logic/authentication/authentication_cubit.dart';
import 'package:misaalbyas/logic/authentication/authentication_state.dart';
import 'package:misaalbyas/logic/cart/cart_cubit.dart';
import 'package:misaalbyas/logic/category/category_cubit.dart';
import 'package:misaalbyas/logic/currency.dart';
import 'package:misaalbyas/logic/home/home_cubit.dart';
import 'package:misaalbyas/logic/order/orders_cubit.dart';
import 'package:misaalbyas/logic/whishlist/whishlistcubit.dart';
import 'package:misaalbyas/routes/custom_routes.dart';
import 'package:misaalbyas/views/account/accounts.dart';
import 'package:misaalbyas/views/authentication/signup/welcome_screen.dart';
import 'package:misaalbyas/views/cart/cart.dart';
import 'package:misaalbyas/views/home/home_page.dart';
import 'package:misaalbyas/views/home/notification.dart';
import 'package:misaalbyas/views/order/order_history.dart';
import 'package:misaalbyas/views/order/orderdetailscreen.dart';
import 'package:misaalbyas/views/wishlist/wishlistscreen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  await PushNotificationService().initialize();

  Dio dio = Dio(); // If needed for API calls

  runApp(ProviderScope(child: MyApp(dio: dio)));
}

class MyApp extends StatelessWidget {
  final Dio dio;
  const MyApp({super.key, required this.dio});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        // Base navigation provider
        RepositoryProvider(create: (_) => NavigationProvider()),

        // Navigation repository that uses the provider above
        RepositoryProvider(
          create: (context) =>
              NavigationRepository(context.read<NavigationProvider>()),
        ),

        // WordPress API instance
        RepositoryProvider(create: (_) => WordPressApi.instance),

        // Firebase Auth wrapper
        RepositoryProvider(
            create: (_) => AuthRepository(FirebaseAuth.instance)),

        // For placing orders
        RepositoryProvider(create: (_) => OrderPlaceProvider()),

        // Home repository to fetch products from WordPress
        RepositoryProvider(
          create: (context) =>
              ProductRepository(api: context.read<WordPressApi>()),
        ),

        //Order placing repo using the provider
        RepositoryProvider(
          create: (context) =>
              OrderPlaceRepository(context.read<OrderPlaceProvider>()),
        ),

        // Currency repository
        RepositoryProvider(create: (_) => CurrencyRepository()),

        //✅ NEW: Fetch Orders API Provider (or use Dio directly if this is not needed)
        RepositoryProvider(create: (_) => OrderFetchProvider()),

        // // ✅ NEW: Fetch Order Repository
        RepositoryProvider(
          create: (context) =>
              OrderFetchRepository(context.read<OrderFetchProvider>()),
        ),
      ],
      child: Builder(
        builder: (context) {
          return MultiBlocProvider(
            providers: [
              BlocProvider<AuthCubit>(
                create: (context) =>
                    AuthCubit(context.read<AuthRepository>()),
              ),

              BlocProvider<CategoryCubit>(
                create: (context) => CategoryCubit(
                  CategoryRepository(context.read<WordPressApi>() as CategoryProvider),
                ),
              ),

              BlocProvider(create: (_) => WishlistCubit()),

              BlocProvider<ProductCubit>(
                create: (context) =>
                    ProductCubit(context.read<ProductRepository>()),
              ),

              BlocProvider(create: (_) => CartCubit()),

              BlocProvider(
                create: (context) => CurrencyCubit(CurrencyRepository())..changeCurrency('USD'), // or AED, EUR, etc.
              ),



              BlocProvider<OrdersPlaceCubit>(
                create: (context) =>
                    OrdersPlaceCubit(context.read<OrderPlaceRepository>(), context.read<AuthCubit>()),
              ),

              // ✅ OrderFetchCubit now gets the right repository
              BlocProvider<OrderFetchCubit>(
                create: (context) =>
                    OrderFetchCubit(context.read<OrderFetchRepository>()),
              ),
            ],
            
            child: BlocBuilder<AuthCubit, AuthState>(
              builder: (context, state) {
                return MaterialApp(
                  debugShowCheckedModeBanner: false,
                  title: 'Misaal By As App',
                  theme: ThemeData(
                    scaffoldBackgroundColor: Colors.white,
                    primarySwatch: Colors.blue,
                  ),
                  onGenerateRoute: CustomRoutes.allRoutes,
                  home: state is AuthAuthenticated ? HomePage() : const WelcomeScreen(),
                  routes: {
                    '/homePage': (context) => HomePage(),
                    '/cartscreen': (context) => CartScreen(),
                    '/wishlistscreen': (context) => WishlistScreen(),
                    '/orderscreen': (context) => OrderHistoryScreen(),
                    '/accounts': (context) => AccountsScreen(),
                    // '/': (context) => const OrderListScreen(),
                    '/orderdetail': (context) => const OrderDetailScreen(),
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }
//   Widget _buildHomeScreen(AuthState state) {
//   if (state is AuthAuthenticated) {
//     return HomePage(); // User already signed in
//   } else if (state is AuthUnauthenticated) {
//     return const WelcomeScreen(); // Not signed in
//   } else {
//     return const WelcomeScreen(); // Optional loading screen
//   }
// }
}