import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:misaalbyas/data/model/cart_model.dart';
import 'package:misaalbyas/views/bottom_navbar.dart';
import 'package:misaalbyas/views/summaryscreen/summary.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:misaalbyas/logic/currency.dart';

class InvoiceScreen extends StatelessWidget {
  final List<CartModel> cartItems;

  const InvoiceScreen({super.key, required this.cartItems});

  @override
  Widget build(BuildContext context) {
    final invoiceDate = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final invoiceNumber = 'INV-${DateTime.now().millisecondsSinceEpoch}';

    return BlocBuilder<CurrencyCubit, CurrencyState>(
      builder: (context, currencyState) {
        double subtotal = 0;
        double discountTotal = 0;

        for (var item in cartItems) {
          double totalPrice = currencyState.convert(item.product.price) * item.quantity;
          subtotal += totalPrice;

          if (item.discountedPrice > 0) {
            double originalPrice = currencyState.convert(item.product.price);
            double discountedPrice = currencyState.convert(item.discountedPrice);
            discountTotal += (originalPrice - discountedPrice) * item.quantity;
          }
        }

        double finalTotal = subtotal - discountTotal;
        double discountGiven = subtotal - finalTotal;

        Future<void> launchWhatsApp() async {
          final String invoiceDetails = '''
Invoice: $invoiceNumber
Date: $invoiceDate
Subtotal: ${currencyState.symbol}${subtotal.toStringAsFixed(2)}
Discount: ${currencyState.symbol}${discountGiven.toStringAsFixed(2)}
Total: ${currencyState.symbol}${finalTotal.toStringAsFixed(2)}

Items:
${cartItems.map((item) {
  double itemPrice = currencyState.convert(item.discountedPrice != 0.0 ? item.discountedPrice : item.product.price);
  return "${item.product.name} - Quantity: ${item.quantity} - ${currencyState.symbol}${(itemPrice * item.quantity).toStringAsFixed(2)}";
}).join('\n')}
''';

          final String phoneNumber = "923001234567"; // Use correct country code
          final Uri uri = Uri.parse('https://wa.me/$phoneNumber?text=${Uri.encodeComponent(invoiceDetails)}');

          if (await canLaunchUrl(uri)) {
            await launchUrl(uri, mode: LaunchMode.externalApplication);
          } else {
            throw 'Could not launch WhatsApp';
          }
        }

        return Scaffold(
          backgroundColor: Colors.grey[100],
          appBar: AppBar(
            leading: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
            title: const Text('Invoice', style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: Colors.white),),
            backgroundColor: const Color(0xFF2E323D),
          ),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 6,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: ListView(
                  children: [
                    Center(
                      child: Image.asset(
                        'assets/images/signup.png',
                        height: 60,
                      ),
                    ),
                    const SizedBox(height: 30),

                    Text('🧾 Invoice #$invoiceNumber',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Text('Date: $invoiceDate', style: const TextStyle(fontSize: 14, color: Colors.grey)),

                    const Divider(thickness: 1.5, height: 30),

                    ...cartItems.map((item) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.product.name,
                                      softWrap: true,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold, fontSize: 15),
                                    ),
                                    const SizedBox(height: 20),
                                    Text('Quantity: ${item.quantity}',
                                        style: const TextStyle(fontWeight: FontWeight.bold)),
                                  ],
                                ),
                              ),
                              Text(
                                '${currencyState.symbol}${(currencyState.convert(item.discountedPrice != 0.0 ? item.discountedPrice : item.product.price) * item.quantity).toStringAsFixed(2)}',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                              ),
                            ],
                          ),
                        )),

                    const Divider(thickness: 1.5, height: 30),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Subtotal:',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        Text('${currencyState.symbol}${subtotal.toStringAsFixed(2)}',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ],
                    ),

                    if (discountTotal > 0)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Discount:',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green),
                          ),
                          Text(
                            '${currencyState.symbol}${discountGiven.toStringAsFixed(2)}',
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green),
                          ),
                        ],
                      ),
                    const SizedBox(height: 12),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total:',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        Text('${currencyState.symbol}${finalTotal.toStringAsFixed(2)}',
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 50),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2E323D),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => SummaryScreen(cartItems: cartItems)),
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Proceeding to payment...')),
                          );
                        },
                        child: const Text(
                          'Pay Now',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.phone, color: Colors.white),
                        label: const Text(
                          'Send Invoice via WhatsApp',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: launchWhatsApp,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          bottomNavigationBar: BottomNavigationWidget(),
        );
      },
    );
  }
}
