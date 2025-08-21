import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:misaalbyas/DTO/OrderHistoryDTO/FetchOrders/fetchorder_cubit.dart';
import 'package:misaalbyas/DTO/OrderHistoryDTO/fetchorder_state.dart';
import 'package:misaalbyas/views/bottom_navbar.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser;
    if (user != null && user.email != null) {
      // You need to provide all required parameters for CreateOrderRequestDto
      // final request = CreateOrderRequestDto(
      //   paymentMethod: '', // Provide actual payment method
      //   paymentMethodTitle: '', // Provide actual payment method title
      //   setPaid: false, // Set to true if paid, false otherwise
      //   billing: Billing(
      //     firstName: '', // Provide actual first name
      //     lastName: '', // Provide actual last name
      //     address1: '', // Provide actual address line 1
      //     address2: '', // Provide actual address line 2
      //     city: '', // Provide actual city
      //     state: '', // Provide actual state
      //     postcode: '', // Provide actual postcode
      //     country: '', // Provide actual country
      //     email: user.email ?? '', // Provide actual email
      //     phone: '', // Provide actual phone
      //   ),
      //   shipping: Shipping(
      //     firstName: '', // Provide actual first name
      //     lastName: '', // Provide actual last name
      //     address1: '', // Provide actual address line 1
      //     address2: '', // Provide actual address line 2
      //     city: '', // Provide actual city
      //     state: '', // Provide actual state
      //     postcode: '', // Provide actual postcode
      //     country: '', // Provide actual country
      //   ),
      //   lineItems: [], // Provide actual list of LineItem objects
      //   shippingLines: [], // Provide actual list of ShippingLine objects
      //   customerId: 0, // Provide actual customer ID
      //   // email: user.email!, // Remove or add if the DTO supports it
      // );
      context.read<OrderFetchCubit>().fetchOrdersByEmail(user.email!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // // leading: IconButton(
        // //   icon: const Icon(Icons.arrow_back, color: Colors.white),
        // //   onPressed: () {
        // //     Navigator.pop(context);
        // //   },
        // ),
        title: const Text(
          'Order History Screen',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black),
        ),
        backgroundColor: Colors.white,
      ),
      body: BlocBuilder<OrderFetchCubit, OrderFetchState>(
        builder: (context, state) {
          if (state is OrderFetchLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is OrderFetchSuccess) {
      final orders = state.orders;

      if (orders.isEmpty) {
        return Center(child: Text("No orders found."));
      }

      return ListView.builder(
        itemCount: orders.length,
        itemBuilder: (context, index) {
          final order = orders[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: ListTile(
              title: Text('Order #${order.id}', style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('Status: ${order.status}'),
              trailing: Text(
                'Rs${order.total}',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green),
              ),
              onTap: () {
                Navigator.pushNamed(
                  context,
                  '/orderdetail',
                  arguments: order,
                );
              },
            ),
          );
        },
      );
    } else if (state is OrderFetchFailure) {
      return Center(child: Text('Error: ${state.error}'));
    } else {
      return const Center(child: Text('Fetch your orders.'));
    }
  },
),

      bottomNavigationBar: BottomNavigationWidget(),
    );
  }
}