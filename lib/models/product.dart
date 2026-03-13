import 'package:cloud_firestore/cloud_firestore.dart';

class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final int stock;
  final String imageUrl;
  final bool isExclusive;
  final bool isLocked;
  final DateTime? createdAt;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.stock,
    required this.imageUrl,
    this.isExclusive = false,
    this.isLocked = false,
    this.createdAt,
  });

  /// Create a Product from Firestore map
  factory Product.fromMap(String id, Map<String, dynamic> map) {
    return Product(
      id: id,
      name: map['name'] as String? ?? '',
      description: map['description'] as String? ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      stock: (map['stock'] as int?) ?? 0,
      imageUrl: map['imageUrl'] as String? ?? '',
      isExclusive: map['isExclusive'] as bool? ?? false,
      isLocked: map['isLocked'] as bool? ?? false,
      createdAt: map['createdAt'] != null 
          ? (map['createdAt'] as Timestamp).toDate() 
          : null,
    );
  }

  /// Convert Product to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'price': price,
      'stock': stock,
      'imageUrl': imageUrl,
      'isExclusive': isExclusive,
      'isLocked': isLocked,
      'createdAt': createdAt ?? FieldValue.serverTimestamp(),
    };
  }
}
