import 'package:flutter/material.dart';
import 'package:misaalbyas/data/model/order_model.dart';
import 'package:misaalbyas/views/bottom_navbar.dart'; // adjust import based on your Order model

class OrderDetailScreen extends StatelessWidget {
  const OrderDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    print('Received args: $args');

  if (args == null || args is! OrderModel) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Order Details Screen', 
          style: TextStyle(
            fontSize: 22, 
            color: Colors.black
          ),
        ),
        backgroundColor: Colors.white,
      ),
      body: const Center(
        child: Text('No order data provided.'),
      ),
    );
  }

  final OrderModel order = args;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Text('Order #${order.id} Details', style: TextStyle(fontSize: 30, color: Colors.black),),
        backgroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            const Text(
              'Order Summary',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text('Order ID: ${order.id}'),
            Text('Status: ${order.status}'),
            Text('Total: Rs${order.total}'),
            const Divider(height: 30),

            const Text(
              'Items',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            ...order.lineItems.map((item) {
              return ListTile(
                title: Text(item.productName),
                subtitle: Text('Qty: ${item.quantity}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Rs. ${item.total}'),
                    const SizedBox(width: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: (item.images.isNotEmpty && item.images[0].src.isNotEmpty)
                          ? Image.network(
                              item.images[0].src,
                              fit: BoxFit.cover,
                              width: 48,
                              height: 48,
                              errorBuilder: (context, error, stackTrace) {
                                return const Icon(Icons.broken_image, size: 48);
                              },
                            )
                          : Container(
                              width: 48,
                              height: 48,
                              color: Colors.grey[300],
                              child: const Icon(Icons.image_not_supported),
                            ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationWidget(),
    );
  }
}
