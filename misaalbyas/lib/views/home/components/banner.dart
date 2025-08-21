import 'package:flutter/material.dart';

class BannerWidget extends StatelessWidget {
  const BannerWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    final bannerHeight = screenHeight * 0.25; // 25% of screen height
    final fontSize = screenWidth < 400 ? 22 : 28; // Adaptive font size

    return Container(
      width: double.infinity,
      height: bannerHeight,
      decoration: BoxDecoration(
        image: const DecorationImage(
          image: AssetImage("assets/images/clothe_1.jpeg"),
          fit: BoxFit.cover,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            "30% Off\nfor New Users",
            style: TextStyle(
              fontSize: fontSize.toDouble(),
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
