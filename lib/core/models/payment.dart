// lib/core/models/payment.dart
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

part 'payment.g.dart';

@HiveType(typeId: 6)
enum PaymentMethod {
  @HiveField(0)
  cash,
  
  @HiveField(1)
  cashOnDelivery,
  
  @HiveField(2)
  creditCard,
  
  @HiveField(3)
  bankTransfer,
  
  @HiveField(4)
  stripe,
  
  @HiveField(5)
  paypal,
  
  @HiveField(6)
  other,
  
  // Add extension-like methods directly in the enum
}

// Extension method to add helper functions to PaymentMethod enum
extension PaymentMethodExtension on PaymentMethod {
  String get formattedMethod {
    switch (this) {
      case PaymentMethod.cash:
        return 'Cash';
      case PaymentMethod.cashOnDelivery:
        return 'Cash on Delivery';
      case PaymentMethod.creditCard:
        return 'Credit Card';
      case PaymentMethod.bankTransfer:
        return 'Bank Transfer';
      case PaymentMethod.stripe:
        return 'Stripe';
      case PaymentMethod.paypal:
        return 'PayPal';
      case PaymentMethod.other:
        return 'Other';
    }
  }

  IconData get methodIcon {
    switch (this) {
      case PaymentMethod.cash:
        return Icons.money;
      case PaymentMethod.cashOnDelivery:
        return Icons.local_shipping;
      case PaymentMethod.creditCard:
        return Icons.credit_card;
      case PaymentMethod.bankTransfer:
        return Icons.account_balance;
      case PaymentMethod.stripe:
        return Icons.payment;
      case PaymentMethod.paypal:
        return Icons.paypal;
      case PaymentMethod.other:
        return Icons.more_horiz;
    }
  }

  Color get methodColor {
    switch (this) {
      case PaymentMethod.cash:
        return Colors.green;
      case PaymentMethod.cashOnDelivery:
        return Colors.orange;
      case PaymentMethod.creditCard:
        return Colors.blue;
      case PaymentMethod.bankTransfer:
        return Colors.purple;
      case PaymentMethod.stripe:
        return Colors.deepPurple;
      case PaymentMethod.paypal:
        return Colors.blue[800]!;
      case PaymentMethod.other:
        return Colors.grey;
    }
  }
}

@HiveType(typeId: 5)
class Payment {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String invoiceId;
  
  @HiveField(2)
  final double amount;
  
  @HiveField(3)
  final PaymentMethod method;
  
  @HiveField(4)
  final String? transactionId;
  
  @HiveField(5)
  final String? notes;
  
  @HiveField(6)
  final DateTime paymentDate;
  
  @HiveField(7)
  final DateTime createdAt;
  
  @HiveField(8)
  final String? stripePaymentId;
  
  @HiveField(9)
  final String? paypalPaymentId;
  
  @HiveField(10)
  final String? bankReference;
  
  @HiveField(11)
  final String? receiptNumber;
  
  @HiveField(12)
  final bool isReconciled;

  Payment({
    required this.id,
    required this.invoiceId,
    required this.amount,
    required this.method,
    this.transactionId,
    this.notes,
    required this.paymentDate,
    required this.createdAt,
    this.stripePaymentId,
    this.paypalPaymentId,
    this.bankReference,
    this.receiptNumber,
    this.isReconciled = false,
  });

  Payment copyWith({
    String? id,
    String? invoiceId,
    double? amount,
    PaymentMethod? method,
    String? transactionId,
    String? notes,
    DateTime? paymentDate,
    DateTime? createdAt,
    String? stripePaymentId,
    String? paypalPaymentId,
    String? bankReference,
    String? receiptNumber,
    bool? isReconciled,
  }) {
    return Payment(
      id: id ?? this.id,
      invoiceId: invoiceId ?? this.invoiceId,
      amount: amount ?? this.amount,
      method: method ?? this.method,
      transactionId: transactionId ?? this.transactionId,
      notes: notes ?? this.notes,
      paymentDate: paymentDate ?? this.paymentDate,
      createdAt: createdAt ?? this.createdAt,
      stripePaymentId: stripePaymentId ?? this.stripePaymentId,
      paypalPaymentId: paypalPaymentId ?? this.paypalPaymentId,
      bankReference: bankReference ?? this.bankReference,
      receiptNumber: receiptNumber ?? this.receiptNumber,
      isReconciled: isReconciled ?? this.isReconciled,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'invoiceId': invoiceId,
      'amount': amount,
      'method': method.index,
      'transactionId': transactionId,
      'notes': notes,
      'paymentDate': paymentDate.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'stripePaymentId': stripePaymentId,
      'paypalPaymentId': paypalPaymentId,
      'bankReference': bankReference,
      'receiptNumber': receiptNumber,
      'isReconciled': isReconciled,
    };
  }

  factory Payment.fromMap(Map<String, dynamic> map) {
    return Payment(
      id: map['id'],
      invoiceId: map['invoiceId'],
      amount: map['amount'],
      method: PaymentMethod.values[map['method']],
      transactionId: map['transactionId'],
      notes: map['notes'],
      paymentDate: DateTime.parse(map['paymentDate']),
      createdAt: DateTime.parse(map['createdAt']),
      stripePaymentId: map['stripePaymentId'],
      paypalPaymentId: map['paypalPaymentId'],
      bankReference: map['bankReference'],
      receiptNumber: map['receiptNumber'],
      isReconciled: map['isReconciled'] ?? false,
    );
  }

  // Keep these getters in Payment class too for backward compatibility
  String get formattedMethod => method.formattedMethod;

  IconData get methodIcon => method.methodIcon;

  Color get methodColor => method.methodColor;

  String get formattedDate {
    final now = DateTime.now();
    final difference = now.difference(paymentDate);
    
    if (difference.inSeconds < 60) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      final day = paymentDate.day.toString().padLeft(2, '0');
      final month = paymentDate.month.toString().padLeft(2, '0');
      final year = paymentDate.year.toString();
      return '$day/$month/$year';
    }
  }

  String get detailedDate {
    final day = paymentDate.day.toString().padLeft(2, '0');
    final month = paymentDate.month.toString().padLeft(2, '0');
    final year = paymentDate.year.toString();
    final hour = paymentDate.hour.toString().padLeft(2, '0');
    final minute = paymentDate.minute.toString().padLeft(2, '0');
    return '$day/$month/$year $hour:$minute';
  }

  bool get isOnlinePayment {
    return method == PaymentMethod.stripe ||
           method == PaymentMethod.paypal ||
           method == PaymentMethod.creditCard;
  }

  bool get isCashPayment {
    return method == PaymentMethod.cash ||
           method == PaymentMethod.cashOnDelivery;
  }

  bool get hasReferenceNumber {
    return transactionId != null ||
           stripePaymentId != null ||
           paypalPaymentId != null ||
           bankReference != null ||
           receiptNumber != null;
  }

  String? get primaryReference {
    if (stripePaymentId != null) return stripePaymentId;
    if (paypalPaymentId != null) return paypalPaymentId;
    if (bankReference != null) return bankReference;
    if (receiptNumber != null) return receiptNumber;
    if (transactionId != null) return transactionId;
    return null;
  }

  // Validation methods
  bool isValid() {
    return amount > 0 && paymentDate.isBefore(DateTime.now().add(Duration(days: 1)));
  }

  bool isDuplicate(List<Payment> existingPayments) {
    return existingPayments.any((p) =>
        p.amount == amount &&
        p.paymentDate.difference(paymentDate).inMinutes.abs() < 5 &&
        p.method == method);
  }

  // Static methods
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
      receiptNumber: receiptNumber,
      notes: notes,
      paymentDate: DateTime.now(),
      createdAt: DateTime.now(),
    );
  }

  static Payment createStripePayment({
    required String invoiceId,
    required double amount,
    required String stripePaymentId,
    String? notes,
  }) {
    return Payment(
      id: 'STRIPE-${DateTime.now().millisecondsSinceEpoch}',
      invoiceId: invoiceId,
      amount: amount,
      method: PaymentMethod.stripe,
      stripePaymentId: stripePaymentId,
      notes: notes,
      paymentDate: DateTime.now(),
      createdAt: DateTime.now(),
    );
  }

  static Payment createPayPalPayment({
    required String invoiceId,
    required double amount,
    required String paypalPaymentId,
    String? notes,
  }) {
    return Payment(
      id: 'PAYPAL-${DateTime.now().millisecondsSinceEpoch}',
      invoiceId: invoiceId,
      amount: amount,
      method: PaymentMethod.paypal,
      paypalPaymentId: paypalPaymentId,
      notes: notes,
      paymentDate: DateTime.now(),
      createdAt: DateTime.now(),
    );
  }

  static Payment createBankTransferPayment({
    required String invoiceId,
    required double amount,
    required String bankReference,
    String? notes,
  }) {
    return Payment(
      id: 'BANK-${DateTime.now().millisecondsSinceEpoch}',
      invoiceId: invoiceId,
      amount: amount,
      method: PaymentMethod.bankTransfer,
      bankReference: bankReference,
      notes: notes,
      paymentDate: DateTime.now(),
      createdAt: DateTime.now(),
    );
  }

  static Payment createCreditCardPayment({
    required String invoiceId,
    required double amount,
    required String transactionId,
    String? notes,
  }) {
    return Payment(
      id: 'CC-${DateTime.now().millisecondsSinceEpoch}',
      invoiceId: invoiceId,
      amount: amount,
      method: PaymentMethod.creditCard,
      transactionId: transactionId,
      notes: notes,
      paymentDate: DateTime.now(),
      createdAt: DateTime.now(),
    );
  }

  static Payment createCashOnDeliveryPayment({
    required String invoiceId,
    required double amount,
    String? receiptNumber,
    String? notes,
  }) {
    return Payment(
      id: 'COD-${DateTime.now().millisecondsSinceEpoch}',
      invoiceId: invoiceId,
      amount: amount,
      method: PaymentMethod.cashOnDelivery,
      receiptNumber: receiptNumber,
      notes: notes,
      paymentDate: DateTime.now(),
      createdAt: DateTime.now(),
    );
  }

  // JSON serialization
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'invoiceId': invoiceId,
      'amount': amount,
      'method': method.name,
      'transactionId': transactionId,
      'notes': notes,
      'paymentDate': paymentDate.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'stripePaymentId': stripePaymentId,
      'paypalPaymentId': paypalPaymentId,
      'bankReference': bankReference,
      'receiptNumber': receiptNumber,
      'isReconciled': isReconciled,
    };
  }

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      id: json['id'],
      invoiceId: json['invoiceId'],
      amount: json['amount'],
      method: PaymentMethod.values.firstWhere(
        (e) => e.name == json['method'],
        orElse: () => PaymentMethod.other,
      ),
      transactionId: json['transactionId'],
      notes: json['notes'],
      paymentDate: DateTime.parse(json['paymentDate']),
      createdAt: DateTime.parse(json['createdAt']),
      stripePaymentId: json['stripePaymentId'],
      paypalPaymentId: json['paypalPaymentId'],
      bankReference: json['bankReference'],
      receiptNumber: json['receiptNumber'],
      isReconciled: json['isReconciled'] ?? false,
    );
  }

  @override
  String toString() {
    return 'Payment(id: $id, invoiceId: $invoiceId, amount: $amount, method: $method, date: $paymentDate)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Payment &&
        other.id == id &&
        other.invoiceId == invoiceId &&
        other.amount == amount &&
        other.method == method &&
        other.paymentDate == paymentDate;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        invoiceId.hashCode ^
        amount.hashCode ^
        method.hashCode ^
        paymentDate.hashCode;
  }
}

// Payment Statistics
class PaymentStats {
  final double totalAmount;
  final int paymentCount;
  final Map<PaymentMethod, double> amountByMethod;
  final Map<PaymentMethod, int> countByMethod;
  final DateTimeRange? dateRange;
  final double averagePayment;
  final double maxPayment;
  final double minPayment;

  PaymentStats({
    required this.totalAmount,
    required this.paymentCount,
    required this.amountByMethod,
    required this.countByMethod,
    this.dateRange,
    required this.averagePayment,
    required this.maxPayment,
    required this.minPayment,
  });

  factory PaymentStats.fromPayments(List<Payment> payments, {DateTimeRange? range}) {
    if (payments.isEmpty) {
      return PaymentStats(
        totalAmount: 0,
        paymentCount: 0,
        amountByMethod: {},
        countByMethod: {},
        averagePayment: 0,
        maxPayment: 0,
        minPayment: 0,
      );
    }

    final filteredPayments = range != null
        ? payments.where((p) =>
            p.paymentDate.isAfter(range.start) &&
            p.paymentDate.isBefore(range.end))
        : payments;

    final totalAmount = filteredPayments.fold(0.0, (sum, p) => sum + p.amount);
    final paymentCount = filteredPayments.length;
    
    final amountByMethod = <PaymentMethod, double>{};
    final countByMethod = <PaymentMethod, int>{};
    
    for (var payment in filteredPayments) {
      amountByMethod[payment.method] =
          (amountByMethod[payment.method] ?? 0) + payment.amount;
      countByMethod[payment.method] =
          (countByMethod[payment.method] ?? 0) + 1;
    }

    final amounts = filteredPayments.map((p) => p.amount).toList();
    final averagePayment = totalAmount / paymentCount;
    final maxPayment = amounts.reduce((a, b) => a > b ? a : b);
    final minPayment = amounts.reduce((a, b) => a < b ? a : b);

    return PaymentStats(
      totalAmount: totalAmount,
      paymentCount: paymentCount,
      amountByMethod: amountByMethod,
      countByMethod: countByMethod,
      dateRange: range,
      averagePayment: averagePayment,
      maxPayment: maxPayment,
      minPayment: minPayment,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalAmount': totalAmount,
      'paymentCount': paymentCount,
      'amountByMethod': amountByMethod.map((key, value) =>
          MapEntry(key.name, value)),
      'countByMethod': countByMethod.map((key, value) =>
          MapEntry(key.name, value)),
      'dateRange': dateRange != null
          ? {
              'start': dateRange!.start.toIso8601String(),
              'end': dateRange!.end.toIso8601String(),
            }
          : null,
      'averagePayment': averagePayment,
      'maxPayment': maxPayment,
      'minPayment': minPayment,
    };
  }
}

// Payment Filter
class PaymentFilter {
  final DateTimeRange? dateRange;
  final Set<PaymentMethod>? methods;
  final double? minAmount;
  final double? maxAmount;
  final bool? reconciled;
  final String? invoiceId;

  PaymentFilter({
    this.dateRange,
    this.methods,
    this.minAmount,
    this.maxAmount,
    this.reconciled,
    this.invoiceId,
  });

  bool matches(Payment payment) {
    if (dateRange != null &&
        (payment.paymentDate.isBefore(dateRange!.start) ||
            payment.paymentDate.isAfter(dateRange!.end))) {
      return false;
    }
    
    if (methods != null && !methods!.contains(payment.method)) {
      return false;
    }
    
    if (minAmount != null && payment.amount < minAmount!) {
      return false;
    }
    
    if (maxAmount != null && payment.amount > maxAmount!) {
      return false;
    }
    
    if (reconciled != null && payment.isReconciled != reconciled!) {
      return false;
    }
    
    if (invoiceId != null && payment.invoiceId != invoiceId) {
      return false;
    }
    
    return true;
  }

  List<Payment> apply(List<Payment> payments) {
    return payments.where(matches).toList();
  }
}