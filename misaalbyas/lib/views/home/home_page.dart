import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:misaalbyas/data/model/menu_model.dart';
import 'package:misaalbyas/data/model/product_model.dart';
import 'package:misaalbyas/data/providers/menu_provider.dart';
import 'package:misaalbyas/logic/home/home_cubit.dart';
import 'package:misaalbyas/logic/home/home_state.dart';
import 'package:misaalbyas/views/bottom_navbar.dart';
import 'package:misaalbyas/views/components/appbar.dart';
import 'package:misaalbyas/views/home/components/appdrawer.dart';
import 'package:misaalbyas/views/home/components/banner.dart';
import 'package:misaalbyas/views/home/components/menu_bar.dart';
import 'package:misaalbyas/views/home/components/productgrid.dart';
import 'package:misaalbyas/logic/currency.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with AutomaticKeepAliveClientMixin, WidgetsBindingObserver {
  @override
  bool get wantKeepAlive => true;

  MenuItemModel? _selectedMenuItem;
  List<MenuItemModel> _menuItems = [];
  //final List<String> categories = ["Featured", "New Arrival", "Summer", "Winter", "Blazer", "Jacket"];
  List<Product> filteredProducts = [];
  List<Product> allProducts = [];
  List<Product> displayedProducts = [];
  bool isSearching = false;
  TextEditingController searchController = TextEditingController();
  String currentSearchQuery = '';
  double minPrice = 0;
  double maxPrice = 10000;
  List<String> currencyList = ['PKR', 'USD', 'EUR'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // 🟢 Fetch Menu Items with proper error handling
    _fetchMenuItems();

    

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductCubit>().loadInitialProducts();
    });
  }

  Future<void> _fetchMenuItems() async {
  int retryCount = 0;
  const maxRetries = 2;

  while (retryCount < maxRetries) {
    try {
      final items = await MenuProvider.instance.fetchMenuItems();
      if (mounted) {
        setState(() {
          _menuItems = items.where((e) => e.object == 'product_cat').toList(); // optional: filter WooCommerce menus
        });
      }
      return;
    } catch (e) {
      retryCount++;
      if (retryCount >= maxRetries) {
        if (mounted) {
          setState(() => _menuItems = []);
        }
      } else {
        await Future.delayed(Duration(seconds: retryCount));
      }
    }
  }
}



  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    searchController.dispose();
    super.dispose();
  }


  void _applySearchAndFilter() {
    if (allProducts.isEmpty) return;
    
    final currencyState = context.read<CurrencyCubit>().state;
    
    filteredProducts = allProducts.where((product) {
      final matchesSearch = currentSearchQuery.isEmpty ||
          product.name.toLowerCase().contains(currentSearchQuery.toLowerCase()) ||
          product.categories.any((category) => category.name.toLowerCase().contains(currentSearchQuery.toLowerCase()));
      
      final convertedPrice = currencyState.convert(product.price);
      final matchesPrice = convertedPrice >= minPrice && convertedPrice <= maxPrice;
      
      return matchesSearch && matchesPrice;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: HomeAppBar(
        isSearching: isSearching,
        searchController: searchController,
        onSearchChanged: (query) {
          setState(() {
            currentSearchQuery = query;
            _applySearchAndFilter();
          });
        },
        onSearchToggle: () {
          setState(() {
            isSearching = !isSearching;
            if (!isSearching) {
              searchController.clear();
              currentSearchQuery = '';
              _applySearchAndFilter();
            }
          });
        },
        onFilterPressed: () => _showPriceFilterSheet(context),
        currencyList: currencyList,
        selectedCurrency: context.read<CurrencyCubit>().state.selectedCurrency,
        onCurrencyChanged: (val) {
          context.read<CurrencyCubit>().changeCurrency(val);
        },
      ),
      drawer: const AppDrawer(),
      body: MultiBlocListener(
        listeners: [
          BlocListener<CurrencyCubit, CurrencyState>(
            listener: (context, state) {
              _applySearchAndFilter();
            },
          ),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BannerWidget(),
            const SizedBox(height: 8),

HorizontalMenuBar(
  menuItems: _menuItems,
  selectedItem: _selectedMenuItem,
  onItemTap: (menuItem) {
    setState(() {
      _selectedMenuItem = menuItem;
    });

    if (menuItem.object == 'product_cat') {
      context.read<ProductCubit>().loadProductsByCategoryIds(
        [menuItem.objectId],
        category: menuItem,
      );
    }
  },
),


            const SizedBox(height: 8),
            Expanded(
              child: BlocConsumer<ProductCubit, ProductState>(
                listener: (context, state) {
                  if (state is ProductLoaded) {
                    allProducts = state.products;
                    _applySearchAndFilter();
                  }
                },
                builder: (context, state) {
                  if (state is ProductLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state is HomeError) {
                    return Center(child: Text(state.message));
                  }
                  return ProductGridWidget(products: filteredProducts);
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationWidget(),
    );
  }
  
  void _showPriceFilterSheet(BuildContext context) {
    final currencyState = context.read<CurrencyCubit>().state;
    final selectedCurrency = currencyState.selectedCurrency;
    
    double currentMinPrice = allProducts.isNotEmpty ? allProducts.map((p) => currencyState.convert(p.price)).reduce((a, b) => a < b ? a : b) : 0;
    double currentMaxPrice = allProducts.isNotEmpty ? allProducts.map((p) => currencyState.convert(p.price)).reduce((a, b) => a > b ? a : b) : 10000;
    double tempMin = minPrice.clamp(currentMinPrice, currentMaxPrice);
    double tempMax = maxPrice.clamp(currentMinPrice, currentMaxPrice);

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text("Filter by Price ($selectedCurrency)", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  RangeSlider(
                    values: RangeValues(tempMin, tempMax),
                    min: currentMinPrice,
                    max: currentMaxPrice,
                    divisions: 100,
                    labels: RangeLabels(
                      '${currencyState.symbol}${tempMin.toInt()}',
                      '${currencyState.symbol}${tempMax.toInt()}',
                    ),
                    onChanged: (values) {
                      setModalState(() {
                        tempMin = values.start;
                        tempMax = values.end;
                      });
                    },
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Min: ${currencyState.symbol}${tempMin.toInt()}"),
                      Text("Max: ${currencyState.symbol}${tempMax.toInt()}"),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        minPrice = tempMin;
                        maxPrice = tempMax;
                        _applySearchAndFilter();
                      });
                      Navigator.pop(context);
                    },
                    child: const Text("Apply Filter"),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}



// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:dio/dio.dart';
// import 'package:misaalbyas/data/model/menu_model.dart';
// import 'package:misaalbyas/data/model/product_model.dart';
// import 'package:misaalbyas/data/providers/category_provider.dart';
// import 'package:misaalbyas/data/repository/category_repository.dart';
// import 'package:misaalbyas/logic/home/home_cubit.dart';
// import 'package:misaalbyas/logic/home/home_state.dart';
// import 'package:misaalbyas/views/bottom_navbar.dart';
// import 'package:misaalbyas/views/components/appbar.dart';
// import 'package:misaalbyas/views/home/components/appdrawer.dart';
// import 'package:misaalbyas/views/home/components/banner.dart';
// import 'package:misaalbyas/views/home/components/menu_bar.dart';
// import 'package:misaalbyas/views/home/components/productgrid.dart';
// import 'package:misaalbyas/logic/currency.dart';
// import 'package:misaalbyas/logic/category/category_cubit.dart';

// class HomePage extends StatefulWidget {
//   const HomePage({super.key});

//   @override
//   State<HomePage> createState() => _HomePageState();
// }

// class _HomePageState extends State<HomePage>
//     with AutomaticKeepAliveClientMixin, WidgetsBindingObserver {
//   @override
//   bool get wantKeepAlive => true;

//   late final CategoryCubit _categoryCubit;

//   List<Product> filteredProducts = [];
//   List<Product> allProducts = [];
//   bool isSearching = false;
//   TextEditingController searchController = TextEditingController();
//   String currentSearchQuery = '';
//   double minPrice = 0;
//   double maxPrice = 10000;
//   List<String> currencyList = ['PKR', 'USD', 'EUR'];

//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addObserver(this);

//     _categoryCubit = CategoryCubit(
//       CategoryRepository(CategoryProvider(Dio())),
//     );

//     _categoryCubit.loadCategories();

//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       context.read<ProductCubit>().loadInitialProducts();
//     });
//   }

//   @override
//   void dispose() {
//     WidgetsBinding.instance.removeObserver(this);
//     searchController.dispose();
//     _categoryCubit.close();
//     super.dispose();
//   }

//   void _applySearchAndFilter() {
//     if (allProducts.isEmpty) return;

//     final currencyState = context.read<CurrencyCubit>().state;

//     filteredProducts = allProducts.where((product) {
//       final matchesSearch = currentSearchQuery.isEmpty ||
//           product.name.toLowerCase().contains(currentSearchQuery.toLowerCase()) ||
//           product.categories.any((category) =>
//               category.name.toLowerCase().contains(currentSearchQuery.toLowerCase()));

//       final convertedPrice = currencyState.convert(product.price);
//       final matchesPrice = convertedPrice >= minPrice && convertedPrice <= maxPrice;

//       return matchesSearch && matchesPrice;
//     }).toList();
//   }

//   @override
//   Widget build(BuildContext context) {
//     super.build(context);
//     return Scaffold(
//       backgroundColor: Colors.white,
//       appBar: HomeAppBar(
//         isSearching: isSearching,
//         searchController: searchController,
//         onSearchChanged: (query) {
//           setState(() {
//             currentSearchQuery = query;
//             _applySearchAndFilter();
//           });
//         },
//         onSearchToggle: () {
//           setState(() {
//             isSearching = !isSearching;
//             if (!isSearching) {
//               searchController.clear();
//               currentSearchQuery = '';
//               _applySearchAndFilter();
//             }
//           });
//         },
//         onFilterPressed: () => _showPriceFilterSheet(context),
//         currencyList: currencyList,
//         selectedCurrency: context.read<CurrencyCubit>().state.selectedCurrency,
//         onCurrencyChanged: (val) {
//           context.read<CurrencyCubit>().changeCurrency(val);
//         },
//       ),
//       drawer: const AppDrawer(),
//       body: MultiBlocProvider(
//         providers: [
//           BlocProvider.value(value: _categoryCubit),
//           BlocListener<CurrencyCubit, CurrencyState>(
//             listener: (context, state) {
//               _applySearchAndFilter();
//             },
//           ),
//         ],
//         child: BlocConsumer<ProductCubit, ProductState>(
//           listener: (context, state) {
//             if (state is ProductLoaded) {
//               allProducts = state.products;
//               _applySearchAndFilter();
//             }
//           },
//           builder: (context, state) {
//             if (state is ProductLoading) {
//               return const Center(child: CircularProgressIndicator());
//             }
//             if (state is HomeError) {
//               return Center(child: Text(state.message));
//             }
//             return RefreshIndicator(
//               onRefresh: () async {
//                 context.read<ProductCubit>().forceRefresh();
//                 _categoryCubit.loadCategories();
//               },
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   BannerWidget(),
//                   const SizedBox(height: 8),
//                   BlocBuilder<CategoryCubit, CategoryState>(
//                     builder: (context, catState) {
//                       if (catState is CategoryLoading) {
//                         return const LinearProgressIndicator();
//                       } else if (catState is CategoryLoaded) {
//                         final categories = catState.categories
//                             .where((c) => c.parent == 0)
//                             .toList();

//                         final menuItems = categories
//                             .map((c) => MenuItemModel(
//                                   id: c.id,
//                                   title: c.title,
//                                   parent: c.parent,
//                                   images: c.images,
//                                   url: c.url,
//                                 ))
//                             .toList();

//                         return HorizontalMenuBar(
//                           menuItems: menuItems,
//                           onItemTap: (category) {
//                             context
//                                 .read<ProductCubit>()
//                                 .loadProductsByCategoryIds([category.id]);
//                           },
//                         );
//                       } else if (catState is CategoryError) {
//                         return Text('Category error: ${catState.message}');
//                       }
//                       return const SizedBox.shrink();
//                     },
//                   ),
//                   const SizedBox(height: 8),
//                   Expanded(child: ProductGridWidget(products: filteredProducts)),
//                 ],
//               ),
//             );
//           },
//         ),
//       ),
//       bottomNavigationBar: BottomNavigationWidget(),
//     );
//   }

//   void _showPriceFilterSheet(BuildContext context) {
//     final currencyState = context.read<CurrencyCubit>().state;
//     final selectedCurrency = currencyState.selectedCurrency;

//     double currentMinPrice = allProducts.isNotEmpty
//         ? allProducts
//             .map((p) => currencyState.convert(p.price))
//             .reduce((a, b) => a < b ? a : b)
//         : 0;
//     double currentMaxPrice = allProducts.isNotEmpty
//         ? allProducts
//             .map((p) => currencyState.convert(p.price))
//             .reduce((a, b) => a > b ? a : b)
//         : 10000;
//     double tempMin = minPrice.clamp(currentMinPrice, currentMaxPrice);
//     double tempMax = maxPrice.clamp(currentMinPrice, currentMaxPrice);

//     showModalBottomSheet(
//       context: context,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
//       ),
//       builder: (context) {
//         return StatefulBuilder(
//           builder: (context, setModalState) {
//             return Padding(
//               padding: const EdgeInsets.all(20),
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Text(
//                     "Filter by Price ($selectedCurrency)",
//                     style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                   ),
//                   RangeSlider(
//                     values: RangeValues(tempMin, tempMax),
//                     min: currentMinPrice,
//                     max: currentMaxPrice,
//                     divisions: 100,
//                     labels: RangeLabels(
//                       '${currencyState.symbol}${tempMin.toInt()}',
//                       '${currencyState.symbol}${tempMax.toInt()}',
//                     ),
//                     onChanged: (values) {
//                       setModalState(() {
//                         tempMin = values.start;
//                         tempMax = values.end;
//                       });
//                     },
//                   ),
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Text("Min: ${currencyState.symbol}${tempMin.toInt()}"),
//                       Text("Max: ${currencyState.symbol}${tempMax.toInt()}"),
//                     ],
//                   ),
//                   const SizedBox(height: 10),
//                   ElevatedButton(
//                     onPressed: () {
//                       setState(() {
//                         minPrice = tempMin;
//                         maxPrice = tempMax;
//                         _applySearchAndFilter();
//                       });
//                       Navigator.pop(context);
//                     },
//                     child: const Text("Apply Filter"),
//                   ),
//                 ],
//               ),
//             );
//           },
//         );
//       },
//     );
//   }
// }
