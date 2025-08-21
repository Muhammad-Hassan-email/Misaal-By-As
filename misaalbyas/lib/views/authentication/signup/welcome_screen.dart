import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:misaalbyas/logic/authentication/authentication_cubit.dart';
import 'package:misaalbyas/logic/authentication/authentication_state.dart';
import 'package:misaalbyas/views/home/home_page.dart';
import 'package:misaalbyas/views/authentication/signup/shop_animation.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 1. Background Image with Blur
          Positioned.fill(
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 3.0, sigmaY: 3.0), // Adjust blur intensity
              child: Image.asset(
                'assets/images/cloth.jpg', // Replace with your image path
                fit: BoxFit.cover, // Cover the entire screen
              ),
            ),
          ),
        BlocBuilder<AuthCubit, AuthState>(
        builder: (context, state) {
          if (state is AuthLoading) {
            return const ShopOpeningAnimation();
          }

          if (state is AuthAuthenticated) {
            // Once authenticated, create WooCommerce customer and navigate
            // Future.microtask(() async {
            //   await _createWooCommerceCustomer(context.read<AuthCubit>(), context);
            // });
            return const Center(child: CircularProgressIndicator()); // Temporary UI
          }

          //Error Message Display
          if (state is AuthError) {
            return Center(child: Text('Error Message: ${state.message}'));
          }

          // Default unauthenticated UI
          return Center(
            child: ElevatedButton.icon(
              onPressed: () async {
                try {
                  await context.read<AuthCubit>().signInWithGoogle();
                } catch (error) {
                  print('Error during Google Sign-In: $error');
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                elevation: 3,
                side: const BorderSide(color: Colors.white),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              icon: Image.asset(
                'assets/images/dummy_product.png', // Replace with your actual Google icon
                height: 40,
                width: 40,
              ),
              label: const Text(
                'Sign in with Google',
                style: TextStyle(fontSize: 18),
              ),
            ),
          );
        },
      ),
      ]
    ),
    );
  }

  void navigateToHome(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HomePage()),
    );
  }

  // Mock API response (replace with actual API integration)
  Future<Map<String, dynamic>> createCustomerInWooCommerce(AuthCubit authCubit) async {
    await Future.delayed(const Duration(seconds: 2));
    return {
      'success': false,
      'message': 'User already exists', // Or: 'success': true
    };
  }
}

// import 'package:flutter/material.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:google_sign_in/google_sign_in.dart';

// class WelcomeScreen extends StatefulWidget {
//   const WelcomeScreen({super.key});

//   @override
//   State<WelcomeScreen> createState() => _WelcomeScreenState();
// }

// class _WelcomeScreenState extends State<WelcomeScreen> {
//   bool _loading = false;
//   String? _errorMessage;
//   User? _user;

//   Future<void> _handleGoogleSignIn() async {
//     setState(() {
//       _loading = true;
//       _errorMessage = null;
//     });

//     try {
//       final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
//       if (googleUser == null) {
//         setState(() {
//           _loading = false;
//           _errorMessage = "Sign in aborted by user";
//         });
//         return;
//       }

//       final GoogleSignInAuthentication googleAuth =
//           await googleUser.authentication;

//       final credential = GoogleAuthProvider.credential(
//         accessToken: googleAuth.accessToken,
//         idToken: googleAuth.idToken,
//       );

//       UserCredential userCredential =
//           await FirebaseAuth.instance.signInWithCredential(credential);

//       setState(() {
//         _user = userCredential.user;
//         _loading = false;
//       });
//     } catch (e) {
//       setState(() {
//         _errorMessage = "Error during Google Sign-In: $e";
//         _loading = false;
//       });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         _user != null
//             ? ListTile(
//                 leading: CircleAvatar(
//                   backgroundImage: NetworkImage(_user!.photoURL ?? ''),
//                 ),
//                 title: Text(_user!.displayName ?? 'Signed in'),
//                 subtitle: Text(_user!.email ?? 'No email provided'),
//               )
//             : ElevatedButton.icon(
//                 onPressed: _loading ? null : _handleGoogleSignIn,
//                 icon: Icon(Icons.login),
//                 label: Text(_loading ? 'Signing in...' : 'Sign in with Google'),
//               ),
//         if (_errorMessage != null)
//           Padding(
//             padding: const EdgeInsets.all(8.0),
//             child: Text(
//               _errorMessage!,
//               style: TextStyle(color: Colors.red),
//             ),
//           ),
//       ],
//     );
//   }
// }
