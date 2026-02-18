import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/order.dart' as my_order;

class OrderService {
  final CollectionReference ordersCollection = FirebaseFirestore.instance
      .collection('orders');

  // Real-time stream of all orders (for admin)
  Stream<List<my_order.Order>> getAllOrdersStream() {
    return ordersCollection.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => my_order.Order.fromDocument(doc))
          .toList();
    });
  }

  // Real-time stream of user orders
  Stream<List<my_order.Order>> getUserOrdersStream(String userId) {
    return ordersCollection
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => my_order.Order.fromDocument(doc))
              .toList(),
        );
  }

  // Update order status (admin)
  Future<void> updateOrderStatus(String orderId, String status) async {
    await ordersCollection.doc(orderId).update({'status': status});
  }

  // Create new order
  Future<void> createOrder(my_order.Order order) async {
    await ordersCollection.add(order.toMap());
  }
}
