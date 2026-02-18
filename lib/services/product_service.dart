import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product.dart';

class ProductService {
  final CollectionReference _productsRef = FirebaseFirestore.instance
      .collection('products');

  // Listen to all products (real-time)
  Stream<List<Product>> getProductsStream() {
    return _productsRef
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) =>
                    Product.fromMap(doc.id, doc.data() as Map<String, dynamic>),
              )
              .toList(),
        );
  }

  // Add product
  Future<void> addProduct(Product product) async {
    await _productsRef.add(product.toMap());
  }

  // Update product
  Future<void> updateProduct(Product product) async {
    await _productsRef.doc(product.id).update(product.toMap());
  }

  // Delete product
  Future<void> deleteProduct(String productId) async {
    await _productsRef.doc(productId).delete();
  }
}
