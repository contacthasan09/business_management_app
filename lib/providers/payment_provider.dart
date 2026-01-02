// lib/providers/payment_provider.dart
import 'package:flutter/material.dart';
import '../core/models/payment.dart';
import '../core/services/database_service.dart';
import '../core/services/payment_service.dart';

class PaymentProvider extends ChangeNotifier {
  List<Payment> _payments = [];
  bool _isLoading = false;
  String? _error;

  List<Payment> get payments => _payments;
  bool get isLoading => _isLoading;
  String? get error => _error;

  PaymentProvider() {
    loadPayments();
  }

  Future<void> loadPayments() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      // Load payments from database
      // Note: DatabaseService doesn't have getAllPayments yet
      // For now, we'll load from invoice payments
      _payments = [];
      
      // Sort payments by date (newest first)
      _payments.sort((a, b) => b.paymentDate.compareTo(a.paymentDate));
    } catch (e) {
      _error = 'Failed to load payments: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> recordPayment(Payment payment) async {
    try {
      _isLoading = true;
      notifyListeners();

      await DatabaseService.savePayment(payment);
      _payments.insert(0, payment);
      _sortPayments();
      
      _error = null;
    } catch (e) {
      _error = 'Failed to record payment: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Payment?> processStripePayment({
    required String invoiceId,
    required double amount,
    required String cardToken,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      // Create payment intent
      final clientSecret = await PaymentService.createStripePaymentIntent(
        amount: (amount * 100).toInt(),
        currency: 'usd',
        metadata: metadata,
      );

      // Confirm payment (in production, use Stripe SDK)
      // This is simplified - in production, use Stripe's PaymentSheet
      await Future.delayed(Duration(seconds: 2)); // Simulate payment processing

      final payment = Payment(
        id: 'stripe_${DateTime.now().millisecondsSinceEpoch}',
        invoiceId: invoiceId,
        amount: amount,
        method: PaymentMethod.stripe,
        transactionId: 'pi_${DateTime.now().millisecondsSinceEpoch}',
        notes: 'Stripe payment processed',
        paymentDate: DateTime.now(),
        createdAt: DateTime.now(),
        stripePaymentId: 'pi_${DateTime.now().millisecondsSinceEpoch}',
      );

      await recordPayment(payment);
      return payment;
    } catch (e) {
      _error = 'Stripe payment failed: $e';
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Payment?> processCashPayment({
    required String invoiceId,
    required double amount,
    String? receiptNumber,
    String? notes,
  }) async {
    try {
      final payment = PaymentService.createCashPayment(
        invoiceId: invoiceId,
        amount: amount,
        receiptNumber: receiptNumber,
        notes: notes,
      );

      await recordPayment(payment);
      return payment;
    } catch (e) {
      _error = 'Cash payment failed: $e';
      return null;
    }
  }

  Future<Payment?> processBankTransferPayment({
    required String invoiceId,
    required double amount,
    required String referenceNumber,
    required String bankName,
    String? notes,
  }) async {
    try {
      final payment = PaymentService.createBankTransferPayment(
        invoiceId: invoiceId,
        amount: amount,
        referenceNumber: referenceNumber,
        bankName: bankName,
        notes: notes,
      );

      await recordPayment(payment);
      return payment;
    } catch (e) {
      _error = 'Bank transfer failed: $e';
      return null;
    }
  }

  List<Payment> getPaymentsByInvoice(String invoiceId) {
    return _payments
        .where((payment) => payment.invoiceId == invoiceId)
        .toList();
  }

  List<Payment> getPaymentsByMethod(PaymentMethod method) {
    return _payments
        .where((payment) => payment.method == method)
        .toList();
  }

  List<Payment> getPaymentsByDateRange(DateTime start, DateTime end) {
    return _payments
        .where((payment) =>
            payment.paymentDate.isAfter(start) &&
            payment.paymentDate.isBefore(end))
        .toList();
  }

  Map<String, dynamic> getPaymentStats() {
    final totalAmount = _payments.fold(0.0, (sum, payment) => sum + payment.amount);
    
    final byMethod = <PaymentMethod, double>{};
    final byMonth = <String, double>{};

    for (var payment in _payments) {
      // Group by payment method
      byMethod[payment.method] = (byMethod[payment.method] ?? 0) + payment.amount;
      
      // Group by month
      final monthKey = '${payment.paymentDate.year}-${payment.paymentDate.month.toString().padLeft(2, '0')}';
      byMonth[monthKey] = (byMonth[monthKey] ?? 0) + payment.amount;
    }

    // Calculate average payment
    final averagePayment = _payments.isNotEmpty
        ? totalAmount / _payments.length
        : 0;

    // Get latest payment
    final latestPayment = _payments.isNotEmpty
        ? _payments.first.paymentDate
        : null;

    return {
      'totalPayments': _payments.length,
      'totalAmount': totalAmount,
      'averagePayment': averagePayment,
      'byMethod': byMethod,
      'byMonth': byMonth,
      'latestPayment': latestPayment,
    };
  }

List<Map<String, dynamic>> getMonthlyPaymentTrend() {
  final stats = getPaymentStats();
  final byMonth = stats['byMonth'] as Map<String, double>;

  final months = byMonth.entries.map((entry) {
    final parts = entry.key.split('-');
    final year = int.parse(parts[0]);
    final month = int.parse(parts[1]);

    return {
      'month': '$month/$year',
      'amount': entry.value,
      'year': year,
      'monthNumber': month,
    };
  }).toList();

  months.sort((a, b) {
    final aYear = a['year'] as int;
    final bYear = b['year'] as int;
    if (aYear != bYear) {
      return bYear.compareTo(aYear);
    }
    final aMonth = a['monthNumber'] as int;
    final bMonth = b['monthNumber'] as int;
    return bMonth.compareTo(aMonth);
  });

  return months.take(6).toList(); // Last 6 months
}


  void _sortPayments() {
    _payments.sort((a, b) => b.paymentDate.compareTo(a.paymentDate));
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}