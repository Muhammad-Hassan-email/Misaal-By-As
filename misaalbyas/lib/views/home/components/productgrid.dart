import 'package:flutter/material.dart';
import 'package:misaalbyas/data/model/product_model.dart';
import 'package:misaalbyas/views/home/components/productcartwidget.dart';
import 'package:misaalbyas/views/product_detail_screen.dart';

class ProductGridWidget extends StatelessWidget {
  final List<Product> products;

  const ProductGridWidget({super.key, required this.products});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        double screenWidth = constraints.maxWidth;
        int crossAxisCount = (screenWidth ~/ 200).clamp(2, 6);
        double aspectRatio = screenWidth < 600 ? 0.75 : 0.8;
        double spacing = 16;
        double cardWidth = (screenWidth - ((crossAxisCount + 1) * spacing)) / crossAxisCount;

        return GridView.builder(
          padding: const EdgeInsets.all(12),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisSpacing: spacing,
            crossAxisSpacing: spacing,
            childAspectRatio: aspectRatio,
          ),
          itemCount: products.length,
          itemBuilder: (context, index) {
            final product = products[index];
            return GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ProductDetailScreen(product: product),
                  ),
                );
              },
              child: ProductCardWidget(product: product, width: cardWidth),
            );
          },
        );
      },
    );
  }
}
