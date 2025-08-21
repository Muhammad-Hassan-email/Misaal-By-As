import 'package:flutter/material.dart';
import 'package:misaalbyas/routes/routes_name.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: Colors.white),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Misaal By As', style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: Colors.black)),
                const SizedBox(height: 10),
                const Text('Menu', style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: Colors.black)),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.receipt, color: Colors.black),
            title: const Text("Order History Screen", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, orderscreen);
            },
          ),
          // ListTile(
          //   leading: const Icon(Icons.settings, color: Colors.black),
          //   title: const Text("Settings", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
          //   onTap: () {
          //     Navigator.pop(context);
          //     Navigator.pushNamed(context, orderscreen); // You can update this to settingsscreen if needed
          //   },
          // ),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.black),
            title: const Text("Logout", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
            onTap: () {
              Navigator.pop(context);
              _showLogoutConfirmationDialog(context);
            },
          ),
        ],
      ),
    );
  }

  void _showLogoutConfirmationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Confirm Logout"),
        content: const Text("Are you sure you want to log out?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // Add your logout logic here
              // Example: context.read<AuthCubit>().logout();
            },
            child: const Text("Logout"),
          ),
        ],
      ),
    );
  }
}
