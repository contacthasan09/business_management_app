// lib/modules/clients/clients_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:pdf/pdf.dart';

import '../../../core/models/client.dart';
import '../../../core/models/invoice.dart';
import '../../../providers/client_provider.dart';
import '../../../providers/invoice_provider.dart';
import '../../../core/widgets/common/custom_appbar.dart';
import '../../../core/widgets/common/custom_textfield.dart';
import '../../../core/widgets/common/empty_state.dart';

class ClientsScreen extends StatefulWidget {
  @override
  _ClientsScreenState createState() => _ClientsScreenState();
}

class _ClientsScreenState extends State<ClientsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  ClientFilter _filter = ClientFilter.all;
  bool _isLoadingPDF = false;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text;
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Clients',
        actions: [
          IconButton(
            icon: Icon(Icons.search),
            onPressed: () {
              showSearch(
                context: context,
                delegate: ClientSearchDelegate(),
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.filter_list),
            onPressed: _showFilterMenu,
          ),
        ],
      ),
      body: Consumer<ClientProvider>(
        builder: (context, provider, child) {
          final clients = _filterClients(provider.clients);
          
          if (provider.isLoading) {
            return Center(child: CircularProgressIndicator());
          }
          
          if (clients.isEmpty) {
            return EmptyClientsState(
              onAddClient: _addNewClient,
            );
          }
          
          return Column(
            children: [
              // Search Bar
              Container(
                padding: EdgeInsets.all(16),
                color: Theme.of(context).cardColor,
                child: CustomTextField(
                  controller: _searchController,
                  hintText: 'Search by name, email, phone...',
                  label: "Search Clients",
                  prefixIcon: Icon(Icons.search),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                          },
                        )
                      : null,
                ),
              ),
              
              // Stats Bar
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  border: Border(
                    bottom: BorderSide(
                      color: Theme.of(context).dividerColor,
                      width: 1,
                    ),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${clients.length} ${clients.length == 1 ? 'Client' : 'Clients'}',
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        _filter.label,
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context).primaryColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              // Clients List
              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.all(16),
                  itemCount: clients.length,
                  itemBuilder: (context, index) {
                    final client = clients[index];
                    return ClientCard(
                      client: client,
                      onTap: () => _viewClientDetails(client),
                      onGeneratePDF: () => _generateClientPDF(client),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addNewClient,
        child: Icon(Icons.person_add),
        backgroundColor: Theme.of(context).primaryColor,
      ),
    );
  }

  List<Client> _filterClients(List<Client> clients) {
    List<Client> filtered = clients;
    
    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      filtered = filtered.where((client) {
        return client.name.toLowerCase().contains(query) ||
            client.email.toLowerCase().contains(query) ||
            client.phone.toLowerCase().contains(query) ||
            client.company?.toLowerCase().contains(query) == true ||
            client.address?.toLowerCase().contains(query) == true;
      }).toList();
    }
    
    // Apply status filter
    switch (_filter) {
      case ClientFilter.active:
        filtered = filtered.where((client) => client.isActive).toList();
        break;
      case ClientFilter.inactive:
        filtered = filtered.where((client) => !client.isActive).toList();
        break;
      case ClientFilter.all:
      default:
        break;
    }
    
    return filtered;
  }

  void _showFilterMenu() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          padding: EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Filter Clients',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 16),
              ...ClientFilter.values.map((filter) {
                return RadioListTile<ClientFilter>(
                  title: Text(filter.label),
                  value: filter,
                  groupValue: _filter,
                  onChanged: (value) {
                    setState(() {
                      _filter = value!;
                    });
                    Navigator.pop(context);
                  },
                );
              }).toList(),
            ],
          ),
        );
      },
    );
  }

  void _addNewClient() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CreateClientScreen(),
      ),
    );
  }

  void _viewClientDetails(Client client) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ClientDetailScreen(client: client),
      ),
    );
  }

  Future<void> _generateClientPDF(Client client) async {
    setState(() {
      _isLoadingPDF = true;
    });

    try {
      final pdf = await _createClientPDF(client);
      final output = await getTemporaryDirectory();
      final file = File('${output.path}/client_${client.id}.pdf');
      await file.writeAsBytes(await pdf.save());

      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'Client Details: ${client.name}',
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to generate PDF: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isLoadingPDF = false;
      });
    }
  }

/*  Future<pw.Document> _createClientPDF(Client client) async {
    final invoiceProvider = Provider.of<InvoiceProvider>(context, listen: false);
    final clientInvoices = invoiceProvider.getInvoicesByClientId(client.id);
    
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Header(
                level: 0,
                child: pw.Text(
                  'Client Report',
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.SizedBox(height: 20),
              
              // Client Information
              pw.Text(
                'Client Information',
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 10),
              pw.Row(
                children: [
                  pw.Text('Name: ', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                  pw.Text(client.name),
                ],
              ),
              pw.Row(
                children: [
                  pw.Text('Email: ', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                  pw.Text(client.email),
                ],
              ),
              pw.Row(
                children: [
                  pw.Text('Phone: ', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                  pw.Text(client.phone),
                ],
              ),
              if (client.company != null)
                pw.Row(
                  children: [
                    pw.Text('Company: ', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    pw.Text(client.company!),
                  ],
                ),
              if (client.address != null)
                pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('Address: ', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    pw.Expanded(child: pw.Text(client.address!)),
                  ],
                ),
              
              pw.SizedBox(height: 20),
              
              // Client Statistics
              pw.Text(
                'Client Statistics',
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 10),
              
              if (clientInvoices.isNotEmpty) ...[
                final totalSpent = clientInvoices
                    .where((invoice) => invoice.isPaid)
                    .fold(0.0, (sum, invoice) => sum + invoice.total);
                
                final outstanding = clientInvoices
                    .where((invoice) => !invoice.isPaid)
                    .fold(0.0, (sum, invoice) => sum + invoice.balanceDue);
                
                final totalInvoices = clientInvoices.length;
                final paidInvoices = clientInvoices.where((invoice) => invoice.isPaid).length;
                
                pw.Row(
                  children: [
                    pw.Text('Total Invoices: ', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    pw.Text(totalInvoices.toString()),
                  ],
                ),
                pw.Row(
                  children: [
                    pw.Text('Paid Invoices: ', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    pw.Text(paidInvoices.toString()),
                  ],
                ),
                pw.Row(
                  children: [
                    pw.Text('Total Spent: ', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    pw.Text('\$${totalSpent.toStringAsFixed(2)}'),
                  ],
                ),
                pw.Row(
                  children: [
                    pw.Text('Outstanding: ', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    pw.Text('\$${outstanding.toStringAsFixed(2)}'),
                  ],
                ),
                
                pw.SizedBox(height: 20),
                
                // Recent Invoices
                pw.Text(
                  'Recent Invoices',
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 10),
                
                for (final invoice in clientInvoices.take(5))
                  pw.Container(
                    margin: pw.EdgeInsets.only(bottom: 8),
                    padding: pw.EdgeInsets.all(8),
                    decoration: pw.BoxDecoration(
                      border: pw.Border.all(color: PdfColors.grey),
                      borderRadius: pw.BorderRadius.circular(4),
                    ),
                    child: pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text('Invoice: ${invoice.invoiceNumber}'),
                            pw.Text(
                              DateFormat('dd/MM/yyyy').format(invoice.issueDate),
                              style: pw.TextStyle(fontSize: 10),
                            ),
                          ],
                        ),
                        pw.Text(
                          '\$${invoice.total.toStringAsFixed(2)}',
                          style: pw.TextStyle(
                            fontWeight: pw.FontWeight.bold,
                            color: invoice.isPaid ? PdfColors.green : PdfColors.red,
                          ),
                        ),
                      ],
                    ),
                  ),
              ] else
                pw.Text('No invoices found for this client.'),
            ],
          );
        },
      ),
    );

    return pdf;
  }   */
Future<pw.Document> _createClientPDF(Client client) async {
  final invoiceProvider = Provider.of<InvoiceProvider>(context, listen: false);
  final clientInvoices = invoiceProvider.getInvoicesByClientId(client.id);
  
  final pdf = pw.Document();

  pdf.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      build: (pw.Context context) {
        // Calculate statistics
        double totalSpent = 0.0;
        double outstanding = 0.0;
        int totalInvoices = 0;
        int paidInvoices = 0;
        
        if (clientInvoices.isNotEmpty) {
          totalInvoices = clientInvoices.length;
          paidInvoices = clientInvoices.where((invoice) => invoice.isPaid).length;
          totalSpent = clientInvoices
              .where((invoice) => invoice.isPaid)
              .fold(0.0, (sum, invoice) => sum + invoice.total);
          outstanding = clientInvoices
              .where((invoice) => !invoice.isPaid)
              .fold(0.0, (sum, invoice) => sum + invoice.balanceDue);
        }
        
        // Build PDF content
        final children = <pw.Widget>[
          pw.Header(
            level: 0,
            child: pw.Text(
              'Client Report',
              style: pw.TextStyle(
                fontSize: 24,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ),
          pw.SizedBox(height: 20),
          
          // Client Information
          pw.Text(
            'Client Information',
            style: pw.TextStyle(
              fontSize: 18,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 10),
          pw.Row(
            children: [
              pw.Text('Name: ', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.Text(client.name),
            ],
          ),
          pw.Row(
            children: [
              pw.Text('Email: ', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.Text(client.email),
            ],
          ),
          pw.Row(
            children: [
              pw.Text('Phone: ', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.Text(client.phone),
            ],
          ),
        ];

        // Add company if exists
        if (client.company != null) {
          children.add(pw.Row(
            children: [
              pw.Text('Company: ', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.Text(client.company!),
            ],
          ));
        }

        // Add address if exists
        if (client.address != null) {
          children.add(pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('Address: ', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.Expanded(child: pw.Text(client.address!)),
            ],
          ));
        }
        
        children.addAll([
          pw.SizedBox(height: 20),
          
          // Client Statistics
          pw.Text(
            'Client Statistics',
            style: pw.TextStyle(
              fontSize: 18,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 10),
          pw.Row(
            children: [
              pw.Text('Total Invoices: ', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.Text(totalInvoices.toString()),
            ],
          ),
          pw.Row(
            children: [
              pw.Text('Paid Invoices: ', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.Text(paidInvoices.toString()),
            ],
          ),
          pw.Row(
            children: [
              pw.Text('Total Spent: ', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.Text('\$${totalSpent.toStringAsFixed(2)}'),
            ],
          ),
          pw.Row(
            children: [
              pw.Text('Outstanding: ', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.Text('\$${outstanding.toStringAsFixed(2)}'),
            ],
          ),
        ]);

        // Add recent invoices if they exist
        if (clientInvoices.isNotEmpty) {
          children.addAll([
            pw.SizedBox(height: 20),
            // Recent Invoices
            pw.Text(
              'Recent Invoices',
              style: pw.TextStyle(
                fontSize: 18,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.SizedBox(height: 10),
          ]);

          // Add each invoice (max 5)
          for (final invoice in clientInvoices.take(5)) {
            children.add(
              pw.Container(
                margin: pw.EdgeInsets.only(bottom: 8),
                padding: pw.EdgeInsets.all(8),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey),
                  borderRadius: pw.BorderRadius.circular(4),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text('Invoice: ${invoice.invoiceNumber}'),
                        pw.Text(
                          DateFormat('dd/MM/yyyy').format(invoice.issueDate),
                          style: pw.TextStyle(fontSize: 10),
                        ),
                      ],
                    ),
                    pw.Text(
                      '\$${invoice.total.toStringAsFixed(2)}',
                      style: pw.TextStyle(
                        fontWeight: pw.FontWeight.bold,
                        color: invoice.isPaid ? PdfColors.green : PdfColors.red,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
        } else {
          children.addAll([
            pw.SizedBox(height: 20),
            pw.Text('No invoices found for this client.'),
          ]);
        }

        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: children,
        );
      },
    ),
  );

  return pdf;
}

}

// Create Client Screen
class CreateClientScreen extends StatefulWidget {
  @override
  _CreateClientScreenState createState() => _CreateClientScreenState();
}

class _CreateClientScreenState extends State<CreateClientScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _companyController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _websiteController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  
  bool _isActive = true;
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Add New Client'),
        actions: [
          IconButton(
            icon: Icon(Icons.save),
            onPressed: _saveClient,
          ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Basic Information
                    Card(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Basic Information',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 16),
                            
                            CustomTextField(
                              label: 'Full Name *',
                              controller: _nameController,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Name is required';
                                }
                                return null;
                              },
                              prefixIcon: Icon(Icons.person),
                            ),
                            SizedBox(height: 12),
                            
                            CustomTextField(
                              label: 'Email Address',
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              prefixIcon: Icon(Icons.email),
                              validator: (value) {
                                if (value != null && value.isNotEmpty) {
                                  final emailRegex = RegExp(
                                    r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$'
                                  );
                                  if (!emailRegex.hasMatch(value)) {
                                    return 'Enter a valid email';
                                  }
                                }
                                return null;
                              },
                            ),
                            SizedBox(height: 12),
                            
                            CustomTextField(
                              label: 'Phone Number',
                              controller: _phoneController,
                              keyboardType: TextInputType.phone,
                              prefixIcon: Icon(Icons.phone),
                            ),
                            SizedBox(height: 12),
                            
                            SwitchListTile(
                              title: Text('Active Client'),
                              subtitle: Text('Deactivate to hide from lists'),
                              value: _isActive,
                              onChanged: (value) {
                                setState(() {
                                  _isActive = value;
                                });
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    SizedBox(height: 16),
                    
                    // Company Information
                    Card(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Company Information',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 16),
                            
                            CustomTextField(
                              label: 'Company Name',
                              controller: _companyController,
                              prefixIcon: Icon(Icons.business),
                            ),
                            SizedBox(height: 12),
                            
                            CustomTextField(
                              label: 'Website',
                              controller: _websiteController,
                              keyboardType: TextInputType.url,
                              prefixIcon: Icon(Icons.language),
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    SizedBox(height: 16),
                    
                    // Address
                    Card(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Address',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 16),
                            
                            CustomTextField(
                              label: 'Street Address',
                              controller: _addressController,
                              maxLines: 3,
                              prefixIcon: Icon(Icons.location_on),
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    SizedBox(height: 16),
                    
                    // Notes
                    Card(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Notes',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 16),
                            
                            TextFormField(
                              controller: _notesController,
                              maxLines: 4,
                              decoration: InputDecoration(
                                hintText: 'Add any notes about this client...',
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    SizedBox(height: 32),
                    
                    // Action Buttons
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            child: Text('Cancel'),
                            style: OutlinedButton.styleFrom(
                              padding: EdgeInsets.symmetric(vertical: 16),
                            ),
                          ),
                        ),
                        SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _saveClient,
                            child: Text('Save Client'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Theme.of(context).primaryColor,
                              padding: EdgeInsets.symmetric(vertical: 16),
                            ),
                          ),
                        ),
                      ],
                    ),
                    
                    SizedBox(height: 40),
                  ],
                ),
              ),
            ),
    );
  }

  Future<void> _saveClient() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        final provider = Provider.of<ClientProvider>(context, listen: false);
        
        final newClient = Client(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          name: _nameController.text,
          email: _emailController.text,
          phone: _phoneController.text,
          company: _companyController.text.isNotEmpty ? _companyController.text : null,
          address: _addressController.text.isNotEmpty ? _addressController.text : null,
          website: _websiteController.text.isNotEmpty ? _websiteController.text : null,
          notes: _notesController.text,
          isActive: _isActive,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        await provider.addClient(newClient);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Client added successfully'),
            backgroundColor: Colors.green,
          ),
        );

        Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save client: $e'),
            backgroundColor: Colors.red,
          ),
        );
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _companyController.dispose();
    _addressController.dispose();
    _websiteController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}

// Client Detail Screen
class ClientDetailScreen extends StatefulWidget {
  final Client client;

  const ClientDetailScreen({Key? key, required this.client}) : super(key: key);

  @override
  _ClientDetailScreenState createState() => _ClientDetailScreenState();
}

class _ClientDetailScreenState extends State<ClientDetailScreen> {
  final TextEditingController _searchInvoiceController = TextEditingController();
  String _invoiceSearchQuery = '';
  
  @override
  Widget build(BuildContext context) {
    final invoiceProvider = Provider.of<InvoiceProvider>(context);
    final clientInvoices = invoiceProvider.getInvoicesByClientId(widget.client.id)
        .where((invoice) {
          if (_invoiceSearchQuery.isEmpty) return true;
          return invoice.invoiceNumber.toLowerCase().contains(_invoiceSearchQuery.toLowerCase()) ||
                 invoice.client.name.toLowerCase().contains(_invoiceSearchQuery.toLowerCase());
        })
        .toList();
    
    final stats = invoiceProvider.getClientStats(widget.client.id);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.client.name),
          actions: [
            IconButton(
              icon: Icon(Icons.edit),
              onPressed: () => _editClient(),
            ),
            IconButton(
              icon: Icon(Icons.picture_as_pdf),
              onPressed: () => _generateClientPDF(widget.client),
            ),
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'export') {
                  _generateClientPDF(widget.client);
                } else if (value == 'delete') {
                  _deleteClient();
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'export',
                  child: Row(
                    children: [
                      Icon(Icons.picture_as_pdf, size: 20),
                      SizedBox(width: 8),
                      Text('Export as PDF'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete, size: 20, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Delete Client', style: TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              ],
            ),
          ],
          bottom: TabBar(
            tabs: [
              Tab(text: 'Overview'),
              Tab(text: 'Invoices'),
              Tab(text: 'Activity'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Overview Tab
            SingleChildScrollView(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Client Info Card
                  Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 60,
                                height: 60,
                                decoration: BoxDecoration(
                                  color: Theme.of(context).primaryColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                child: Center(
                                  child: Text(
                                    widget.client.name[0].toUpperCase(),
                                    style: TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: Theme.of(context).primaryColor,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      widget.client.name,
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    if (widget.client.company != null)
                                      Text(
                                        widget.client.company!,
                                        style: TextStyle(
                                          color: Theme.of(context).hintColor,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: widget.client.isActive
                                      ? Colors.green.withOpacity(0.1)
                                      : Colors.red.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Text(
                                  widget.client.isActive ? 'Active' : 'Inactive',
                                  style: TextStyle(
                                    color: widget.client.isActive ? Colors.green : Colors.red,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 20),
                          
                          // Contact Info
                          _buildInfoRow(Icons.email, widget.client.email),
                          if (widget.client.phone.isNotEmpty)
                            _buildInfoRow(Icons.phone, widget.client.phone),
                          if (widget.client.address != null)
                            _buildInfoRow(Icons.location_on, widget.client.address!),
                          if (widget.client.website != null)
                            _buildInfoRow(Icons.language, widget.client.website!),
                          
                          SizedBox(height: 20),
                          
                          if (widget.client.notes != null && widget.client.notes!.isNotEmpty)
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Notes:',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                SizedBox(height: 8),
                                Text(
                                  widget.client.notes!,
                                  style: TextStyle(
                                    color: Theme.of(context).hintColor,
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                  
                  SizedBox(height: 20),
                  
                  // Stats Cards
                  Text(
                    'Client Statistics',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 16),
                  
                  GridView.count(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.5,
                    children: [
                      _buildStatCard(
                        'Total Spent',
                        '\$${(stats['totalSpent'] ?? 0).toStringAsFixed(2)}',
                        Icons.attach_money,
                        Colors.green,
                      ),
                      _buildStatCard(
                        'Outstanding',
                        '\$${(stats['totalOutstanding'] ?? 0).toStringAsFixed(2)}',
                        Icons.pending,
                        Colors.orange,
                      ),
                      _buildStatCard(
                        'Total Invoices',
                        (stats['totalInvoices'] ?? 0).toString(),
                        Icons.receipt,
                        Colors.blue,
                      ),
                      _buildStatCard(
                        'Overdue',
                        '\$${(stats['totalOverdue'] ?? 0).toStringAsFixed(2)}',
                        Icons.warning,
                        Colors.red,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            // Invoices Tab
            Column(
              children: [
                // Search Bar
                Padding(
                  padding: EdgeInsets.all(16),
                  child: CustomTextField(
                    controller: _searchInvoiceController,
                    hintText: 'Search invoices by number or name...',
                    label: 'Search Invoices',
                    prefixIcon: Icon(Icons.search),
                    suffixIcon: _invoiceSearchQuery.isNotEmpty
                        ? IconButton(
                            icon: Icon(Icons.clear),
                            onPressed: () {
                              _searchInvoiceController.clear();
                              setState(() {
                                _invoiceSearchQuery = '';
                              });
                            },
                          )
                        : null,
                    onChanged: (value) {
                      setState(() {
                        _invoiceSearchQuery = value;
                      });
                    },
                  ),
                ),
                
                Expanded(
                  child: clientInvoices.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.receipt_long,
                                size: 64,
                                color: Colors.grey[400],
                              ),
                              SizedBox(height: 16),
                              Text(
                                'No invoices found',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          itemCount: clientInvoices.length,
                          itemBuilder: (context, index) {
                            final invoice = clientInvoices[index];
                            return Card(
                              margin: EdgeInsets.only(bottom: 12),
                              child: ListTile(
                                leading: Container(
                                  padding: EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: invoice.isPaid
                                        ? Colors.green.withOpacity(0.1)
                                        : invoice.isOverdue
                                            ? Colors.red.withOpacity(0.1)
                                            : Colors.blue.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    invoice.isPaid
                                        ? Icons.check_circle
                                        : invoice.isOverdue
                                            ? Icons.warning
                                            : Icons.pending,
                                    color: invoice.isPaid
                                        ? Colors.green
                                        : invoice.isOverdue
                                            ? Colors.red
                                            : Colors.blue,
                                  ),
                                ),
                                title: Text(
                                  invoice.invoiceNumber,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      DateFormat('dd/MM/yyyy').format(invoice.issueDate),
                                      style: TextStyle(fontSize: 12),
                                    ),
                                    Text(
                                      '\$${invoice.total.toStringAsFixed(2)}',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: invoice.isPaid ? Colors.green : Colors.red,
                                      ),
                                    ),
                                  ],
                                ),
                                trailing: Icon(Icons.chevron_right),
                                onTap: () => _viewInvoice(invoice),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
            
            // Activity Tab
            Center(
              child: Text(
                'Activity log will appear here',
                style: TextStyle(color: Colors.grey),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.grey),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      color: color.withOpacity(0.1),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            SizedBox(height: 12),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _editClient() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditClientScreen(client: widget.client),
      ),
    ).then((_) {
      setState(() {});
    });
  }

  void _deleteClient() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Client'),
        content: Text('Are you sure you want to delete ${widget.client.name}? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              try {
                final provider = Provider.of<ClientProvider>(context, listen: false);
                await provider.deleteClient(widget.client.id);
                
                Navigator.pop(context); // Close dialog
                Navigator.pop(context); // Go back to clients list
                
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Client deleted successfully'),
                    backgroundColor: Colors.green,
                  ),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Failed to delete client: $e'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  void _viewInvoice(Invoice invoice) {
    Navigator.pushNamed(
      context,
      '/invoice-detail',
      arguments: invoice,
    );
  }

  Future<void> _generateClientPDF(Client client) async {
    // Similar to the PDF generation method in ClientsScreen
    // You can reuse the same logic
  }
}

// Edit Client Screen (similar to Create but with existing data)
class EditClientScreen extends StatefulWidget {
  final Client client;

  const EditClientScreen({Key? key, required this.client}) : super(key: key);

  @override
  _EditClientScreenState createState() => _EditClientScreenState();
}

class _EditClientScreenState extends State<EditClientScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _companyController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _websiteController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  
  bool _isActive = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.client.name;
    _emailController.text = widget.client.email;
    _phoneController.text = widget.client.phone;
    _companyController.text = widget.client.company ?? '';
    _addressController.text = widget.client.address ?? '';
    _websiteController.text = widget.client.website ?? '';
    _notesController.text = widget.client.notes ?? '';
    _isActive = widget.client.isActive;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Edit Client'),
        actions: [
          IconButton(
            icon: Icon(Icons.save),
            onPressed: _updateClient,
          ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Same form as CreateClientScreen
                    Card(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Basic Information',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 16),
                            
                            CustomTextField(
                              label: 'Full Name *',
                              controller: _nameController,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Name is required';
                                }
                                return null;
                              },
                              prefixIcon: Icon(Icons.person),
                            ),
                            SizedBox(height: 12),
                            
                            CustomTextField(
                              label: 'Email Address',
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              prefixIcon: Icon(Icons.email),
                            ),
                            SizedBox(height: 12),
                            
                            CustomTextField(
                              label: 'Phone Number',
                              controller: _phoneController,
                              keyboardType: TextInputType.phone,
                              prefixIcon: Icon(Icons.phone),
                            ),
                            SizedBox(height: 12),
                            
                            SwitchListTile(
                              title: Text('Active Client'),
                              subtitle: Text('Deactivate to hide from lists'),
                              value: _isActive,
                              onChanged: (value) {
                                setState(() {
                                  _isActive = value;
                                });
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    // Add other form sections similar to CreateClientScreen
                    // ... [Rest of the form]
                    
                    SizedBox(height: 32),
                    
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            child: Text('Cancel'),
                          ),
                        ),
                        SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _updateClient,
                            child: Text('Update'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Theme.of(context).primaryColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Future<void> _updateClient() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        final provider = Provider.of<ClientProvider>(context, listen: false);
        
        final updatedClient = widget.client.copyWith(
          name: _nameController.text,
          email: _emailController.text,
          phone: _phoneController.text,
          company: _companyController.text.isNotEmpty ? _companyController.text : null,
          address: _addressController.text.isNotEmpty ? _addressController.text : null,
          website: _websiteController.text.isNotEmpty ? _websiteController.text : null,
          notes: _notesController.text,
          isActive: _isActive,
          updatedAt: DateTime.now(),
        );

        await provider.updateClient(updatedClient);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Client updated successfully'),
            backgroundColor: Colors.green,
          ),
        );

        Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update client: $e'),
            backgroundColor: Colors.red,
          ),
        );
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _companyController.dispose();
    _addressController.dispose();
    _websiteController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}

// Search Delegate
class ClientSearchDelegate extends SearchDelegate<String> {
  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: Icon(Icons.arrow_back),
      onPressed: () {
        close(context, '');
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    final provider = Provider.of<ClientProvider>(context);
    final results = provider.searchClients(query);
    
    return _buildResultsList(results, context);
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    final provider = Provider.of<ClientProvider>(context);
    final suggestions = provider.searchClients(query);
    
    return _buildResultsList(suggestions, context);
  }

  Widget _buildResultsList(List<Client> clients, BuildContext context) {
    if (clients.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'No clients found',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      );
    }
    
    return ListView.builder(
      padding: EdgeInsets.all(16),
      itemCount: clients.length,
      itemBuilder: (context, index) {
        final client = clients[index];
        return ClientCard(
          client: client,
          onTap: () {
            close(context, '');
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ClientDetailScreen(client: client),
              ),
            );
          },
          onGeneratePDF: () {
            // You can add PDF generation here if needed
          },
        );
      },
    );
  }

  @override
  ThemeData appBarTheme(BuildContext context) {
    return Theme.of(context).copyWith(
      appBarTheme: AppBarTheme(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
      ),
    );
  }
}

// Empty State Widget
class EmptyClientsState extends StatelessWidget {
  final VoidCallback onAddClient;

  const EmptyClientsState({Key? key, required this.onAddClient}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.people,
              size: 80,
              color: Colors.grey[400],
            ),
            SizedBox(height: 24),
            Text(
              'No Clients Yet',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.grey[600],
              ),
            ),
            SizedBox(height: 12),
            Text(
              'Add your first client to get started',textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[500],
                
              ),
            ),
            SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: onAddClient,
              icon: Icon(Icons.person_add),
              label: Text('Add First Client'),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Client Card Widget (Updated with PDF button)
class ClientCard extends StatelessWidget {
  final Client client;
  final VoidCallback onTap;
  final VoidCallback onGeneratePDF;

  const ClientCard({
    Key? key,
    required this.client,
    required this.onTap,
    required this.onGeneratePDF,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Row(
            children: [
              // Avatar
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Center(
                  child: Text(
                    client.name[0].toUpperCase(),
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                ),
              ),
              
              SizedBox(width: 16),
              
              // Client Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      client.name,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 4),
                    if (client.company != null)
                      Text(
                        client.company!,
                        style: TextStyle(
                          fontSize: 14,
                          color: Theme.of(context).hintColor,
                        ),
                      ),
                    Text(
                      client.email,
                      style: TextStyle(
                        fontSize: 14,
                        color: Theme.of(context).hintColor,
                      ),
                    ),
                  ],
                ),
              ),
              
              // Action Buttons
              Column(
                children: [
                  // Status Badge
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    margin: EdgeInsets.only(bottom: 4),
                    decoration: BoxDecoration(
                      color: client.isActive
                          ? Colors.green.withOpacity(0.1)
                          : Colors.grey.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      client.isActive ? 'Active' : 'Inactive',
                      style: TextStyle(
                        fontSize: 12,
                        color: client.isActive ? Colors.green : Colors.grey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  
                  // PDF Button
                  IconButton(
                    icon: Icon(Icons.picture_as_pdf, size: 20),
                    color: Theme.of(context).primaryColor,
                    onPressed: onGeneratePDF,
                    tooltip: 'Generate PDF Report',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum ClientFilter {
  all('All Clients'),
  active('Active'),
  inactive('Inactive');
  
  final String label;
  const ClientFilter(this.label);
}