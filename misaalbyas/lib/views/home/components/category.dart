import 'package:flutter/material.dart';

class CategoryListWidget extends StatelessWidget {
  final List<String> categories;

  const CategoryListWidget({super.key, required this.categories});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8),
            child: Text(
              categories[index],
              style: TextStyle(
                fontWeight: index == 0 ? FontWeight.bold : FontWeight.normal,
                decoration: index == 0 ? TextDecoration.underline : null,
              ),
            ),
          );
        },
      ),
    );
  }
}
