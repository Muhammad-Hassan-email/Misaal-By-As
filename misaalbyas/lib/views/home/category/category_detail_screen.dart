// lib/views/category/category_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:misaalbyas/data/model/menu_model.dart';

class CategoryDetailScreen extends StatelessWidget {
  final MenuItemModel category;

  const CategoryDetailScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(category.title)),
      body: Center(
        child: Text(
          "Display products for category: ${category.title}",
          style: const TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
