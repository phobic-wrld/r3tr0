import 'package:flutter/material.dart';
import '../services/order_service.dart';
import '../models/order.dart' as my_order;

class AdminOrdersPage extends StatelessWidget {
  final OrderService orderService = OrderService();

  AdminOrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Orders & Delivery Status')),
      body: StreamBuilder<List<my_order.Order>>(
        stream: orderService.getAllOrdersStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          }

          final orders = snapshot.data ?? [];

          if (orders.isEmpty) {
            return const Center(child: Text('No orders yet.'));
          }

          return ListView.builder(
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                elevation: 3,
                child: ListTile(
                  title: Text('Order #${order.id}'),
                  subtitle: Text('Status: ${order.status}'),
                  trailing: DropdownButton<String>(
                    value: order.status,
                    items: const [
                      DropdownMenuItem(
                          value: 'pending', child: Text('Pending')),
                      DropdownMenuItem(
                          value: 'shipped', child: Text('Shipped')),
                      DropdownMenuItem(
                          value: 'delivered', child: Text('Delivered')),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        orderService.updateOrderStatus(order.id, value);
                      }
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
