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

  // Add product - returns the document ID
  Future<String> addProduct(Product product) async {
    // Create a new document reference with auto-generated ID
    DocumentReference docRef = _productsRef.doc();
    
    // Set the product data with the document ID
    await docRef.set({
      'id': docRef.id,
      'name': product.name,
      'description': product.description,
      'price': product.price,
      'stock': product.stock,
      'imageUrl': product.imageUrl,
      'isExclusive': product.isExclusive,
      'isLocked': product.isLocked,
      'createdAt': FieldValue.serverTimestamp(),
    });
    
    return docRef.id;
  }

  // Update product
  Future<void> updateProduct(Product product) async {
    await _productsRef.doc(product.id).update({
      'name': product.name,
      'description': product.description,
      'price': product.price,
      'stock': product.stock,
      'imageUrl': product.imageUrl,
      'isExclusive': product.isExclusive,
      'isLocked': product.isLocked,
    });
  }

  // Delete product
  Future<void> deleteProduct(String productId) async {
    await _productsRef.doc(productId).delete();
  }
}
