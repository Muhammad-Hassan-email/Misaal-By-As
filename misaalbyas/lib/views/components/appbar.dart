import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:misaalbyas/logic/currency.dart';
import 'package:misaalbyas/routes/routes_name.dart';

class HomeAppBar extends StatelessWidget implements PreferredSizeWidget {
  final bool isSearching;
  final TextEditingController searchController;
  final Function(String) onSearchChanged;
  final VoidCallback onSearchToggle;
  final VoidCallback onFilterPressed;
  final List<String> currencyList;
  final String? selectedCurrency;
  final Function(String) onCurrencyChanged;

  const HomeAppBar({
    super.key,
    required this.isSearching,
    required this.searchController,
    required this.onSearchChanged,
    required this.onSearchToggle,
    required this.onFilterPressed,
    required this.currencyList,
    required this.selectedCurrency,
    required this.onCurrencyChanged,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      title: isSearching
          ? TextField(
              controller: searchController,
              autofocus: true,
              onChanged: onSearchChanged,
              decoration: const InputDecoration(
                hintText: 'Search by name or category',
                border: InputBorder.none,
              ),
            )
          : const Center(
              child: Text('Home', style: TextStyle(color: Colors.black)),
            ),
      iconTheme: const IconThemeData(color: Colors.black),
      actions: [
        IconButton(
          icon: Icon(
            isSearching ? Icons.close : Icons.search,
            color: Colors.black,
          ),
          onPressed: onSearchToggle,
        ),
        IconButton(
          icon: const Icon(Icons.shopping_bag_outlined, color: Colors.black),
          onPressed: () => Navigator.pushNamed(context, cartscreen),
        ),
        BlocBuilder<CurrencyCubit, CurrencyState>(
  builder: (context, currencyState) {
    return DropdownButton<String>(
      value: currencyList.contains(currencyState.selectedCurrency) 
          ? currencyState.selectedCurrency 
          : null,
      underline: const SizedBox(),
      icon: Text(
        currencyState.symbol,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ),
      ),
      items: currencyList.map((currency) {
        return DropdownMenuItem(
          value: currency,
          child: Text(
            currency,
            style: const TextStyle(fontSize: 16),
          ),
        );
      }).toList(),
      onChanged: (val) async {
        if (val != null && val != currencyState.selectedCurrency) {
          await context.read<CurrencyCubit>().changeCurrency(val);
          onCurrencyChanged(val); // ✅ Ensure this callback uses updated state
        }
      },
    );
  },
),
        IconButton(
          icon: const Icon(Icons.filter_alt, color: Colors.black),
          onPressed: onFilterPressed,
        ),
        const SizedBox(width: 12),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
