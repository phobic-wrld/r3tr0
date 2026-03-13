import 'package:flutter/material.dart';
import '../services/paymentservice.dart';

class PaymentPage extends StatefulWidget {
  final double amount;
  final String orderId;
  final List<Map<String, dynamic>> products;
  final String? userId;

  const PaymentPage({
    super.key, 
    required this.amount, 
    required this.orderId,
    required this.products,
    this.userId,
  });

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  final PaymentService paymentService = PaymentService();
  final TextEditingController phoneController = TextEditingController();
  bool _isLoading = false;

  void _pay() async {
    if (phoneController.text.isEmpty) return;

    setState(() => _isLoading = true);

    final result = await paymentService.initiatePayment(
      phone: phoneController.text,
      amount: widget.amount,
      orderId: widget.orderId,
      products: widget.products,
      userId: widget.userId,
    );

    if (!mounted) return;

    setState(() => _isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result['message'] ?? 'Payment result unknown'),
        backgroundColor: (result['success'] ?? false) ? Colors.green : Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Payment')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Phone Number'),
            ),
            const SizedBox(height: 16),
            Text(
              'Amount to pay: KES ${widget.amount.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _pay,
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Pay Now'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
