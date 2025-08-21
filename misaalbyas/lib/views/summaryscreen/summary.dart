import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:misaalbyas/DTO/order%20DTO_files/order_request_dto.dart' as dto;
import 'package:misaalbyas/data/model/cart_model.dart';
import 'package:misaalbyas/logic/authentication/authentication_cubit.dart';
import 'package:misaalbyas/logic/authentication/authentication_state.dart';
import 'package:misaalbyas/logic/cart/cart_cubit.dart';
import 'package:misaalbyas/logic/order/orders_cubit.dart';
import 'package:misaalbyas/routes/routes_name.dart';
import 'package:misaalbyas/views/bottom_navbar.dart';

class SummaryScreen extends StatefulWidget {
  final List<CartModel> cartItems;
  const SummaryScreen({super.key, required this.cartItems});

  @override
  State<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends State<SummaryScreen> {
  final _formKey = GlobalKey<FormState>();

  final emailController = TextEditingController();
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final countryController = TextEditingController();
  final cityController = TextEditingController();
  final addressController = TextEditingController();
  final postalCodeController = TextEditingController();
  final phoneNumberController = TextEditingController();

  double _calculateSubtotal(List<CartModel> items) {
    return items.fold(0.0, (sum, item) {
      final priceToUse = item.discountedPrice;
      return sum + priceToUse * item.quantity;
    });
  }

  @override
  void dispose() {
    emailController.dispose();
    firstNameController.dispose();
    lastNameController.dispose();
    countryController.dispose();
    cityController.dispose();
    addressController.dispose();
    postalCodeController.dispose();
    phoneNumberController.dispose();
    super.dispose();
  }

  void _placeOrder(List<CartModel> cartItems, double deliveryFee, int customerId) async {
    final shipping = dto.Shipping(
      firstName: firstNameController.text.trim(),
      lastName: lastNameController.text.trim(),
      country: countryController.text.trim(),
      city: cityController.text.trim(),
      postcode: postalCodeController.text.trim(),
      address1: addressController.text.trim(),
      address2: '',
      state: '',
    );

    final billing = dto.Billing(
      firstName: firstNameController.text.trim(),
      lastName: lastNameController.text.trim(),
      address1: addressController.text.trim(),
      address2: '',
      city: cityController.text.trim(),
      state: '',
      postcode: postalCodeController.text.trim(),
      country: countryController.text.trim(),
      email: emailController.text.trim(),
      phone: phoneNumberController.text.trim(),
    );

    final orderRequest = dto.CreateOrderRequestDto(
      customerId: customerId,
      paymentMethod: 'cod',
      paymentMethodTitle: 'Cash on Delivery',
      setPaid: false,
      billing: billing,
      shipping: shipping,
      shippingLines: [
        dto.ShippingLine(
          methodId: 'flat_rate',
          methodTitle: 'Flat Rate',
          total: deliveryFee,
        ),
      ],
      lineItems: cartItems.map((item) => dto.LineItem(
        productId: item.product.id,
        quantity: item.quantity,
      )).toList(),
    );

    try {
      final orderCubit = context.read<OrdersPlaceCubit>();
      await orderCubit.placeOrder(orderRequest, customerId, context.read<AuthCubit>());
      
      // Clear cart after successful order
      context.read<CartCubit>().clearCart();
      
      if(mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Order placed successfully!"), backgroundColor: Colors.green),
        );
        Navigator.pushReplacementNamed(context, thanku);
      }
    } catch (e) {
      if(mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to place order: ${e.toString()}"), backgroundColor: Colors.red),
        );
      }
    }
  }

  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) return "Email is required.";
    if (!value.contains('@')) return "Enter a valid email.";
    return null;
  }

  String? _validateRequired(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required';
    }
    return null;
  }


  String? _validatePhoneNumber(String? value) {
    if (value == null || value.isEmpty) return "Phone number is required.";
    if (value.length < 11) return "Enter a valid phone number.";
    return null;
  }

  String? _validatePostalCode(String? value) {
    if (value == null || value.isEmpty) return "Postal code is required.";
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final cartItems = widget.cartItems;
    print("Cart length: ${widget.cartItems.length}");
    final subtotal = _calculateSubtotal(cartItems);
    const deliveryFee = 400.0;
    final total = subtotal + deliveryFee;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Shipping address',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.black),
            onPressed: () {},
          ),
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_bag_outlined, color: Colors.black),
                onPressed: () {},
              ),
              Positioned(
                right: 8,
                top: 8,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  constraints: const BoxConstraints(
                    minWidth: 12,
                    minHeight: 12,
                  ),
                  child: const Text(
                    '', // You can add cart item count here if needed
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 8,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),
            BlocBuilder<AuthCubit, AuthState>(
              builder: (context, state) {
                if (state is AuthAuthenticated && state.user.photoURL != null) {
                  return CircleAvatar(
                    backgroundImage: NetworkImage(state.user.photoURL!),
                    radius: 10,
                  );
                }
                return const Icon(Icons.account_circle, size: 20);
              },
            ),
            const SizedBox(width: 12,)
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildProgressStep('Shipping', true),
                _buildProgressDot(true),
                _buildProgressStep('Payment', false),
                _buildProgressDot(false),
                _buildProgressStep('Order Placed', false),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Shipping',
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 20),
                      _buildUnderlinedTextField("Full Name", controller: firstNameController, keyboardType: TextInputType.name,),
                      _buildUnderlinedTextField("Address", controller: addressController, keyboardType: TextInputType.streetAddress, ),
                      _buildUnderlinedTextField("Email Address", controller: emailController, keyboardType: TextInputType.emailAddress, ),
                      _buildUnderlinedTextField("Mobile Number", controller: phoneNumberController, keyboardType: TextInputType.phone, ),
                      _buildUnderlinedTextField("City", controller: cityController, keyboardType: TextInputType.name, ),
                      _buildUnderlinedTextField("Country", controller: countryController, keyboardType: TextInputType.name,),
                      const SizedBox(height: 20),
                      Center(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                            padding: const EdgeInsets.symmetric(horizontal: 100, vertical: 15),
                          ),
                          onPressed: () {
                            if (_formKey.currentState!.validate()) {
                              final authState = context.read<AuthCubit>().state;
                              final cartItems = context.read<CartCubit>().state.cartItems;
                              if (authState is AuthAuthenticated) {
                                _placeOrder(cartItems, deliveryFee, authState.userId!);
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text("You must be logged in to place an order.")),
                                );
                              }
                            }
                          },
                          child: const Text("Continue to pay", style: TextStyle(color: Colors.white, fontSize: 18)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationWidget(),
    );
  }

  Widget _buildProgressStep(String title, bool isActive) {
    return Column(
      children: [
        Text(
          title,
          style: TextStyle(
            color: isActive ? Colors.black : Colors.grey,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: isActive ? Colors.black : Colors.grey,
                shape: BoxShape.circle,
              ),
            ),
            if (title == 'Shipping') // Only show two dots for shipping
              Row(
                children: [
                  const SizedBox(width: 4),
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: isActive ? Colors.black : Colors.grey,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildProgressDot(bool isActive) {
    return Container(
      width: 15, // Length of the connecting line/dots
      height: 2,
      color: isActive ? Colors.black : Colors.grey,
    );
  }

  Widget _buildUnderlinedTextField(
    String label, {
    required TextEditingController controller,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    String? initialValue,
  }) {
    // Set the initial value to the controller
    if (initialValue != null) {
      controller.text = initialValue;
    }

    // Default validator for required fields
    String? defaultValidator(String? value) {
      if (value == null || value.trim().isEmpty) {
        return 'This field is required';
      }
      return null;
    }

    // Email specific validator
    String? emailValidator(String? value) {
      if (value == null || value.trim().isEmpty) {
        return 'Email is required';
      }
      if (!value.contains('@') || !value.contains('.')) {
        return 'Please enter a valid email address';
      }
      return null;
    }

    // Phone number specific validator
    String? phoneValidator(String? value) {
      if (value == null || value.trim().isEmpty) {
        return 'Phone number is required';
      }
      if (value.length != 11) {
        return 'Please enter a valid phone number';
      }
      return null;
    }

    // Set appropriate validator based on field type
    String? Function(String?)? fieldValidator = validator;
    if (fieldValidator == null) {
      if (label.toLowerCase().contains('email')) {
        fieldValidator = emailValidator;
      } else if (label.toLowerCase().contains('mobile') || label.toLowerCase().contains('phone')) {
        fieldValidator = phoneValidator;
      } else {
        fieldValidator = defaultValidator;
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 12,
          ),
        ),
        TextFormField(
          controller: controller,
          validator: fieldValidator,
          keyboardType: keyboardType ?? TextInputType.text,
          style: const TextStyle(
            color: Colors.black,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
          decoration: InputDecoration(
            isDense: true,
            contentPadding: const EdgeInsets.only(bottom: 8.0),
            enabledBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.black),
            ),
            focusedBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.black),
            ),
            errorBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.red),
            ),
            focusedErrorBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.red),
            ),
            errorStyle: const TextStyle(
              color: Colors.red,
              fontSize: 12,
            ),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildTextField(
    String hint, {
    required TextEditingController controller,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        validator: validator,
        keyboardType: keyboardType ?? TextInputType.text,
        decoration: InputDecoration(
          labelText: hint,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }

  Widget _buildSummaryCard(double subtotal, double deliveryFee, double total) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          _buildSummaryRow("Subtotal", "Rs. ${subtotal.toStringAsFixed(0)}"),
          _buildSummaryRow("Delivery", "Rs. $deliveryFee", subText: "Flat Rate"),
          const Divider(),
          _buildSummaryRow("Total", "Rs. ${total.toStringAsFixed(0)}", bold: true),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String title, String amount, {String? subText, bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal)),
            if (subText != null) Text(subText, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          ]),
          Text(amount, style: TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal)),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold));
  }
}
