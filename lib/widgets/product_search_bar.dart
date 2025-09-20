import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/product_controller.dart';

class ProductSearchBar extends StatelessWidget {
  final bool isMobile;

  const ProductSearchBar({
    super.key,
    this.isMobile = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: isMobile ? null : 300,
      height: isMobile ? 36 : 40,
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: TextField(
        onChanged: (value) {
          Get.find<ProductController>().searchProducts(value);
        },
        decoration: InputDecoration(
          hintText: isMobile ? 'Rechercher...' : 'Search group...',
          hintStyle: const TextStyle(
            color: Color(0xFF9CA3AF),
            fontSize: 14,
          ),
          prefixIcon: Icon(
            Icons.search,
            color: const Color(0xFF9CA3AF),
            size: isMobile ? 18 : 20,
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(
            horizontal: 12,
            vertical: isMobile ? 8 : 8,
          ),
        ),
      ),
    );
  }
}
