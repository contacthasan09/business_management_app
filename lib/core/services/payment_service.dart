// lib/core/services/payment_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/payment.dart';
import '../../config/env.dart';

class PaymentService {
  // Stripe Payment Integration
  static Future<String?> createStripePaymentIntent({
    required int amount,
    required String currency,
    String? customerEmail,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('https://api.stripe.com/v1/payment_intents'),
        headers: {
          'Authorization': 'Bearer ${Env.stripeSecretKey}',
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: {
          'amount': amount.toString(),
          'currency': currency,
          'payment_method_types[]': 'card',
          if (customerEmail != null) 'receipt_email': customerEmail,
          if (metadata != null)
            'metadata': jsonEncode(metadata),
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['client_secret'];
      } else {
        throw Exception('Failed to create payment intent: ${response.body}');
      }
    } catch (e) {
      throw Exception('Stripe API error: $e');
    }
  }

  static Future<Map<String, dynamic>> confirmStripePayment({
    required String paymentIntentId,
    required String paymentMethodId,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('https://api.stripe.com/v1/payment_intents/$paymentIntentId/confirm'),
        headers: {
          'Authorization': 'Bearer ${Env.stripeSecretKey}',
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: {
          'payment_method': paymentMethodId,
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Payment confirmation failed: ${response.body}');
      }
    } catch (e) {
      throw Exception('Stripe confirmation error: $e');
    }
  }

  static Future<Map<String, dynamic>> getStripePayment(String paymentIntentId) async {
    try {
      final response = await http.get(
        Uri.parse('https://api.stripe.com/v1/payment_intents/$paymentIntentId'),
        headers: {
          'Authorization': 'Bearer ${Env.stripeSecretKey}',
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to get payment: ${response.body}');
      }
    } catch (e) {
      throw Exception('Stripe API error: $e');
    }
  }

  // PayPal Payment Integration (Simulated)
  static Future<Map<String, dynamic>> createPayPalPayment({
    required double amount,
    required String currency,
    required String invoiceNumber,
    String? returnUrl,
    String? cancelUrl,
  }) async {
    // This is a simulated PayPal payment
    // In production, use PayPal SDK
    await Future.delayed(Duration(seconds: 1));

    return {
      'paymentId': 'PAYPAL-${DateTime.now().millisecondsSinceEpoch}',
      'status': 'created',
      'links': [
        {
          'href': 'https://sandbox.paypal.com/checkoutnow?token=EC-${DateTime.now().millisecondsSinceEpoch}',
          'rel': 'approve',
          'method': 'GET',
        }
      ],
    };
  }

  static Future<Map<String, dynamic>> executePayPalPayment(String paymentId) async {
    // Simulated payment execution
    await Future.delayed(Duration(seconds: 2));

    return {
      'paymentId': paymentId,
      'status': 'completed',
      'transactionId': 'TXN-${DateTime.now().millisecondsSinceEpoch}',
      'amount': 100.0,
      'currency': 'USD',
      'timestamp': DateTime.now().toIso8601String(),
    };
  }

  // Cash Payment Processing
  static Payment createCashPayment({
    required String invoiceId,
    required double amount,
    String? receiptNumber,
    String? notes,
  }) {
    return Payment(
      id: 'CASH-${DateTime.now().millisecondsSinceEpoch}',
      invoiceId: invoiceId,
      amount: amount,
      method: PaymentMethod.cash,
      transactionId: receiptNumber,
      notes: notes,
      paymentDate: DateTime.now(),
      createdAt: DateTime.now(),
    );
  }

  // Bank Transfer Payment Processing
  static Payment createBankTransferPayment({
    required String invoiceId,
    required double amount,
    required String referenceNumber,
    required String bankName,
    String? notes,
  }) {
    return Payment(
      id: 'BANK-${DateTime.now().millisecondsSinceEpoch}',
      invoiceId: invoiceId,
      amount: amount,
      method: PaymentMethod.bankTransfer,
      transactionId: referenceNumber,
      notes: '$notes\nBank: $bankName',
      paymentDate: DateTime.now(),
      createdAt: DateTime.now(),
    );
  }

  // Payment Validation
  static bool validatePaymentAmount(double amount, double invoiceBalance) {
    if (amount <= 0) return false;
    if (amount > invoiceBalance * 1.1) return false; // Allow 10% overpayment
    return true;
  }

  static String generateReceiptNumber() {
    final now = DateTime.now();
    return 'RCPT-${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-${now.millisecondsSinceEpoch.toString().substring(8)}';
  }

  // Payment Reconciliation
  static Map<String, dynamic> reconcilePayments(List<Payment> payments) {
    final totalAmount = payments.fold(0.0, (sum, payment) => sum + payment.amount);
    final byMethod = <PaymentMethod, double>{};
    final byDate = <String, double>{};

    for (var payment in payments) {
      // Group by payment method
      byMethod[payment.method] = (byMethod[payment.method] ?? 0) + payment.amount;
      
      // Group by date
      final dateKey = '${payment.paymentDate.year}-${payment.paymentDate.month.toString().padLeft(2, '0')}-${payment.paymentDate.day.toString().padLeft(2, '0')}';
      byDate[dateKey] = (byDate[dateKey] ?? 0) + payment.amount;
    }

    return {
      'totalAmount': totalAmount,
      'paymentCount': payments.length,
      'byMethod': byMethod,
      'byDate': byDate,
      'averagePayment': payments.isNotEmpty ? totalAmount / payments.length : 0,
      'latestPayment': payments.isNotEmpty ? payments.last.paymentDate : null,
    };
  }
}