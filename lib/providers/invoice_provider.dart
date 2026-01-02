// lib/providers/invoice_provider.dart
import 'package:flutter/material.dart';
import '../core/models/invoice.dart';
import '../core/services/database_service.dart';

class InvoiceProvider extends ChangeNotifier {
  List<Invoice> _invoices = [];
  bool _isLoading = false;
  String? _error;

  List<Invoice> get invoices => _invoices;
  bool get isLoading => _isLoading;
  String? get error => _error;

  InvoiceProvider() {
    loadInvoices();
  }

  Future<void> loadInvoices() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _invoices = DatabaseService.getAllInvoices();
      _invoices.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    } catch (e) {
      _error = 'Failed to load invoices: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addInvoice(Invoice invoice) async {
    try {
      _isLoading = true;
      notifyListeners();

      await DatabaseService.saveInvoice(invoice);
      _invoices.insert(0, invoice);
      _sortInvoices();
      
      _error = null;
    } catch (e) {
      _error = 'Failed to add invoice: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateInvoice(Invoice invoice) async {
    try {
      _isLoading = true;
      notifyListeners();

      await DatabaseService.updateInvoice(invoice);
      final index = _invoices.indexWhere((i) => i.id == invoice.id);
      if (index != -1) {
        _invoices[index] = invoice;
        _sortInvoices();
      }
      
      _error = null;
    } catch (e) {
      _error = 'Failed to update invoice: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteInvoice(String id) async {
    try {
      _isLoading = true;
      notifyListeners();

      await DatabaseService.deleteInvoice(id);
      _invoices.removeWhere((invoice) => invoice.id == id);
      
      _error = null;
    } catch (e) {
      _error = 'Failed to delete invoice: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> markAsSent(String id) async {
    try {
      final invoice = getInvoiceById(id);
      if (invoice != null) {
        final updated = invoice.copyWith(status: InvoiceStatus.sent);
        await updateInvoice(updated);
      }
    } catch (e) {
      _error = 'Failed to mark as sent: $e';
      notifyListeners();
    }
  }

  Future<void> markAsPaid(String id) async {
    try {
      final invoice = getInvoiceById(id);
      if (invoice != null) {
        final updated = invoice.copyWith(
          status: InvoiceStatus.paid,
          paidDate: DateTime.now(),
        );
        await updateInvoice(updated);
      }
    } catch (e) {
      _error = 'Failed to mark as paid: $e';
      notifyListeners();
    }
  }

  Future<void> markAsOverdue(String id) async {
    try {
      final invoice = getInvoiceById(id);
      if (invoice != null && !invoice.isPaid) {
        final updated = invoice.copyWith(status: InvoiceStatus.overdue);
        await updateInvoice(updated);
      }
    } catch (e) {
      _error = 'Failed to mark as overdue: $e';
      notifyListeners();
    }
  }

  Future<void> cancelInvoice(String id) async {
    try {
      final invoice = getInvoiceById(id);
      if (invoice != null) {
        final updated = invoice.copyWith(status: InvoiceStatus.cancelled);
        await updateInvoice(updated);
      }
    } catch (e) {
      _error = 'Failed to cancel invoice: $e';
      notifyListeners();
    }
  }

  Invoice? getInvoiceById(String id) {
    return _invoices.firstWhere((invoice) => invoice.id == id);
  }

  List<Invoice> getInvoicesByClient(String clientId) {
    return _invoices
        .where((invoice) => invoice.client.id == clientId)
        .toList();
  }

  List<Invoice> getInvoicesByStatus(InvoiceStatus status) {
    return _invoices
        .where((invoice) => invoice.status == status)
        .toList();
  }

  List<Invoice> getOverdueInvoices() {
    return _invoices.where((invoice) => invoice.isOverdue).toList();
  }

  List<Invoice> getUnpaidInvoices() {
    return _invoices
        .where((invoice) => !invoice.isPaid && !invoice.isOverdue)
        .toList();
  }

  List<Invoice> getRecentInvoices(int limit) {
    return _invoices.take(limit).toList();
  }

  Map<String, dynamic> getDashboardStats() {
    final paidInvoices = getInvoicesByStatus(InvoiceStatus.paid);
    final unpaidInvoices = getUnpaidInvoices();
    final overdueInvoices = getOverdueInvoices();
    final draftInvoices = getInvoicesByStatus(InvoiceStatus.draft);

    final totalRevenue = paidInvoices.fold(0.0, (sum, invoice) => sum + invoice.total);
    final outstanding = unpaidInvoices.fold(0.0, (sum, invoice) => sum + invoice.balanceDue);
    final overdueAmount = overdueInvoices.fold(0.0, (sum, invoice) => sum + invoice.balanceDue);

    // Calculate growth (this month vs last month)
    final now = DateTime.now();
    final thisMonth = now.month;
    final lastMonth = now.month - 1 == 0 ? 12 : now.month - 1;
    final thisYear = now.year;
    final lastYear = lastMonth == 12 ? thisYear - 1 : thisYear;

    final thisMonthInvoices = paidInvoices.where((invoice) =>
        invoice.paidDate != null &&
        invoice.paidDate!.month == thisMonth &&
        invoice.paidDate!.year == thisYear);

    final lastMonthInvoices = paidInvoices.where((invoice) =>
        invoice.paidDate != null &&
        invoice.paidDate!.month == lastMonth &&
        invoice.paidDate!.year == lastYear);

    final thisMonthRevenue = thisMonthInvoices.fold(0.0, (sum, invoice) => sum + invoice.total);
    final lastMonthRevenue = lastMonthInvoices.fold(0.0, (sum, invoice) => sum + invoice.total);

    final growth = lastMonthRevenue > 0
        ? ((thisMonthRevenue - lastMonthRevenue) / lastMonthRevenue * 100)
        : 0;

    return {
      'totalInvoices': _invoices.length,
      'paidInvoices': paidInvoices.length,
      'unpaidInvoices': unpaidInvoices.length,
      'overdueInvoices': overdueInvoices.length,
      'draftInvoices': draftInvoices.length,
      'totalRevenue': totalRevenue,
      'outstanding': outstanding,
      'overdueAmount': overdueAmount,
      'thisMonthRevenue': thisMonthRevenue,
      'lastMonthRevenue': lastMonthRevenue,
      'growth': growth,
    };
  }

  List<Map<String, dynamic>> getMonthlyRevenue() {
    final paidInvoices = getInvoicesByStatus(InvoiceStatus.paid);
    final now = DateTime.now();
    final months = <Map<String, dynamic>>[];

    for (var i = 5; i >= 0; i--) {
      final date = DateTime(now.year, now.month - i);
      final monthInvoices = paidInvoices.where((invoice) =>
          invoice.paidDate != null &&
          invoice.paidDate!.month == date.month &&
          invoice.paidDate!.year == date.year);

      final revenue = monthInvoices.fold(0.0, (sum, invoice) => sum + invoice.total);

      months.add({
        'month': '${date.month}/${date.year.toString().substring(2)}',
        'revenue': revenue,
        'invoiceCount': monthInvoices.length,
      });
    }

    return months;
  }

  List<Invoice> searchInvoices(String query) {
    if (query.isEmpty) return _invoices;

    final lowercaseQuery = query.toLowerCase();
    return _invoices.where((invoice) {
      return invoice.invoiceNumber.toLowerCase().contains(lowercaseQuery) ||
          invoice.client.name.toLowerCase().contains(lowercaseQuery) ||
          invoice.client.email.toLowerCase().contains(lowercaseQuery) ||
          invoice.client.company?.toLowerCase().contains(lowercaseQuery) == true ||
          invoice.notes.toLowerCase().contains(lowercaseQuery) ||
          invoice.items.any((item) =>
              item.name.toLowerCase().contains(lowercaseQuery) ||
              item.description.toLowerCase().contains(lowercaseQuery));
    }).toList();
  }

  void _sortInvoices() {
    _invoices.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  // Add these methods to your existing InvoiceProvider class

List<Invoice> getInvoicesByClientId(String clientId) {
  return _invoices.where((invoice) => invoice.client.id == clientId).toList();
}

Map<String, dynamic> getClientStats(String clientId) {
  final clientInvoices = getInvoicesByClientId(clientId);
  final paidInvoices = clientInvoices.where((invoice) => invoice.isPaid);
  final unpaidInvoices = clientInvoices.where((invoice) => !invoice.isPaid);
  final overdueInvoices = clientInvoices.where((invoice) => invoice.isOverdue);

  final totalSpent = paidInvoices.fold(0.0, (sum, invoice) => sum + invoice.total);
  final totalOutstanding = unpaidInvoices.fold(0.0, (sum, invoice) => sum + invoice.balanceDue);
  final totalOverdue = overdueInvoices.fold(0.0, (sum, invoice) => sum + invoice.balanceDue);

  return {
    'totalInvoices': clientInvoices.length,
    'paidInvoices': paidInvoices.length,
    'unpaidInvoices': unpaidInvoices.length,
    'overdueInvoices': overdueInvoices.length,
    'totalSpent': totalSpent,
    'totalOutstanding': totalOutstanding,
    'totalOverdue': totalOverdue,
    'averageInvoiceAmount': clientInvoices.isNotEmpty
        ? totalSpent / clientInvoices.length
        : 0,
    'lastInvoiceDate': clientInvoices.isNotEmpty
        ? clientInvoices.first.issueDate
        : null,
  };
}

  void clearError() {
    _error = null;
    notifyListeners();
  }
}