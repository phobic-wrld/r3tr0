import 'dart:convert';
import 'package:http/http.dart' as http;

class PaymentService {
  // Replace with your server URL (ngrok or local)
  final String serverUrl = 'https://077c-41-139-172-215.ngrok-free.app';

  Future<Map<String, dynamic>> initiatePayment({
    required String phone,
    required double amount,
    required String orderId,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$serverUrl/api/payments/stkpush'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'phone': phone,
          'amount': amount,
          'orderId': orderId,
        }),
      );

      if (response.statusCode == 200) {
        // Optionally, parse the server response
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'message': data['message'] ??
              'STK Push initiated successfully' // use server message if available
        };
      } else {
        return {
          'success': false,
          'message': 'Failed to initiate payment: ${response.body}'
        };
      }
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }
}
