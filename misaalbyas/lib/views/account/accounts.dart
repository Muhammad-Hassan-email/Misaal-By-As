import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:misaalbyas/routes/routes_name.dart';
import 'package:misaalbyas/views/bottom_navbar.dart';
import '../../logic/authentication/authentication_state.dart';
import '../../logic/authentication/authentication_cubit.dart';

class AccountsScreen extends StatelessWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context).size;
    final isTablet = media.width >= 600;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'My Account',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: isTablet ? 26 : 20,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: isTablet ? 32 : 20, vertical: 12),
          child: BlocBuilder<AuthCubit, AuthState>(
            builder: (context, state) {
              if (state is AuthAuthenticated) {
                final user = state.user;

                return SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: media.height * 0.03),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: isTablet ? 50 : 40,
                            backgroundImage: user.photoURL != null
                                ? NetworkImage(user.photoURL!)
                                : null,
                            backgroundColor: user.photoURL == null ? Colors.black : null,
                            child: user.photoURL == null
                                ? Icon(Icons.person, size: isTablet ? 50 : 40, color: Colors.white)
                                : null,
                          ),
                          SizedBox(width: isTablet ? 30 : 20),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user.displayName ?? 'Lisa Jain',
                                  style: TextStyle(
                                    fontSize: isTablet ? 26 : 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  user.email ?? 'lisajain@gmail.com',
                                  style: TextStyle(
                                    fontSize: isTablet ? 18 : 14,
                                    color: Colors.grey[700],
                                  ),
                                ),
                                const SizedBox(height: 2),
                                if (user.phoneNumber != null && user.phoneNumber!.isNotEmpty)
                                  Text(
                                    user.phoneNumber!,
                                    style: TextStyle(
                                      fontSize: isTablet ? 18 : 14,
                                      color: Colors.grey[700],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: media.height * 0.04),
                      ..._buildAccountOptions(context),
                      SizedBox(height: media.height * 0.05),
                      Center(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            context.read<AuthCubit>().signOut();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black,
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(
                              horizontal: isTablet ? 50 : 40,
                              vertical: isTablet ? 20 : 15,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                          icon: Icon(Icons.logout, size: isTablet ? 28 : 24),
                          label: Text(
                            'Log Out',
                            style: TextStyle(fontSize: isTablet ? 20 : 18),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              } else if (state is AuthLoading) {
                return const Center(child: CircularProgressIndicator());
              } else {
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
                      padding: EdgeInsets.symmetric(
                        horizontal: isTablet ? 32 : 24,
                        vertical: isTablet ? 16 : 12,
                      ),
                      elevation: 3,
                      side: const BorderSide(color: Colors.black),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    icon: Image.asset(
                      'assets/images/dummy_product.png',
                      height: isTablet ? 30 : 24,
                      width: isTablet ? 30 : 24,
                    ),
                    label: Text(
                      'Sign in with Google',
                      style: TextStyle(fontSize: isTablet ? 18 : 14),
                    ),
                  ),
                );
              }
            },
          ),
        ),
      ),
      bottomNavigationBar: const BottomNavigationWidget(),
    );
  }

  List<Widget> _buildAccountOptions(BuildContext context) {
    return [
      _buildAccountOption(
        title: 'My Order',
        onTap: () => Navigator.pushNamed(context, orderscreen),
        trailingText: 'View all orders',
      ),
      _buildAccountOption(
        title: 'My Cards',
        onTap: () => Navigator.pushNamed(context, cartscreen),
      ),
      // _buildAccountOption(title: 'Payment History', onTap: () {}),
      // _buildAccountOption(title: 'My Reviews', onTap: () {}),
      // _buildAccountOption(title: 'My Addresses', onTap: () {}),
      // _buildAccountOption(title: 'Change Email or Password', onTap: () {}),
    ];
  }

  Widget _buildAccountOption({
    required String title,
    required VoidCallback onTap,
    String? trailingText,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.2),
                spreadRadius: 1,
                blurRadius: 5,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Row(
                children: [
                  if (trailingText != null)
                    Text(
                      trailingText,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[600],
                      ),
                    ),
                  const Icon(Icons.arrow_forward_ios, size: 18, color: Colors.grey),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
