// lib/providers/client_provider.dart
import 'package:flutter/material.dart';
import '../core/models/client.dart';
import '../core/services/database_service.dart';

class ClientProvider extends ChangeNotifier {
  List<Client> _clients = [];
  bool _isLoading = false;
  String? _error;

  List<Client> get clients => _clients;
  bool get isLoading => _isLoading;
  String? get error => _error;

  ClientProvider() {
    loadClients();
  }

  Future<void> loadClients() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _clients = DatabaseService.getAllClients();
      _sortClients();
    } catch (e) {
      _error = 'Failed to load clients: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addClient(Client client) async {
    try {
      _isLoading = true;
      notifyListeners();

      await DatabaseService.saveClient(client);
      _clients.insert(0, client);
      _sortClients();
      
      _error = null;
    } catch (e) {
      _error = 'Failed to add client: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateClient(Client client) async {
    try {
      _isLoading = true;
      notifyListeners();

      await DatabaseService.updateClient(client);
      final index = _clients.indexWhere((c) => c.id == client.id);
      if (index != -1) {
        _clients[index] = client;
        _sortClients();
      }
      
      _error = null;
    } catch (e) {
      _error = 'Failed to update client: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteClient(String id) async {
    try {
      _isLoading = true;
      notifyListeners();

      await DatabaseService.deleteClient(id);
      _clients.removeWhere((client) => client.id == id);
      
      _error = null;
    } catch (e) {
      _error = 'Failed to delete client: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Client? getClientById(String id) {
    return _clients.firstWhere((client) => client.id == id);
  }

  List<Client> searchClients(String query) {
    if (query.isEmpty) return _clients;

    final lowercaseQuery = query.toLowerCase();
    return _clients.where((client) {
      return client.name.toLowerCase().contains(lowercaseQuery) ||
          client.email.toLowerCase().contains(lowercaseQuery) ||
          client.phone.toLowerCase().contains(lowercaseQuery) ||
          client.company?.toLowerCase().contains(lowercaseQuery) == true ||
          client.address?.toLowerCase().contains(lowercaseQuery) == true;
    }).toList();
  }

  List<Client> getActiveClients() {
    return _clients.where((client) => client.isActive).toList();
  }

  Map<String, dynamic> getClientStats(String clientId) {
    final clientInvoices = _getInvoicesForClient(clientId);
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

  List<Client> getTopClients(int limit) {
    final clientsWithStats = _clients.map((client) {
      final stats = getClientStats(client.id);
      return {
        'client': client,
        'totalSpent': stats['totalSpent'] as double,
      };
    }).toList();

    clientsWithStats.sort((a, b) =>
        (b['totalSpent'] as double).compareTo(a['totalSpent'] as double));

    return clientsWithStats
        .take(limit)
        .map((item) => item['client'] as Client)
        .toList();
  }

  void _sortClients() {
    _clients.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  List<dynamic> _getInvoicesForClient(String clientId) {
    // This would typically come from InvoiceProvider
    // For now, return empty list
    return [];
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}