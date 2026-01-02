// lib/core/services/database_service.dart - Fixed version
import 'dart:io';

import 'package:hive/hive.dart';
import 'package:invoice_pro_plus/core/services/subscription_service.dart';
import 'package:path_provider/path_provider.dart';
import '../models/invoice.dart'  ;
import '../models/client.dart';
import '../models/item.dart';
import '../models/payment.dart' ;

class DatabaseService {

    static final SubscriptionService _subscriptionService = SubscriptionService();

  static late Box<Invoice> invoiceBox;
  static late Box<Client> clientBox;
  static late Box<Item> itemBox;
  static late Box<Payment> paymentBox;
  static late Box<dynamic> settingsBox;



  static Future<void> init() async {
    try {
      print('🔄 Initializing Hive database...');
      
      final appDir = await getApplicationDocumentsDirectory();
      print('📁 App directory: ${appDir.path}');
      
      // Initialize Hive with the app directory
      Hive.init(appDir.path);
      
      // Register adapters with safety checks
      _registerAdaptersSafely();
      
      // Open boxes
      print('📂 Opening database boxes...');
      invoiceBox = await Hive.openBox<Invoice>('invoices');
      clientBox = await Hive.openBox<Client>('clients');
      itemBox = await Hive.openBox<Item>('items');
      paymentBox = await Hive.openBox<Payment>('payments');
      settingsBox = await Hive.openBox('settings');
      
      // Initialize default settings if first time
      await _initializeDefaultSettings();
      
      print('✅ Database initialized successfully!');
      print('📊 Statistics:');
      print('  - Invoices: ${invoiceBox.length}');
      print('  - Clients: ${clientBox.length}');
      print('  - Items: ${itemBox.length}');
      print('  - Payments: ${paymentBox.length}');
      
    } catch (e, stackTrace) {
      print('❌ Database initialization failed: $e');
      print('Stack trace: $stackTrace');
      
      // Try fallback approach without clearing data
      await _fallbackInit();
    }
  }

  static void _registerAdaptersSafely() {
    print('📝 Registering adapters with safety checks...');
    
    try {
      // Check each adapter before registering
      if (!Hive.isAdapterRegistered(0)) {
        Hive.registerAdapter(InvoiceStatusAdapter());
        print('  ✅ Registered InvoiceStatusAdapter (typeId: 0)');
      } else {
        print('  ⏭️ InvoiceStatusAdapter already registered (typeId: 0)');
      }
      
      if (!Hive.isAdapterRegistered(1)) {
        Hive.registerAdapter(PaymentMethodAdapter());
        print('  ✅ Registered PaymentMethodAdapter (typeId: 1)');
      } else {
        print('  ⏭️ PaymentMethodAdapter already registered (typeId: 1)');
      }
      
      if (!Hive.isAdapterRegistered(2)) {
        Hive.registerAdapter(InvoiceAdapter());
        print('  ✅ Registered InvoiceAdapter (typeId: 2)');
      } else {
        print('  ⏭️ InvoiceAdapter already registered (typeId: 2)');
      }
      
      if (!Hive.isAdapterRegistered(3)) {
        Hive.registerAdapter(InvoiceItemAdapter());
        print('  ✅ Registered InvoiceItemAdapter (typeId: 3)');
      } else {
        print('  ⏭️ InvoiceItemAdapter already registered (typeId: 3)');
      }
      
      if (!Hive.isAdapterRegistered(4)) {
        Hive.registerAdapter(ClientAdapter());
        print('  ✅ Registered ClientAdapter (typeId: 4)');
      } else {
        print('  ⏭️ ClientAdapter already registered (typeId: 4)');
      }
      
      if (!Hive.isAdapterRegistered(5)) {
        Hive.registerAdapter(ItemAdapter());
        print('  ✅ Registered ItemAdapter (typeId: 5)');
      } else {
        print('  ⏭️ ItemAdapter already registered (typeId: 5)');
      }
      
      if (!Hive.isAdapterRegistered(6)) {
        Hive.registerAdapter(PaymentAdapter());
        print('  ✅ Registered PaymentAdapter (typeId: 6)');
      } else {
        print('  ⏭️ PaymentAdapter already registered (typeId: 6)');
      }
    } catch (e) {
      print('⚠️ Error registering adapters: $e');
      // Don't throw, continue with initialization
    }
  }

  static Future<void> _fallbackInit() async {
    try {
      print('🔄 Trying fallback initialization...');
      
      // Try to close any existing boxes gently
      try {
        await Hive.close();
      } catch (e) {
        print('  ⚠️ Could not close Hive: $e');
      }
      
      // Wait a bit
      await Future.delayed(Duration(milliseconds: 100));
      
      // Try to reinitialize with existing data
      final appDir = await getApplicationDocumentsDirectory();
      
      try {
        // Try to initialize again
        Hive.init(appDir.path);
      } catch (e) {
        print('  ⚠️ Could not reinitialize Hive: $e');
      }
      
      // Try to register adapters again
      _registerAdaptersSafely();
      
      // Try to open boxes again
      try {
        invoiceBox = await Hive.openBox<Invoice>('invoices');
      } catch (e) {
        print('  ⚠️ Could not open invoices box: $e');
        // Create empty box if needed
        invoiceBox = await Hive.openBox<Invoice>('invoices_fallback');
      }
      
      try {
        clientBox = await Hive.openBox<Client>('clients');
      } catch (e) {
        print('  ⚠️ Could not open clients box: $e');
        clientBox = await Hive.openBox<Client>('clients_fallback');
      }
      
      try {
        itemBox = await Hive.openBox<Item>('items');
      } catch (e) {
        print('  ⚠️ Could not open items box: $e');
        itemBox = await Hive.openBox<Item>('items_fallback');
      }
      
      try {
        paymentBox = await Hive.openBox<Payment>('payments');
      } catch (e) {
        print('  ⚠️ Could not open payments box: $e');
        paymentBox = await Hive.openBox<Payment>('payments_fallback');
      }
      
      try {
        settingsBox = await Hive.openBox('settings');
      } catch (e) {
        print('  ⚠️ Could not open settings box: $e');
        settingsBox = await Hive.openBox('settings_fallback');
      }
      
      await _initializeDefaultSettings();
      
      print('✅ Fallback database initialized successfully!');
      print('📊 Statistics after fallback:');
      print('  - Invoices: ${invoiceBox.length}');
      print('  - Clients: ${clientBox.length}');
      print('  - Items: ${itemBox.length}');
      print('  - Payments: ${paymentBox.length}');
    } catch (e) {
      print('❌ Fallback initialization also failed: $e');
      // Don't throw - app can still run with empty data
      // Just initialize empty boxes as fallback
      await _initializeEmptyBoxes();
    }
  }

  static Future<void> _initializeEmptyBoxes() async {
    try {
      print('🔄 Initializing empty boxes...');
      
      final appDir = await getApplicationDocumentsDirectory();
      Hive.init(appDir.path);
      
      // Register basic adapters only
      try {
        if (!Hive.isAdapterRegistered(2)) {
          Hive.registerAdapter(InvoiceAdapter());
        }
        if (!Hive.isAdapterRegistered(4)) {
          Hive.registerAdapter(ClientAdapter());
        }
        if (!Hive.isAdapterRegistered(5)) {
          Hive.registerAdapter(ItemAdapter());
        }
        if (!Hive.isAdapterRegistered(6)) {
          Hive.registerAdapter(PaymentAdapter());
        }
      } catch (e) {
        print('⚠️ Error registering adapters: $e');
      }
      
      // Open boxes with fallback names
      invoiceBox = await Hive.openBox<Invoice>('invoices_empty');
      clientBox = await Hive.openBox<Client>('clients_empty');
      itemBox = await Hive.openBox<Item>('items_empty');
      paymentBox = await Hive.openBox<Payment>('payments_empty');
      settingsBox = await Hive.openBox('settings_empty');
      
      await _initializeDefaultSettings();
      
      print('✅ Empty boxes initialized');
    } catch (e) {
      print('❌ Failed to initialize empty boxes: $e');
      throw Exception('Could not initialize database: $e');
    }
  }

  static Future<void> _initializeDefaultSettings() async {
    try {
      if (!settingsBox.containsKey('app_initialized')) {
        print('⚙️ Initializing default settings...');
        
        await settingsBox.put('app_initialized', true);
        await settingsBox.put('company_name', 'Your Company');
        await settingsBox.put('company_email', 'contact@company.com');
        await settingsBox.put('company_phone', '+1 (555) 123-4567');
        await settingsBox.put('company_address', '123 Business St, City, State');
        await settingsBox.put('default_tax_rate', 0.0);
        await settingsBox.put('default_discount', 0.0);
        await settingsBox.put('default_due_days', 30);
        await settingsBox.put('currency_symbol', '\$');
        await settingsBox.put('currency_code', 'USD');
        await settingsBox.put('theme_mode', 'light');
        
        print('✅ Default settings initialized');
      } else {
        print('⚙️ Settings already initialized');
      }
    } catch (e) {
      print('⚠️ Error initializing default settings: $e');
    }
  }

  // ============ DATA RECOVERY METHODS ============

static Future<void> tryRecoverData() async {
  try {
    print('🔄 Attempting data recovery...');
    
    final appDir = await getApplicationDocumentsDirectory();
    final hiveDir = Directory('${appDir.path}');
    
    if (await hiveDir.exists()) {
      final files = await hiveDir.list().toList();
      
      // Check if there are .hive files
      final hiveFiles = files.where((file) => 
        file is File && file.path.endsWith('.hive')).length;
      
      print('📁 Found $hiveFiles .hive files in directory');
      
      // List all hive files
      for (var file in files) {
        if (file is File && file.path.endsWith('.hive')) {
          print('  📄 ${file.path}');
        }
      }
      
      if (hiveFiles == 0) {
        print('⚠️ No .hive files found. Data may be lost.');
      } else {
        print('✅ Found existing .hive files');
      }
    }
    
    // Instead of Hive.boxNames(), we'll check if boxes are open
    print('📦 Checking box status:');
    print('  - Invoices box: ${invoiceBox.isOpen ? "Open" : "Closed"}');
    print('  - Clients box: ${clientBox.isOpen ? "Open" : "Closed"}');
    print('  - Items box: ${itemBox.isOpen ? "Open" : "Closed"}');
    print('  - Payments box: ${paymentBox.isOpen ? "Open" : "Closed"}');
    print('  - Settings box: ${settingsBox.isOpen ? "Open" : "Closed"}');
    
  } catch (e) {
    print('❌ Data recovery failed: $e');
  }
}

  // ============ BACKUP METHODS ============

  static Future<bool> createAutomaticBackup() async {
    try {
      print('💾 Creating automatic backup...');
      
      final backup = {
        'invoices': invoiceBox.values.map((i) => i.toMap()).toList(),
        'clients': clientBox.values.map((c) => c.toMap()).toList(),
        'items': itemBox.values.map((i) => i.toMap()).toList(),
        'payments': paymentBox.values.map((p) => p.toMap()).toList(),
        'backup_date': DateTime.now().toIso8601String(),
        'version': '1.0.0',
      };
      
      // Save to settings box
      await settingsBox.put('last_automatic_backup', backup);
      await settingsBox.put('last_backup_time', DateTime.now().toIso8601String());
      
      print('✅ Automatic backup created successfully');
      return true;
    } catch (e) {
      print('⚠️ Automatic backup failed: $e');
      return false;
    }
  }

  // ============ INVOICE OPERATIONS ============

  static Future<void> saveInvoice(Invoice invoice) async {
    try {
            // Check subscription limits
      final canCreate = await _checkSubscriptionLimits(
        'create_invoice',
        count: invoiceBox.length,
      );
      
      if (!canCreate) {
        throw Exception('Invoice limit reached. Please upgrade your subscription.');
      }

      await invoiceBox.put(invoice.id, invoice);
      print('💾 Invoice saved: ${invoice.invoiceNumber}');
      
      // Create automatic backup after saving
      await createAutomaticBackup();
    } catch (e) {
      print('❌ Error saving invoice: $e');
      rethrow;
    }
  }

  static Future<void> updateInvoice(Invoice invoice) async {
    try {
      final updatedInvoice = invoice.copyWith(updatedAt: DateTime.now());
      await invoiceBox.put(updatedInvoice.id, updatedInvoice);
      print('📝 Invoice updated: ${invoice.invoiceNumber}');
      
      // Create automatic backup after updating
      await createAutomaticBackup();
    } catch (e) {
      print('❌ Error updating invoice: $e');
      rethrow;
    }
  }

  static Future<void> deleteInvoice(String id) async {
    try {
      await invoiceBox.delete(id);
      print('🗑️ Invoice deleted: $id');
      
      // Create automatic backup after deleting
      await createAutomaticBackup();
    } catch (e) {
      print('❌ Error deleting invoice: $e');
      rethrow;
    }
  }

  static Invoice? getInvoice(String id) {
    return invoiceBox.get(id);
  }

  static List<Invoice> getAllInvoices() {
    try {
      return invoiceBox.values.toList();
    } catch (e) {
      print('⚠️ Error getting all invoices: $e');
      return [];
    }
  }

  static List<Invoice> getInvoicesByStatus(InvoiceStatus status) {
    try {
      return invoiceBox.values
          .where((invoice) => invoice.status == status)
          .toList();
    } catch (e) {
      print('⚠️ Error getting invoices by status: $e');
      return [];
    }
  }

  static List<Invoice> getOverdueInvoices() {
    try {
      final now = DateTime.now();
      return invoiceBox.values
          .where((invoice) =>
              invoice.dueDate.isBefore(now) &&
              !invoice.isPaid &&
              invoice.status != InvoiceStatus.cancelled)
          .toList();
    } catch (e) {
      print('⚠️ Error getting overdue invoices: $e');
      return [];
    }
  }

  // ============ CLIENT OPERATIONS ============

  static Future<void> saveClient(Client client) async {
    try {
          
      final canCreate = await _checkSubscriptionLimits(
        'create_client',
        count: clientBox.length,
      );
      
      if (!canCreate) {
        throw Exception('Client limit reached. Please upgrade your subscription.');
      }

      await clientBox.put(client.id, client);
      print('💾 Client saved: ${client.name}');
      
      // Create automatic backup after saving
      await createAutomaticBackup();
    } catch (e) {
      print('❌ Error saving client: $e');
      rethrow;
    }
  }

  static Future<void> updateClient(Client client) async {
    try {
      final updatedClient = client.copyWith(updatedAt: DateTime.now());
      await clientBox.put(updatedClient.id, updatedClient);
      print('📝 Client updated: ${client.name}');
      
      // Create automatic backup after updating
      await createAutomaticBackup();
    } catch (e) {
      print('❌ Error updating client: $e');
      rethrow;
    }
  }

  static Future<void> deleteClient(String id) async {
    try {
      await clientBox.delete(id);
      print('🗑️ Client deleted: $id');
      
      // Create automatic backup after deleting
      await createAutomaticBackup();
    } catch (e) {
      print('❌ Error deleting client: $e');
      rethrow;
    }
  }

  static Client? getClient(String id) {
    return clientBox.get(id);
  }

  static List<Client> getAllClients() {
    try {
      return clientBox.values.toList();
    } catch (e) {
      print('⚠️ Error getting all clients: $e');
      return [];
    }
  }

  static List<Client> getActiveClients() {
    try {
      return clientBox.values.where((client) => client.isActive).toList();
    } catch (e) {
      print('⚠️ Error getting active clients: $e');
      return [];
    }
  }

  // ============ ITEM OPERATIONS ============

  static Future<void> saveItem(Item item) async {
    try {
            // Check subscription limits
      final canCreate = await _checkSubscriptionLimits(
        'create_item',
        count: itemBox.length,
      );
      
      if (!canCreate) {
        throw Exception('Item limit reached. Please upgrade your subscription.');
      }

      await itemBox.put(item.id, item);
      print('💾 Item saved: ${item.name}');
    } catch (e) {
      print('❌ Error saving item: $e');
      rethrow;
    }
  }

  static Future<void> updateItem(Item item) async {
    try {
      final updatedItem = item.copyWith(updatedAt: DateTime.now());
      await itemBox.put(updatedItem.id, updatedItem);
      print('📝 Item updated: ${item.name}');
    } catch (e) {
      print('❌ Error updating item: $e');
      rethrow;
    }
  }

  static Future<void> deleteItem(String id) async {
    try {
      await itemBox.delete(id);
      print('🗑️ Item deleted: $id');
    } catch (e) {
      print('❌ Error deleting item: $e');
      rethrow;
    }
  }

  static Item? getItem(String id) {
    return itemBox.get(id);
  }

  static List<Item> getAllItems() {
    try {
      return itemBox.values.toList();
    } catch (e) {
      print('⚠️ Error getting all items: $e');
      return [];
    }
  }

  static List<Item> getActiveItems() {
    try {
      return itemBox.values.where((item) => item.isActive).toList();
    } catch (e) {
      print('⚠️ Error getting active items: $e');
      return [];
    }
  }

  // ============ PAYMENT OPERATIONS ============

  static Future<void> savePayment(Payment payment) async {
    try {
      await paymentBox.put(payment.id, payment);
      print('💾 Payment saved: \$${payment.amount}');
      
      // Create automatic backup after saving
      await createAutomaticBackup();
    } catch (e) {
      print('❌ Error saving payment: $e');
      rethrow;
    }
  }

  static List<Payment> getPaymentsByInvoice(String invoiceId) {
    try {
      return paymentBox.values
          .where((payment) => payment.invoiceId == invoiceId)
          .toList();
    } catch (e) {
      print('⚠️ Error getting payments by invoice: $e');
      return [];
    }
  }

  // ============ SETTINGS OPERATIONS ============

  static Future<void> saveSetting(String key, dynamic value) async {
    try {
      await settingsBox.put(key, value);
      print('⚙️ Setting saved: $key = $value');
    } catch (e) {
      print('❌ Error saving setting: $e');
      rethrow;
    }
  }

  static dynamic getSetting(String key, {dynamic defaultValue}) {
    try {
      return settingsBox.get(key, defaultValue: defaultValue);
    } catch (e) {
      print('⚠️ Error getting setting $key: $e');
      return defaultValue;
    }
  }

  // ============ STATISTICS ============

  static Map<String, dynamic> getDashboardStats() {
    try {
      final invoices = getAllInvoices();
      final paidInvoices = invoices.where((i) => i.isPaid);
      final overdueInvoices = getOverdueInvoices();
      final unpaidInvoices = invoices.where((i) => !i.isPaid && !i.isOverdue);

      final totalRevenue = paidInvoices.fold(0.0, (sum, invoice) => sum + invoice.total);
      final outstanding = unpaidInvoices.fold(0.0, (sum, invoice) => sum + invoice.balanceDue);
      final overdueAmount = overdueInvoices.fold(0.0, (sum, invoice) => sum + invoice.balanceDue);

      return {
        'totalInvoices': invoices.length,
        'paidInvoices': paidInvoices.length,
        'unpaidInvoices': unpaidInvoices.length,
        'overdueInvoices': overdueInvoices.length,
        'totalRevenue': totalRevenue,
        'outstanding': outstanding,
        'overdueAmount': overdueAmount,
        'totalClients': getAllClients().length,
        'activeClients': getActiveClients().length,
        'totalItems': getAllItems().length,
      };
    } catch (e) {
      print('❌ Error getting dashboard stats: $e');
      return {
        'totalInvoices': 0,
        'paidInvoices': 0,
        'unpaidInvoices': 0,
        'overdueInvoices': 0,
        'totalRevenue': 0.0,
        'outstanding': 0.0,
        'overdueAmount': 0.0,
        'totalClients': 0,
        'activeClients': 0,
        'totalItems': 0,
      };
    }
  }

  // ============ BACKUP AND RESTORE ============

  static Future<Map<String, dynamic>> createBackup() async {
    try {
      final backup = {
        'invoices': invoiceBox.values.map((i) => i.toMap()).toList(),
        'clients': clientBox.values.map((c) => c.toMap()).toList(),
        'items': itemBox.values.map((i) => i.toMap()).toList(),
        'payments': paymentBox.values.map((p) => p.toMap()).toList(),
        'settings': settingsBox.toMap(),
        'backup_date': DateTime.now().toIso8601String(),
        'version': '1.0.0',
      };

      await settingsBox.put('last_backup', DateTime.now().toIso8601String());
      print('💾 Backup created successfully');
      
      return backup;
    } catch (e) {
      print('❌ Error creating backup: $e');
      rethrow;
    }
  }

  static Future<bool> restoreBackup(Map<String, dynamic> backup) async {
    try {
      print('🔄 Restoring backup...');
      
      // Clear existing data
      await invoiceBox.clear();
      await clientBox.clear();
      await itemBox.clear();
      await paymentBox.clear();

      // Restore invoices
      if (backup['invoices'] != null) {
        for (var invoiceData in backup['invoices'] as List) {
          final invoice = Invoice.fromMap(invoiceData);
          await invoiceBox.put(invoice.id, invoice);
        }
        print('  ✅ Restored ${backup['invoices'].length} invoices');
      }

      // Restore clients
      if (backup['clients'] != null) {
        for (var clientData in backup['clients'] as List) {
          final client = Client.fromMap(clientData);
          await clientBox.put(client.id, client);
        }
        print('  ✅ Restored ${backup['clients'].length} clients');
      }

      // Restore items
      if (backup['items'] != null) {
        for (var itemData in backup['items'] as List) {
          final item = Item.fromMap(itemData);
          await itemBox.put(item.id, item);
        }
        print('  ✅ Restored ${backup['items'].length} items');
      }

      // Restore payments
      if (backup['payments'] != null) {
        for (var paymentData in backup['payments'] as List) {
          final payment = Payment.fromMap(paymentData);
          await paymentBox.put(payment.id, payment);
        }
        print('  ✅ Restored ${backup['payments'].length} payments');
      }

      // Restore settings
      if (backup['settings'] != null) {
        final settings = backup['settings'] as Map<String, dynamic>;
        for (var entry in settings.entries) {
          await settingsBox.put(entry.key, entry.value);
        }
        print('  ✅ Restored ${settings.length} settings');
      }

      print('✅ Backup restored successfully');
      return true;
    } catch (e) {
      print('❌ Restore failed: $e');
      return false;
    }
  }

  // ============ UTILITY METHODS ============

  static Future<void> clearAllData() async {
    try {
      await invoiceBox.clear();
      await clientBox.clear();
      await itemBox.clear();
      await paymentBox.clear();
      await settingsBox.clear();
      
      // Reinitialize default settings
      await _initializeDefaultSettings();
      
      print('🧹 All data cleared');
    } catch (e) {
      print('❌ Error clearing data: $e');
      rethrow;
    }
  }

  static Future<void> closeIfOpen() async {
    try {
      // Only close boxes if they've been initialized
      if (invoiceBox.isOpen) await invoiceBox.close();
      if (clientBox.isOpen) await clientBox.close();
      if (itemBox.isOpen) await itemBox.close();
      if (paymentBox.isOpen) await paymentBox.close();
      if (settingsBox.isOpen) await settingsBox.close();
      print('🔒 Database closed successfully');
    } catch (e) {
      print('⚠️ Error closing database: $e');
    }
  }

  // ============ SEARCH METHODS ============

  static List<Invoice> searchInvoices(String query) {
    try {
      if (query.isEmpty) return getAllInvoices();
      
      final lowerQuery = query.toLowerCase();
      return invoiceBox.values.where((invoice) {
        return invoice.invoiceNumber.toLowerCase().contains(lowerQuery) ||
               invoice.client.name.toLowerCase().contains(lowerQuery);
      }).toList();
    } catch (e) {
      print('⚠️ Error searching invoices: $e');
      return [];
    }
  }

  static List<Client> searchClients(String query) {
    try {
      if (query.isEmpty) return getAllClients();
      
      final lowerQuery = query.toLowerCase();
      return clientBox.values.where((client) {
        return client.name.toLowerCase().contains(lowerQuery) ||
               client.email.toLowerCase().contains(lowerQuery) ||
               (client.company?.toLowerCase().contains(lowerQuery) ?? false);
      }).toList();
    } catch (e) {
      print('⚠️ Error searching clients: $e');
      return [];
    }
  }

  static List<Item> searchItems(String query) {
    try {
      if (query.isEmpty) return getAllItems();
      
      final lowerQuery = query.toLowerCase();
      return itemBox.values.where((item) {
        return item.name.toLowerCase().contains(lowerQuery) ||
               item.description.toLowerCase().contains(lowerQuery);
      }).toList();
    } catch (e) {
      print('⚠️ Error searching items: $e');
      return [];
    }
  }

  // ============ DATA VALIDATION ============

  static Future<void> validateDatabase() async {
    try {
      print('🔍 Validating database...');
      
      final invoices = getAllInvoices();
      final clients = getAllClients();
      final items = getAllItems();
      final payments = getAllPayments();
      
      print('📊 Validation Results:');
      print('  - Invoices: ${invoices.length} records');
      print('  - Clients: ${clients.length} records');
      print('  - Items: ${items.length} records');
      print('  - Payments: ${payments.length} records');
      
      // Check for orphaned data
      final orphanedInvoices = invoices.where((invoice) {
        return getClient(invoice.client.id) == null;
      }).length;
      
      if (orphanedInvoices > 0) {
        print('⚠️ Found $orphanedInvoices orphaned invoices');
      }
      
      print('✅ Database validation complete');
    } catch (e) {
      print('❌ Database validation failed: $e');
    }
  }

  static List<Payment> getAllPayments() {
    try {
      return paymentBox.values.toList();
    } catch (e) {
      print('⚠️ Error getting all payments: $e');
      return [];
    }
  }

    // Add subscription check before operations
  static Future<bool> _checkSubscriptionLimits(String operation, {int count = 0}) async {
    try {
      final canProceed = await _subscriptionService.isSubscriptionValid();
      if (!canProceed) {
        print('⚠️ Subscription check failed for operation: $operation');
        return false;
      }

      // Check specific limits
      switch (operation) {
        case 'create_invoice':
          return await _subscriptionService.canCreateInvoice(count);
        case 'create_client':
          final limits = await _subscriptionService.getCurrentUserLimits();
          final currentCount = clientBox.length;
          return limits.maxClients == -1 || currentCount < limits.maxClients;
        case 'create_item':
          final limits = await _subscriptionService.getCurrentUserLimits();
          final currentCount = itemBox.length;
          return limits.maxItems == -1 || currentCount < limits.maxItems;
      }

      return true;
    } catch (e) {
      print('⚠️ Error checking subscription limits: $e');
      return true; // Allow operation if check fails
    }
  }


}