import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:misaalbyas/logic/home/home_cubit.dart';
import 'package:misaalbyas/logic/home/home_state.dart';
import 'package:misaalbyas/views/home/components/productgrid.dart';

class CategoryProductsWidget extends StatelessWidget {
  final int categoryId;

  const CategoryProductsWidget({super.key, required this.categoryId});

  @override
  Widget build(BuildContext context) {
    // Call your Cubit/Provider/Repo here to fetch products based on categoryId
    return BlocBuilder<ProductCubit, ProductState>(
      builder: (context, state) {
        if (state is ProductLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is ProductLoaded) {
          final products = state.products;
          return ListView.builder(
            itemCount: products.length,
            itemBuilder: (context, index) {
              return ProductGridWidget(products: [products[index]]);
            },
          );
        } else if (state is HomeError) {
          return Center(child: Text(state.message));
        }
        return const SizedBox.shrink();
      },
    );
  }
}
