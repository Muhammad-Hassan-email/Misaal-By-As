import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:misaalbyas/data/model/menu_model.dart';
import 'package:misaalbyas/logic/home/home_cubit.dart';
import 'package:misaalbyas/logic/home/home_state.dart';

// class CategoryProductScreen extends StatefulWidget {
//   final MenuItemModel category;

//   const CategoryProductScreen({super.key, required this.category});

//   @override
//   State<CategoryProductScreen> createState() => _CategoryProductScreenState();
// }

// class _CategoryProductScreenState extends State<CategoryProductScreen> {
//   late final CategoryCubit _categoryCubit;
//   late final ProductCubit _productCubit;

//   bool _loaded = false;

//   @override
//   void initState() {
//     super.initState();
//     _categoryCubit = CategoryCubit(CategoryRepository(CategoryProvider(Dio())));
//     _productCubit = ProductCubit(ProductRepository(api: WordPressApi.instance));

//     // Load both cubits
//     _categoryCubit.loadCategories();
//   }

//   @override
//   void didChangeDependencies() {
//     super.didChangeDependencies();
//     if (!_loaded) {
//       // Try using the parent category alone first
//       _productCubit.loadProductsByCategoryIds([widget.category.id]);
//       _loaded = true;
//     }
//   }

//   @override
//   void dispose() {
//     _categoryCubit.close();
//     _productCubit.close();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return  MultiBlocProvider(
//   providers: [
//     BlocProvider(
//       create: (_) => CategoryCubit(CategoryRepository(CategoryProvider(Dio())))..loadCategories(),
//     ),
//     BlocProvider(
//       create: (_) => ProductCubit(ProductRepository(api: WordPressApi.instance))
//         ..loadProductsByCategoryIds([widget.category.id]),
//     ),
//   ],
//       child: Scaffold(
//         appBar: AppBar(title: Text(widget.category.title)),
//         body: BlocBuilder<ProductCubit, ProductState>(
//           builder: (context, state) {
//             if (state is ProductLoading) {
//               return const Center(child: CircularProgressIndicator());
//             } else if (state is ProductLoaded) {
//               final products = state.products;
//               if (products.isEmpty) {
//                 return const Center(child: Text("No products found in this category."));
//               }
//               return GridView.builder(
//                 padding: const EdgeInsets.all(12),
//                 itemCount: products.length,
//                 gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//                   crossAxisCount: 2,
//                   mainAxisSpacing: 12,
//                   crossAxisSpacing: 12,
//                   childAspectRatio: 0.7,
//                 ),
//                 itemBuilder: (context, index) {
//                   final product = products[index];
//                   return Card(
//                     child: Column(
//                       children: [
//                         Expanded(
//                           child: product.images.isNotEmpty
//                               ? Image.network(
//                                   product.images.first.src ?? '',
//                                   fit: BoxFit.cover,
//                                   errorBuilder: (_, __, ___) => const Icon(Icons.broken_image),
//                                 )
//                               : const Icon(Icons.broken_image, size: 64),
//                         ),
//                         Padding(
//                           padding: const EdgeInsets.all(8.0),
//                           child: Column(
//                             children: [
//                               Text(product.name,
//                                   maxLines: 1,
//                                   overflow: TextOverflow.ellipsis),
//                               const SizedBox(height: 4),
//                               Text('Rs ${product.price}'),
//                             ],
//                           ),
//                         )
//                       ],
//                     ),
//                   );
//                 },
//               );
//             } else if (state is HomeError) {
//               return Center(child: Text("Failed to load products: ${state.message}"));
//             }
//             return const Center(child: Text('Loading...'));
//           },
//         ),
//       ),
//     );
//   }
// }


// class _CategoryContent extends StatefulWidget {
//   final MenuItemModel category;

//   const _CategoryContent({required this.category});

//   @override
//   State<_CategoryContent> createState() => _CategoryContentState();
// }

// class _CategoryContentState extends State<_CategoryContent> {
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text(widget.category.title)),
//       body: BlocListener<CategoryCubit, CategoryState>(
//         listenWhen: (prev, curr) => curr is CategoryLoaded,
//         listener: (context, state) {
//           if (state is CategoryLoaded) {
//             final childCategories = state.categories
//                 .where((c) => c.parent == widget.category.id)
//                 .toList();
//             final ids = [widget.category.id, ...childCategories.map((c) => c.id)];
//             context.read<ProductCubit>().loadProductsByCategoryIds(ids);
//           }
//         },
//         child: BlocBuilder<ProductCubit, ProductState>(
//           builder: (context, state) {
//             if (state is ProductLoading) {
//               return const Center(child: CircularProgressIndicator());
//             } else if (state is ProductLoaded) {
//               final products = state.products;
//               if (products.isEmpty) {
//                 return const Center(child: Text("No products found in this category."));
//               }
//               return GridView.builder(
//                 padding: const EdgeInsets.all(12),
//                 itemCount: products.length,
//                 gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//                   crossAxisCount: 2,
//                   mainAxisSpacing: 12,
//                   crossAxisSpacing: 12,
//                   childAspectRatio: 0.7,
//                 ),
//                 itemBuilder: (context, index) {
//                   final product = products[index];
//                   return Card(
//                     child: Column(
//                       children: [
//                         Expanded(
//                           child: product.images.isNotEmpty
//                               ? Image.network(
//                                   product.images.first.src ?? '',
//                                   fit: BoxFit.cover,
//                                   errorBuilder: (_, __, ___) =>
//                                       const Icon(Icons.broken_image),
//                                 )
//                               : const Icon(Icons.broken_image, size: 64),
//                         ),
//                         Padding(
//                           padding: const EdgeInsets.all(8.0),
//                           child: Column(
//                             children: [
//                               Text(product.name,
//                                   maxLines: 1,
//                                   overflow: TextOverflow.ellipsis),
//                               const SizedBox(height: 4),
//                               Text('Rs ${product.price}'),
//                             ],
//                           ),
//                         )
//                       ],
//                     ),
//                   );
//                 },
//               );
//             } else if (state is HomeError) {
//               return Center(child: Text("Failed to load products: ${state.message}"));
//             }
//             return const Center(child: Text('Loading...'));
//           },
//         ),
//       ),
//     );
//   }
// }

class CategoryView extends StatelessWidget {
  final MenuItemModel category;

  const CategoryView({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(category.title)),
      body: BlocBuilder<ProductCubit, ProductState>(
        builder: (context, state) {
          if (state is ProductLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is ProductLoaded) {
            final products = state.products;
            if (products.isEmpty) {
              return const Center(child: Text('No products found.'));
            }
            return GridView.builder(
              itemCount: products.length,
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.7,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemBuilder: (context, index) {
                final product = products[index];
                return Card(
                  child: Column(
                    children: [
                      Expanded(
                        child: product.images.isNotEmpty
                            ? Image.network(product.images.first.src)
                            : const Icon(Icons.broken_image, size: 64),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          children: [
                            Text(product.name, maxLines: 1),
                            Text('Rs ${product.price}'),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          } else if (state is HomeError) {
            return Center(child: Text('Error: ${state.message}'));
          }
          return const SizedBox();
        },
      ),
    );
  }
}
