import 'package:flutter/material.dart';

class ProductCard extends StatelessWidget {
  final String name;
  final String price;
  final String imagePath; // ← you might want to use this soon

  const ProductCard({
    super.key,
    required this.name,
    required this.price,
    required this.imagePath,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 160,               // ← give it fixed width if horizontal list
      margin: const EdgeInsets.only(right: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE63946),
          width: 1.2,           // slightly thinner = cheaper
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          // Image / placeholder - marked const
          _ProductImagePlaceholder(),

          Padding(
            padding: EdgeInsets.all(12),
            child: _ProductInfo(),
          ),
        ],
      ),
    );
  }
}

class _ProductImagePlaceholder extends StatelessWidget {
  const _ProductImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: const Icon(
        Icons.motorcycle,
        color: Color(0xFFE63946),
        size: 48,
      ),
    );
  }
}

class _ProductInfo extends StatelessWidget {
  const _ProductInfo();

  @override
  Widget build(BuildContext context) {
    // You'll pass name & price from parent later
    // For now keeping your original style
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Sample Product", // ← replace with widget param later
          style: const TextStyle(
            color: Color(0xFFF5F5DC),
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 8),
        Text(
          "KSh 1,250", // ← replace
          style: const TextStyle(
            color: Color(0xFFE63946),
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}