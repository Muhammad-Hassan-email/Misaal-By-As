import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:misaalbyas/data/model/product_model.dart';
import 'package:misaalbyas/data/providers/product_provider_wishlist.dart';
import 'package:misaalbyas/logic/authentication/authentication_cubit.dart';
import 'package:misaalbyas/logic/authentication/authentication_state.dart';
import 'package:misaalbyas/logic/home/home_cubit.dart';
import 'package:misaalbyas/logic/navigation/navigation_cubit.dart';
import 'package:misaalbyas/logic/whishlist/whishlistcubit.dart';
import 'package:misaalbyas/routes/routes_name.dart';
import 'package:misaalbyas/views/bottom_navbar.dart';
import 'package:misaalbyas/logic/currency.dart';

class WishlistScreen extends ConsumerWidget {
  WishlistScreen({super.key});

  // ✅ Create a provider instance
  final ProductProvider _provider = ProductProvider();

  // ✅ Method to fetch product by ID
  Future<Product> fetchProductById(int productId) async {
    return await _provider.getProductById(productId);
  }

  void handlePop(BuildContext context, WidgetRef ref) {
    ref.read(BottomNavNotifier as ProviderListenable).resetIndex(0);
    Navigator.maybePop(context);
  }


  @override
  Widget build(BuildContext context, WidgetRef ref) {
    //final currentIndex = ref.watch(bottomNavProvider);
    return PopScope(
      onPopInvoked: (bool didPop) {
        if (didPop) {
          //currentIndex: currentIndex,
          ref.read(BottomNavNotifier as ProviderListenable).resetIndex(0);
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(0.5),
            child: Container(
              height: 1.0,
              color: Colors.black12,
            ),
          ),
          elevation: 0,
//           leading: IconButton(
//             icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
//             onPressed: () {
//   ref.read(BottomNavNotifier as ProviderListenable).resetIndex(0); // Tab index to Home
//   Navigator.pushNamedAndRemoveUntil(context, '/homePage', (route) => false);
// },

//           ),
      
          title: Center(
            child: const Text(
              'Favourites',
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ),
          centerTitle: true,
          actions: [
            IconButton(
              icon: const Icon(Icons.search, color: Colors.black),
              onPressed: () {},
            ),
            Stack(
              children: [
                IconButton(
                  icon: const Icon(Icons.shopping_bag_outlined, color: Colors.black),
                  onPressed: () {
                    Navigator.pushNamed(context, cartscreen);
                  },
                ),
              ],
            ),
            const SizedBox(width: 12),
            BlocBuilder<AuthCubit, AuthState>(
              builder: (context, state) {
                if (state is AuthAuthenticated && state.user.photoURL != null) {
                  return CircleAvatar(
                    backgroundImage: NetworkImage(state.user.photoURL!),
                    radius: 10,
                  );
                }
                return const Icon(Icons.account_circle, size: 20);
              },
            ),
            const SizedBox(width: 12),
          ],
        ),
        body: BlocBuilder<WishlistCubit, List<int>>(
          builder: (context, wishlist) {
            if (wishlist.isEmpty) {
              return const Center(
                child: Text(
                  'No products in the wishlist',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.yellow),
                ),
              );
            }
      
            final limitedWishlist = wishlist.take(20).toList();
      
            return RefreshIndicator(
              onRefresh: () async {
                // Refresh home products when user pulls down in wishlist
                context.read<ProductCubit>().loadInitialProducts();
              },
              child: ListView.builder(
                itemCount: limitedWishlist.length,
                itemBuilder: (context, index) {
                  final productId = limitedWishlist[index];
          
                  return FutureBuilder<Product>(
                    future: fetchProductById(productId),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
          
                      if (snapshot.hasError || snapshot.data == null) {
                        return const Center(child: Text('Error loading product'));
                      }
          
                      final product = snapshot.data!;
                      
                      return _buildWishlistItem(context, product);
                    },
                  );
                },
              ),
            );
          },
        ),
        bottomNavigationBar: BottomNavigationWidget(),
      ),
    );
  }

  Widget _buildWishlistItem(BuildContext context, Product product) {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context, 
          '/detailscreen',
          arguments: product,
        );
      },
      child: Card(
        color: Colors.white,
        margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(0),
          side: const BorderSide(color: Colors.black26, width: 1.0),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 20, 8, 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              /// Product Image
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  product.images.isNotEmpty ? product.images.first.src : '',
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 80,
                      height: 80,
                      color: Colors.grey[300],
                      child: const Icon(Icons.image_not_supported, color: Colors.grey),
                    );
                  },
                ),
              ),
              const SizedBox(width: 16),

              /// Product Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      product.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    BlocBuilder<CurrencyCubit, CurrencyState>(
                      builder: (context, state) {
                        final convertedPrice = state.convert(product.price);
                        return Text(
                          '${state.symbol}${convertedPrice.toStringAsFixed(2)}',
                          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
                        );
                      },
                    ),
                  ],
                ),
              ),

              /// Remove Button
              TextButton(
                onPressed: () {
                  context.read<WishlistCubit>().removeFromWishlist(product.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Removed from favourites')),
                  );
                },
                child: const Text(
                  'Remove',
                  style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
