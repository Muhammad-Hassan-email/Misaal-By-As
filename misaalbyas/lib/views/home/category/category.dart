// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:dio/dio.dart';
// import 'package:misaalbyas/apifiles/api.dart';

// import 'package:misaalbyas/data/providers/category_provider.dart';
// import 'package:misaalbyas/data/repository/category_repository.dart';
// import 'package:misaalbyas/data/repository/home_repository.dart';
// import 'package:misaalbyas/logic/category/category_cubit.dart';
// import 'package:misaalbyas/logic/home/home_cubit.dart';
// import 'package:misaalbyas/logic/home/home_state.dart';
// import 'package:misaalbyas/views/home/components/menu_bar.dart';

// class CategoryScreen extends StatefulWidget {
//   const CategoryScreen({super.key});

//   @override
//   State<CategoryScreen> createState() => _CategoryScreenState();
// }

// class _CategoryScreenState extends State<CategoryScreen> {
//   late final CategoryCubit _categoryCubit;
//   late final ProductCubit _productCubit;

//   @override
//   void initState() {
//     super.initState();
//     _categoryCubit = CategoryCubit(CategoryRepository(CategoryProvider(Dio())));
//     final wordpressApi = WordPressApi.instance; // Use the correct named constructor
//     final productRepository = ProductRepository(api: wordpressApi);
//     _productCubit = ProductCubit(productRepository);

//     _categoryCubit.loadCategories();
//   }

//   @override
//   void dispose() {
//     _categoryCubit.close();
//     _productCubit.close();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return MultiBlocProvider(
//       providers: [
//         BlocProvider(create: (_) => _categoryCubit),
//         BlocProvider(create: (_) => _productCubit),
//       ],
//       child: Scaffold(
//         appBar: AppBar(title: const Text('Categories')),
//         body: Column(
//           children: [
//             BlocBuilder<CategoryCubit, CategoryState>(
//               builder: (context, state) {
//                 if (state is CategoryLoading) {
//                   return const LinearProgressIndicator();
//                 } else if (state is CategoryLoaded) {
//                   final topCategories = state.categories.where((c) => c.parent == 0).toList();
//                   return HorizontalMenuBar(
//                     menuItems: topCategories,
//                     onItemTap: (category) {
//                       context.read<ProductCubit>().loadProductsByCategoryIds([category.id], category: category);
//                       print("Fetching products for category ID from category screen: ${category.id}");
//                     }
//                   );
//                 } else if (state is CategoryError) {
//                   return Text('Error: ${state.message}');
//                 }
//                 return const SizedBox.shrink();
//               },
//             ),
//             Expanded(
//               child: BlocBuilder<ProductCubit, ProductState>(
//                 builder: (context, state) {
//                   if (state is ProductLoading) {
//                     return const Center(child: CircularProgressIndicator());
//                   } else if (state is ProductLoaded) {
//                     final products = state.products;
//                     return GridView.builder(
//                       padding: const EdgeInsets.all(12),
//                       itemCount: products.length,
//                       gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//                         crossAxisCount: 2,
//                         childAspectRatio: 0.7,
//                         crossAxisSpacing: 12,
//                         mainAxisSpacing: 12,
//                       ),
//                       itemBuilder: (context, index) {
//                         final product = products[index];
//                         return Card(
//                           child: Column(
//                             children: [
//                               Expanded(
//                                 child: Image.network(
//                                   (product.images.isNotEmpty && product.images.first.src != null)
//                                       ? product.images.first.src
//                                       : 'https://via.placeholder.com/150', // ✅ Placeholder image URL
//                                   fit: BoxFit.cover,
//                                   errorBuilder: (_, __, ___) => Image.network(
//                                     'https://via.placeholder.com/150', // fallback on load error
//                                     fit: BoxFit.cover,
//                                   ),
//                                 ),
//                               ),

//                               Padding(
//                                 padding: const EdgeInsets.all(8.0),
//                                 child: Column(
//                                   children: [
//                                     Text(product.name, maxLines: 1, overflow: TextOverflow.ellipsis),
//                                     const SizedBox(height: 4),
//                                     Text('Rs ${product.price}'),
//                                   ],
//                                 ),
//                               )
//                             ],
//                           ),
//                         );
//                       },
//                     );
//                   } else if (state is HomeError) {
//                     return Center(child: Text('Failed to load products: ${state.message}'));
//                   }
//                   return const Center(child: Text('Select a category'));
//                 },
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// // import 'package:misaalbyas/data/model/menu_model.dart';


// // import 'package:flutter/material.dart';
// // import 'package:flutter_bloc/flutter_bloc.dart';
// // import 'package:misaalbyas/logic/category/category_cubit.dart';
// // import 'package:misaalbyas/logic/category/category_state.dart';
// // import 'package:misaalbyas/data/model/product_model.dart';

// // class CategoryScreen extends StatefulWidget {
// //   final int categoryId;
// //   final String title;

// //   const CategoryScreen({
// //     super.key,
// //     required this.categoryId,
// //     required this.title,
// //   });

// //   @override
// //   State<CategoryScreen> createState() => _CategoryScreenState();
// // }

// // class _CategoryScreenState extends State<CategoryScreen> {
// //   @override
// //   void initState() {
// //     super.initState();

// //     print('🟢 Calling loadProducts with categoryId: ${widget.categoryId}');
// //     context.read<CategoryCubit>().loadProducts(widget.categoryId);
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       appBar: AppBar(title: Text(widget.title)),
// //       body: BlocBuilder<CategoryCubit, CategoryState>(
// //         builder: (context, state) {
// //           if (state is CategoryLoading) {
// //             return const Center(child: CircularProgressIndicator());
// //           } else if (state is CategoryProductLoaded) {
// //             return ListView.builder(
// //               itemCount: state.products.length,
// //               itemBuilder: (_, index) {
// //                 Product product = state.products[index];
// //                 return ListTile(
// //                   title: Text(product.name),
// //                   subtitle: Text(product.price.toString()),
// //                 );
// //               },
// //             );
// //           } else if (state is CategoryError) {
// //             return Center(child: Text("Error: ${state.message}"));
// //           }
// //           return const Center(child: Text("No data loaded"));
// //         },
// //       ),
// //     );
// //   }
// // }
