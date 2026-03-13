import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/product.dart';
import '../services/product_service.dart';
import 'payment_page.dart'; // Import PaymentPage

class CartPage extends StatefulWidget {
  final Map<String, int> cartItems; // Receive cart from MainLayout
  const CartPage({super.key, required this.cartItems});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final ProductService _productService = ProductService();

  double _calculateTotal(List<Product> products) {
    double total = 0;
    for (var product in products) {
      final qty = widget.cartItems[product.id] ?? 0;
      total += product.price * qty;
    }
    return total;
  }

  void _proceedToPayment(List<Product> products) async {
    if (widget.cartItems.isEmpty) return;

    // Get current user
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login to place an order')),
      );
      return;
    }

    // Filter only products that are in cart
    final cartProducts = products
        .where((p) => widget.cartItems.containsKey(p.id))
        .toList();

    final totalAmount = _calculateTotal(products);
    final orderId = "ORD${DateTime.now().millisecondsSinceEpoch}";

    // Create a list of cart items with product details for the order
    final orderItems = cartProducts.map((product) {
      return {
        'id': product.id,
        'name': product.name,
        'price': product.price,
        'quantity': widget.cartItems[product.id] ?? 1,
        'imageUrl': product.imageUrl,
      };
    }).toList();

    // Navigate to PaymentPage with products and userId
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PaymentPage(
          amount: totalAmount,
          orderId: orderId,
          products: orderItems,
          userId: user.uid,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cart')),
      body: StreamBuilder<List<Product>>(
        stream: _productService.getProductsStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final products = snapshot.data ?? [];
          final cartProducts = products
              .where((p) => widget.cartItems.containsKey(p.id))
              .toList();

          if (cartProducts.isEmpty) {
            return const Center(child: Text('Your cart is empty.'));
          }

          final totalPrice = _calculateTotal(products);

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  itemCount: cartProducts.length,
                  itemBuilder: (context, index) {
                    final product = cartProducts[index];
                    final quantity = widget.cartItems[product.id] ?? 1;

                    return ListTile(
                      leading: product.imageUrl.isNotEmpty
                          ? Image.network(product.imageUrl, width: 50)
                          : const Icon(Icons.image),
                      title: Text(product.name),
                      subtitle: Text(
                        'Price: KES ${product.price} x $quantity = KES ${product.price * quantity}',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove),
                            onPressed: () {
                              setState(() {
                                if (widget.cartItems[product.id]! > 1) {
                                  widget.cartItems[product.id] =
                                      widget.cartItems[product.id]! - 1;
                                } else {
                                  widget.cartItems.remove(product.id);
                                }
                              });
                            },
                          ),
                          Text('$quantity'),
                          IconButton(
                            icon: const Icon(Icons.add),
                            onPressed: () {
                              setState(() {
                                widget.cartItems.update(
                                  product.id,
                                  (value) => value + 1,
                                  ifAbsent: () => 1,
                                );
                              });
                            },
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  children: [
                    Text(
                      'Total: KES ${totalPrice.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () => _proceedToPayment(products),
                        child: const Text('Proceed to Payment'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
