// lib/core/models/invoice.dart
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:invoice_pro_plus/core/models/payment.dart'; // Import payment.dart
import 'client.dart';
import 'item.dart';

part 'invoice.g.dart';

@HiveType(typeId: 0)
enum InvoiceStatus {
  @HiveField(0) draft,
  @HiveField(1) sent,
  @HiveField(2) paid,
  @HiveField(3) overdue,
  @HiveField(4) cancelled,
}

// Extension methods for InvoiceStatus
extension InvoiceStatusExtension on InvoiceStatus {
  String get formattedName {
    switch (this) {
      case InvoiceStatus.draft:
        return 'Draft';
      case InvoiceStatus.sent:
        return 'Sent';
      case InvoiceStatus.paid:
        return 'Paid';
      case InvoiceStatus.overdue:
        return 'Overdue';
      case InvoiceStatus.cancelled:
        return 'Cancelled';
    }
  }

  Color get color {
    switch (this) {
      case InvoiceStatus.draft:
        return Colors.grey;
      case InvoiceStatus.sent:
        return Colors.blue;
      case InvoiceStatus.paid:
        return Colors.green;
      case InvoiceStatus.overdue:
        return Colors.red;
      case InvoiceStatus.cancelled:
        return Colors.orange;
    }
  }

  IconData get icon {
    switch (this) {
      case InvoiceStatus.draft:
        return Icons.edit;
      case InvoiceStatus.sent:
        return Icons.send;
      case InvoiceStatus.paid:
        return Icons.check_circle;
      case InvoiceStatus.overdue:
        return Icons.warning;
      case InvoiceStatus.cancelled:
        return Icons.cancel;
    }
  }
}

@HiveType(typeId: 2)
class Invoice {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String invoiceNumber;
  
  @HiveField(2)
  final Client client;
  
  @HiveField(3)
  final DateTime issueDate;
  
  @HiveField(4)
  final DateTime dueDate;
  
  @HiveField(5)
  final List<InvoiceItem> items;
  
  @HiveField(6)
  final double taxRate;
  
  @HiveField(7)
  final double discount;
  
  @HiveField(8)
  final String notes;
  
  @HiveField(9)
  final InvoiceStatus status;
  
  @HiveField(10)
  final List<Payment> payments;
  
  @HiveField(11)
  final DateTime? paidDate;
  
  @HiveField(12)
  final DateTime createdAt;
  
  @HiveField(13)
  final DateTime updatedAt;
  
  @HiveField(14)
  final bool isRecurring;
  
  @HiveField(15)
  final String? recurringInterval; // monthly, quarterly, yearly
  
  @HiveField(16)
  final String? aiGeneratedNotes;
  
  @HiveField(17)
  final PaymentMethod? preferredPaymentMethod;
  
  Invoice({
    required this.id,
    required this.invoiceNumber,
    required this.client,
    required this.issueDate,
    required this.dueDate,
    required this.items,
    this.taxRate = 0.0,
    this.discount = 0.0,
    this.notes = '',
    this.status = InvoiceStatus.draft,
    this.payments = const [],
    this.paidDate,
    required this.createdAt,
    required this.updatedAt,
    this.isRecurring = false,
    this.recurringInterval,
    this.aiGeneratedNotes,
    this.preferredPaymentMethod,
  });

  // Computed properties
  double get subtotal => items.fold(0, (sum, item) => sum + item.total);
  double get taxAmount => subtotal * (taxRate / 100);
  double get discountAmount => subtotal * (discount / 100);
  double get total => subtotal + taxAmount - discountAmount;
  double get paidAmount => payments.fold(0, (sum, payment) => sum + payment.amount);
  double get balanceDue => total - paidAmount;
  bool get isPaid => status == InvoiceStatus.paid;
  bool get isOverdue => dueDate.isBefore(DateTime.now()) && !isPaid && status != InvoiceStatus.cancelled;
  bool get isDraft => status == InvoiceStatus.draft;
  bool get isSent => status == InvoiceStatus.sent;
  bool get isCancelled => status == InvoiceStatus.cancelled;
  
  // Days until due
  int get daysUntilDue {
    final now = DateTime.now();
    final difference = dueDate.difference(now);
    return difference.inDays;
  }
  
  // Days overdue
  int get daysOverdue {
    if (!isOverdue) return 0;
    final now = DateTime.now();
    final difference = now.difference(dueDate);
    return difference.inDays;
  }
  
  // Formatted dates
  String get formattedIssueDate {
    return '${issueDate.day.toString().padLeft(2, '0')}/${issueDate.month.toString().padLeft(2, '0')}/${issueDate.year}';
  }
  
  String get formattedDueDate {
    return '${dueDate.day.toString().padLeft(2, '0')}/${dueDate.month.toString().padLeft(2, '0')}/${dueDate.year}';
  }
  
  String get formattedPaidDate {
    if (paidDate == null) return 'Not paid';
    return '${paidDate!.day.toString().padLeft(2, '0')}/${paidDate!.month.toString().padLeft(2, '0')}/${paidDate!.year}';
  }
  
  // Payment progress (0.0 to 1.0)
  double get paymentProgress {
    if (total == 0) return 0.0;
    return paidAmount / total;
  }
  
  // Status helpers
  String get formattedStatus => status.formattedName;
  
  Color get statusColor => status.color;
  
  IconData get statusIcon => status.icon;
  
  // Preferred payment method info
  String? get preferredPaymentMethodName {
    return preferredPaymentMethod?.formattedMethod;
  }
  
  IconData? get preferredPaymentMethodIcon {
    return preferredPaymentMethod?.methodIcon;
  }
  
  Color? get preferredPaymentMethodColor {
    return preferredPaymentMethod?.methodColor;
  }

  // Add fromMap factory constructor
  factory Invoice.fromMap(Map<String, dynamic> map) {
    return Invoice(
      id: map['id'],
      invoiceNumber: map['invoiceNumber'],
      client: Client.fromMap(map['client']),
      issueDate: DateTime.parse(map['issueDate']),
      dueDate: DateTime.parse(map['dueDate']),
      items: List<InvoiceItem>.from(
        map['items'].map((x) => InvoiceItem.fromMap(x)),
      ),
      taxRate: map['taxRate'],
      discount: map['discount'],
      notes: map['notes'],
      status: InvoiceStatus.values[map['status']],
      payments: List<Payment>.from(
        map['payments'].map((x) => Payment.fromMap(x)),
      ),
      paidDate: map['paidDate'] != null ? DateTime.parse(map['paidDate']) : null,
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: DateTime.parse(map['updatedAt']),
      isRecurring: map['isRecurring'] ?? false,
      recurringInterval: map['recurringInterval'],
      aiGeneratedNotes: map['aiGeneratedNotes'],
      preferredPaymentMethod: map['preferredPaymentMethod'] != null
          ? PaymentMethod.values[map['preferredPaymentMethod']]
          : null,
    );
  }

  // Add toMap method
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'invoiceNumber': invoiceNumber,
      'client': client.toMap(),
      'issueDate': issueDate.toIso8601String(),
      'dueDate': dueDate.toIso8601String(),
      'items': items.map((item) => item.toMap()).toList(),
      'taxRate': taxRate,
      'discount': discount,
      'notes': notes,
      'status': status.index,
      'payments': payments.map((payment) => payment.toMap()).toList(),
      'paidDate': paidDate?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isRecurring': isRecurring,
      'recurringInterval': recurringInterval,
      'aiGeneratedNotes': aiGeneratedNotes,
      'preferredPaymentMethod': preferredPaymentMethod?.index,
    };
  }
  
  Invoice copyWith({
    String? id,
    String? invoiceNumber,
    Client? client,
    DateTime? issueDate,
    DateTime? dueDate,
    List<InvoiceItem>? items,
    double? taxRate,
    double? discount,
    String? notes,
    InvoiceStatus? status,
    List<Payment>? payments,
    DateTime? paidDate,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isRecurring,
    String? recurringInterval,
    String? aiGeneratedNotes,
    PaymentMethod? preferredPaymentMethod,
  }) {
    return Invoice(
      id: id ?? this.id,
      invoiceNumber: invoiceNumber ?? this.invoiceNumber,
      client: client ?? this.client,
      issueDate: issueDate ?? this.issueDate,
      dueDate: dueDate ?? this.dueDate,
      items: items ?? this.items,
      taxRate: taxRate ?? this.taxRate,
      discount: discount ?? this.discount,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      payments: payments ?? this.payments,
      paidDate: paidDate ?? this.paidDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      isRecurring: isRecurring ?? this.isRecurring,
      recurringInterval: recurringInterval ?? this.recurringInterval,
      aiGeneratedNotes: aiGeneratedNotes ?? this.aiGeneratedNotes,
      preferredPaymentMethod: preferredPaymentMethod ?? this.preferredPaymentMethod,
    );
  }

  // JSON serialization
  factory Invoice.fromJson(Map<String, dynamic> json) {
    return Invoice.fromMap(json);
  }

  Map<String, dynamic> toJson() {
    return toMap();
  }

  // Mark as paid
  Invoice markAsPaid({
    required double amount,
    required PaymentMethod method,
    String? transactionId,
    String? notes,
  }) {
    final payment = Payment(
      id: 'PAY-${DateTime.now().millisecondsSinceEpoch}',
      invoiceId: id,
      amount: amount,
      method: method,
      transactionId: transactionId,
      notes: notes,
      paymentDate: DateTime.now(),
      createdAt: DateTime.now(),
    );

    return copyWith(
      status: InvoiceStatus.paid,
      payments: [...payments, payment],
      paidDate: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  // Mark as sent
  Invoice markAsSent() {
    return copyWith(
      status: InvoiceStatus.sent,
      updatedAt: DateTime.now(),
    );
  }

  // Update status
  Invoice updateStatus(InvoiceStatus newStatus) {
    return copyWith(
      status: newStatus,
      updatedAt: DateTime.now(),
      paidDate: newStatus == InvoiceStatus.paid ? DateTime.now() : paidDate,
    );
  }

  // Add payment
  Invoice addPayment(Payment payment) {
    final newPayments = [...payments, payment];
    final newStatus = (paidAmount + payment.amount) >= total 
        ? InvoiceStatus.paid 
        : status;
    
    return copyWith(
      payments: newPayments,
      status: newStatus,
      paidDate: newStatus == InvoiceStatus.paid ? DateTime.now() : paidDate,
      updatedAt: DateTime.now(),
    );
  }

  // Update item
  Invoice updateItem(String itemId, InvoiceItem newItem) {
    final updatedItems = items.map((item) {
      if (item.id == itemId) {
        return newItem;
      }
      return item;
    }).toList();

    return copyWith(
      items: updatedItems,
      updatedAt: DateTime.now(),
    );
  }

  // Remove item
  Invoice removeItem(String itemId) {
    final updatedItems = items.where((item) => item.id != itemId).toList();
    
    return copyWith(
      items: updatedItems,
      updatedAt: DateTime.now(),
    );
  }

  // Add item
  Invoice addItem(InvoiceItem item) {
    final updatedItems = [...items, item];
    
    return copyWith(
      items: updatedItems,
      updatedAt: DateTime.now(),
    );
  }

  // Update client
  Invoice updateClient(Client newClient) {
    return copyWith(
      client: newClient,
      updatedAt: DateTime.now(),
    );
  }

  // Validate invoice
  bool validate() {
    if (id.isEmpty) return false;
    if (invoiceNumber.isEmpty) return false;
    if (items.isEmpty) return false;
    if (subtotal <= 0) return false;
    if (dueDate.isBefore(issueDate)) return false;
    return true;
  }

  // Check if invoice can be sent
  bool canBeSent() {
    return status == InvoiceStatus.draft && validate();
  }

  // Check if invoice can be paid
  bool canBePaid() {
    return (status == InvoiceStatus.draft || status == InvoiceStatus.sent || status == InvoiceStatus.overdue) && 
           balanceDue > 0;
  }

  @override
  String toString() {
    return 'Invoice(id: $id, invoiceNumber: $invoiceNumber, client: ${client.name}, total: \$${total.toStringAsFixed(2)}, status: $status)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Invoice &&
        other.id == id &&
        other.invoiceNumber == invoiceNumber &&
        other.client.id == client.id &&
        other.issueDate == issueDate &&
        other.status == status;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        invoiceNumber.hashCode ^
        client.id.hashCode ^
        issueDate.hashCode ^
        status.hashCode;
  }
}

@HiveType(typeId: 3)
class InvoiceItem {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String name;
  
  @HiveField(2)
  final String description;
  
  @HiveField(3)
  final double quantity;
  
  @HiveField(4)
  final double unitPrice;
  
  @HiveField(5)
  final String? unit;
  
  @HiveField(6)
  final double? taxRate;
  
  InvoiceItem({
    required this.id,
    required this.name,
    this.description = '',
    required this.quantity,
    required this.unitPrice,
    this.unit,
    this.taxRate,
  });

  // Computed properties
  double get total => quantity * unitPrice;
  double get taxAmount => (taxRate ?? 0) > 0 ? total * (taxRate! / 100) : 0;
  double get totalWithTax => total + taxAmount;

  // Formatted price
  String get formattedUnitPrice => '\$${unitPrice.toStringAsFixed(2)}';
  String get formattedTotal => '\$${total.toStringAsFixed(2)}';
  String get formattedTotalWithTax => '\$${totalWithTax.toStringAsFixed(2)}';

  // Add fromMap factory constructor
  factory InvoiceItem.fromMap(Map<String, dynamic> map) {
    return InvoiceItem(
      id: map['id'],
      name: map['name'],
      description: map['description'] ?? '',
      quantity: map['quantity'],
      unitPrice: map['unitPrice'],
      unit: map['unit'],
      taxRate: map['taxRate'],
    );
  }

  // Add toMap method
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'quantity': quantity,
      'unitPrice': unitPrice,
      'unit': unit,
      'taxRate': taxRate,
    };
  }

  // JSON serialization
  factory InvoiceItem.fromJson(Map<String, dynamic> json) {
    return InvoiceItem.fromMap(json);
  }

  Map<String, dynamic> toJson() {
    return toMap();
  }

  // Copy with method for InvoiceItem
  InvoiceItem copyWith({
    String? id,
    String? name,
    String? description,
    double? quantity,
    double? unitPrice,
    String? unit,
    double? taxRate,
  }) {
    return InvoiceItem(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      unit: unit ?? this.unit,
      taxRate: taxRate ?? this.taxRate,
    );
  }

  // Validate item
  bool validate() {
    if (name.isEmpty) return false;
    if (quantity <= 0) return false;
    if (unitPrice <= 0) return false;
    return true;
  }

  // Update quantity
  InvoiceItem updateQuantity(double newQuantity) {
    return copyWith(quantity: newQuantity);
  }

  // Update unit price
  InvoiceItem updateUnitPrice(double newUnitPrice) {
    return copyWith(unitPrice: newUnitPrice);
  }

  // Update name
  InvoiceItem updateName(String newName) {
    return copyWith(name: newName);
  }

  // Update description
  InvoiceItem updateDescription(String newDescription) {
    return copyWith(description: newDescription);
  }

  @override
  String toString() {
    return 'InvoiceItem(id: $id, name: $name, quantity: $quantity, unitPrice: \$$unitPrice, total: \$$total)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is InvoiceItem &&
        other.id == id &&
        other.name == name &&
        other.quantity == quantity &&
        other.unitPrice == unitPrice;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        name.hashCode ^
        quantity.hashCode ^
        unitPrice.hashCode;
  }
}

// Invoice statistics class
class InvoiceStats {
  final double totalRevenue;
  final int totalInvoices;
  final Map<InvoiceStatus, int> countByStatus;
  final Map<String, int> countByMonth;
  final double outstandingBalance;
  final int overdueCount;
  final int paidCount;
  final int draftCount;

  InvoiceStats({
    required this.totalRevenue,
    required this.totalInvoices,
    required this.countByStatus,
    required this.countByMonth,
    required this.outstandingBalance,
    required this.overdueCount,
    required this.paidCount,
    required this.draftCount,
  });

  factory InvoiceStats.fromInvoices(List<Invoice> invoices) {
    final paidInvoices = invoices.where((inv) => inv.isPaid).toList();
    final totalRevenue = paidInvoices.fold(0.0, (sum, inv) => sum + inv.total);
    final totalInvoices = invoices.length;

    final countByStatus = <InvoiceStatus, int>{};
    final countByMonth = <String, int>{};
    double outstandingBalance = 0;
    int overdueCount = 0;
    int paidCount = 0;
    int draftCount = 0;

    for (final invoice in invoices) {
      // Count by status
      countByStatus[invoice.status] = (countByStatus[invoice.status] ?? 0) + 1;
      
      // Count by month
      final monthKey = '${invoice.createdAt.year}-${invoice.createdAt.month.toString().padLeft(2, '0')}';
      countByMonth[monthKey] = (countByMonth[monthKey] ?? 0) + 1;
      
      // Outstanding balance (invoices not paid)
      if (!invoice.isPaid && invoice.status != InvoiceStatus.cancelled) {
        outstandingBalance += invoice.balanceDue;
      }
      
      // Special counts
      if (invoice.isOverdue) overdueCount++;
      if (invoice.isPaid) paidCount++;
      if (invoice.isDraft) draftCount++;
    }

    return InvoiceStats(
      totalRevenue: totalRevenue,
      totalInvoices: totalInvoices,
      countByStatus: countByStatus,
      countByMonth: countByMonth,
      outstandingBalance: outstandingBalance,
      overdueCount: overdueCount,
      paidCount: paidCount,
      draftCount: draftCount,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalRevenue': totalRevenue,
      'totalInvoices': totalInvoices,
      'countByStatus': countByStatus.map((key, value) => 
          MapEntry(key.name, value)),
      'countByMonth': countByMonth,
      'outstandingBalance': outstandingBalance,
      'overdueCount': overdueCount,
      'paidCount': paidCount,
      'draftCount': draftCount,
    };
  }
}

// Invoice filter class
class InvoiceFilter {
  final InvoiceStatus? status;
  final DateTimeRange? dateRange;
  final double? minAmount;
  final double? maxAmount;
  final String? clientId;
  final bool? isOverdue;
  final bool? isPaid;
  final PaymentMethod? paymentMethod;
  final String? searchQuery;

  InvoiceFilter({
    this.status,
    this.dateRange,
    this.minAmount,
    this.maxAmount,
    this.clientId,
    this.isOverdue,
    this.isPaid,
    this.paymentMethod,
    this.searchQuery,
  });

  bool matches(Invoice invoice) {
    // Status filter
    if (status != null && invoice.status != status) return false;
    
    // Date range filter
    if (dateRange != null) {
      if (invoice.issueDate.isBefore(dateRange!.start) || 
          invoice.issueDate.isAfter(dateRange!.end)) {
        return false;
      }
    }
    
    // Amount range filter
    if (minAmount != null && invoice.total < minAmount!) return false;
    if (maxAmount != null && invoice.total > maxAmount!) return false;
    
    // Client filter
    if (clientId != null && invoice.client.id != clientId) return false;
    
    // Overdue filter
    if (isOverdue != null && invoice.isOverdue != isOverdue) return false;
    
    // Paid filter
    if (isPaid != null && invoice.isPaid != isPaid) return false;
    
    // Payment method filter
    if (paymentMethod != null && invoice.preferredPaymentMethod != paymentMethod) return false;
    
    // Search query filter
    if (searchQuery != null && searchQuery!.isNotEmpty) {
      final query = searchQuery!.toLowerCase();
      final matchesInvoiceNumber = invoice.invoiceNumber.toLowerCase().contains(query);
      final matchesClientName = invoice.client.name.toLowerCase().contains(query);
      final matchesNotes = invoice.notes.toLowerCase().contains(query);
      final matchesItems = invoice.items.any((item) => 
          item.name.toLowerCase().contains(query) || 
          item.description.toLowerCase().contains(query));
      
      if (!matchesInvoiceNumber && 
          !matchesClientName && 
          !matchesNotes && 
          !matchesItems) {
        return false;
      }
    }
    
    return true;
  }

  List<Invoice> apply(List<Invoice> invoices) {
    return invoices.where(matches).toList();
  }

  InvoiceFilter copyWith({
    InvoiceStatus? status,
    DateTimeRange? dateRange,
    double? minAmount,
    double? maxAmount,
    String? clientId,
    bool? isOverdue,
    bool? isPaid,
    PaymentMethod? paymentMethod,
    String? searchQuery,
  }) {
    return InvoiceFilter(
      status: status ?? this.status,
      dateRange: dateRange ?? this.dateRange,
      minAmount: minAmount ?? this.minAmount,
      maxAmount: maxAmount ?? this.maxAmount,
      clientId: clientId ?? this.clientId,
      isOverdue: isOverdue ?? this.isOverdue,
      isPaid: isPaid ?? this.isPaid,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}