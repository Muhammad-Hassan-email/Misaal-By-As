import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:misaalbyas/data/model/product_model.dart';
import 'package:misaalbyas/logic/cart/cart_cubit.dart';
import 'package:misaalbyas/logic/currency.dart';
import 'package:misaalbyas/logic/whishlist/whishlistcubit.dart';

class ProductCardWidget extends StatelessWidget {
  final Product product;
  final double width;

  const ProductCardWidget({super.key, required this.product, required this.width});

  @override
  Widget build(BuildContext context) {
    final isInStock = product.stockStatus.toLowerCase() == 'instock';

    return Container(
      width: width,
      margin: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.white,
        boxShadow: [BoxShadow(blurRadius: 4, color: Colors.black12)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                child: Image.network(
                  product.images.isNotEmpty ? product.images[0].src : '',
                  height: width, // Make image square
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: width,
                      color: Colors.grey[300],
                      child: const Icon(Icons.image_not_supported),
                    );
                  },
                ),
              ),
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        Colors.black.withOpacity(0.5),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 8,
                left: 8,
                right: 8,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        product.name,
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: width * 0.07,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 4),
                    BlocBuilder<CurrencyCubit, CurrencyState>(
                      builder: (context, state) {
                        final convertedPrice = state.convert(product.price);
                        return Text(
                          '${state.symbol} ${convertedPrice.toStringAsFixed(2)}',
                          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                        );
                      },
                    ),
                  ],
                ),
              ),
              Positioned(
                top: 6,
                left: 8,
                right: 8,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: isInStock ? Colors.green : Colors.red,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        isInStock ? 'In Stock' : 'Out of Stock',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 10,
                        ),
                      ),
                    ),
                    BlocBuilder<WishlistCubit, List<int>>(
                      builder: (context, wishlist) {
                        final isInWishlist = wishlist.contains(product.id);
                        return GestureDetector(
                          onTap: () {
                            if (isInWishlist) {
                              context.read<WishlistCubit>().removeFromWishlist(product.id);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Removed from wishlist')),
                              );
                            } else {
                              context.read<WishlistCubit>().addToWishlist(product.id);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Added to wishlist')),
                              );
                            }
                          },
                          child: Icon(
                            isInWishlist ? Icons.favorite : Icons.favorite_border,
                            size: 22,
                            color: isInWishlist ? Colors.red : Colors.white,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(
            height: 30,
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(12)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Align(
                alignment: Alignment.center,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: const [
                        ColorDot(color: Colors.pink),
                        SizedBox(width: 4),
                        ColorDot(color: Colors.blue),
                        SizedBox(width: 4),
                        ColorDot(color: Colors.brown),
                      ],
                    ),
                    GestureDetector(
                      onTap: () {
                        if (isInStock) {
                          context.read<CartCubit>().addToCart(product);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Added to cart')),
                          );
                        }
                      },
                      child: Icon(
                        Icons.shopping_bag,
                        size: 18,
                        color: isInStock ? Colors.black87 : Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Color Dot Widget
class ColorDot extends StatelessWidget {
  final Color color;
  const ColorDot({super.key, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }
}