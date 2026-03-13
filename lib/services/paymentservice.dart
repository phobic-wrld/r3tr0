import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class PaymentService {
  // Make server URL configurable - use different defaults for debug/release
  // For production, you would typically use environment variables or config files
  String get serverUrl {
    if (kDebugMode) {
      return _serverUrl;
    }
    return _serverUrl;
  }

  // Default to empty string, should be set before use
  // In production, this should come from environment variables or config
  static String _serverUrl = 'https://9ec0-41-139-172-215.ngrok-free.app';

  // Allow setting the server URL dynamically (useful when ngrok changes)
  static void setServerUrl(String url) {
    _serverUrl = url;
  }

  Future<Map<String, dynamic>> initiatePayment({
    required String phone,
    required double amount,
    required String orderId,
    required List<Map<String, dynamic>> products,
    String? userId,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$serverUrl/api/payments/stkpush'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'phone': phone,
          'amount': amount,
          'orderId': orderId,
          'products': products,
          'userId': userId, // Include userId for Order model compatibility
        }),
      );

      if (response.statusCode == 200) {
        // Optionally, parse the server response
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'message':
              data['message'] ??
              'STK Push initiated successfully', // use server message if available
        };
      } else {
        return {
          'success': false,
          'message': 'Failed to initiate payment: ${response.body}',
        };
      }
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }
}
