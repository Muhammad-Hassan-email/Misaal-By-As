// // lib/logic/currency/currency_cubit.dart
// import 'package:flutter/foundation.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:misaalbyas/data/repository/currency_repository.dart';

// class CurrencyState {
//   final String selectedCurrency;
//   final Map<String, double> rates;

//   CurrencyState({required this.selectedCurrency, required this.rates});

//   double convert(double priceInBase) {
//     if (!rates.containsKey(selectedCurrency)) {
//       debugPrint('Currency ${selectedCurrency} not found in rates!');
//       return priceInBase;
//     }
//     return priceInBase * rates[selectedCurrency]!;
//   }
//   // ✅ Add these getters
//   double get rate => rates[selectedCurrency] ?? 1.0;

//   String get symbol {
//     switch (selectedCurrency) {
//       case 'USD':
//         return '\$';
//       case 'EUR':
//         return '€';
//       case 'PKR':
//         return '₨';
//       default:
//         return selectedCurrency;
//     }
//   }

// }

// class CurrencyCubit extends Cubit<CurrencyState> {
//   final CurrencyRepository repository;

//   CurrencyCubit(this.repository)
//       : super(CurrencyState(selectedCurrency: 'PKR', rates: {'PKR': 1.0}));

//   Future<void> changeCurrency(String currency) async {
//     final rates = await repository.fetchExchangeRates(currency);
//     emit(CurrencyState(selectedCurrency: currency, rates: rates));
//   }
// }

// lib/logic/currency/currency_cubit.dart
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:misaalbyas/data/repository/currency_repository.dart';

class CurrencyState {
  final String selectedCurrency;
  final Map<String, double> rates;

  CurrencyState({required this.selectedCurrency, required this.rates});

  double convert(double priceInBase) {
    if (!rates.containsKey(selectedCurrency)) {
      debugPrint('Currency $selectedCurrency not found in rates!');
      return priceInBase;
    }
    return priceInBase * rates[selectedCurrency]!;
  }

  double get rate => rates[selectedCurrency] ?? 1.0;

  String get symbol {
    switch (selectedCurrency) {
      case 'USD':
        return '\$';
      case 'EUR':
        return '€';
      case 'PKR':
        return '₨';
      default:
        return selectedCurrency;
    }
  }
}

class CurrencyCubit extends Cubit<CurrencyState> {
  final CurrencyRepository repository;

  CurrencyCubit(this.repository)
      : super(CurrencyState(selectedCurrency: 'PKR', rates: {'PKR': 1.0}));

  Future<void> changeCurrency(String currency) async {
    if (currency == state.selectedCurrency) return; // ✅ avoid unnecessary API call

    try {
      // Always fetch rates with PKR as base currency
      final rates = await repository.fetchExchangeRates('PKR');
      emit(CurrencyState(selectedCurrency: currency, rates: rates));
    } catch (e) {
      debugPrint('Error fetching currency rates: $e');
      // Fallback to default rates if API fails
      final fallbackRates = {
        'PKR': 1.0,
        'USD': 0.0036, // Approximate rate
        'EUR': 0.0033, // Approximate rate
      };
      emit(CurrencyState(selectedCurrency: currency, rates: fallbackRates));
    }
  }
}
