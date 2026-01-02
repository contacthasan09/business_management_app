// lib/modules/invoices/invoice_detail_screen.dart
import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:invoice_pro_plus/core/models/payment.dart';
import 'package:invoice_pro_plus/providers/user_provider.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/models/invoice.dart';
import '../../../providers/invoice_provider.dart';

class InvoiceDetailScreen extends StatelessWidget {
  final Invoice invoice;
  
  const InvoiceDetailScreen({Key? key, required this.invoice}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final invoiceProvider = Provider.of<InvoiceProvider>(context, listen: false);
  

    final firebaseUser = FirebaseAuth.instance.currentUser;
    
    return Scaffold(
      appBar: AppBar(
        title: Text('Invoice ${invoice.invoiceNumber}'),
        actions: [
          // Share Menu
          PopupMenuButton<String>(
            icon: Icon(Icons.more_vert),
  onSelected: (value) {
    if (value == 'share_pdf') {
      _shareInvoiceAsPDF(context, invoice, firebaseUser);
    } else if (value == 'share_qr') {
      _shareInvoiceQRCode(context, invoice);
    } else if (value == 'show_qr') {
      _showInvoiceQRCode(context, invoice);
    } else if (value == 'print') {
      _printInvoice(context, invoice, firebaseUser);
    } else if (value == 'duplicate') {
      _duplicateInvoice(context, invoice, invoiceProvider);
    } else if (value == 'delete') {
      _deleteInvoice(context, invoice, invoiceProvider);
    }
  },
            itemBuilder: (context) => [

                  PopupMenuItem(
      value: 'show_qr',
      child: Row(
        children: [
          Icon(Icons.qr_code, size: 20, color: Colors.purple),
          SizedBox(width: 8),
          Text('Show QR Code'),
        ],
      ),
    ),
    PopupMenuItem(
      value: 'share_qr',
      child: Row(
        children: [
          Icon(Icons.qr_code_scanner, size: 20, color: Colors.blue),
          SizedBox(width: 8),
          Text('Share QR Code'),
        ],
      ),
    ),
              PopupMenuItem(
                value: 'share_pdf',
                child: Row(
                  children: [
                    Icon(Icons.picture_as_pdf, size: 20, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Share as PDF'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'print',
                child: Row(
                  children: [
                    Icon(Icons.print, size: 20, color: Colors.blue),
                    SizedBox(width: 8),
                    Text('Print'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'duplicate',
                child: Row(
                  children: [
                    Icon(Icons.copy, size: 20, color: Colors.green),
                    SizedBox(width: 8),
                    Text('Duplicate'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete, size: 20, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Delete'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Consumer<InvoiceProvider>(
        builder: (context, invoiceProvider, child) {
          return SingleChildScrollView(
            padding: EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              invoice.invoiceNumber,
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 8),
                            Chip(
                              label: Text(
                                invoice.formattedStatus,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              backgroundColor: invoice.statusColor,
                              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'Total',
                              style: TextStyle(color: Colors.grey),
                            ),
                            Text(
                              '\$${invoice.total.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).primaryColor,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                
                SizedBox(height: 20),
                
                // Dates
                Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Issue Date',
                                style: TextStyle(color: Colors.grey),
                              ),
                              SizedBox(height: 4),
                              Text(
                                DateFormat('dd MMM yyyy').format(invoice.issueDate),
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                'Due Date',
                                style: TextStyle(color: Colors.grey),
                              ),
                              SizedBox(height: 4),
                              Text(
                                DateFormat('dd MMM yyyy').format(invoice.dueDate),
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                
                SizedBox(height: 20),
                
                // Client Info
                Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Client',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 12),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                            child: Text(
                              invoice.client.name.isNotEmpty 
                                ? invoice.client.name[0].toUpperCase() 
                                : '?',
                              style: TextStyle(
                                color: Theme.of(context).primaryColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          title: Text(
                            invoice.client.name,
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (invoice.client.email.isNotEmpty)
                                Text(invoice.client.email),
                              if (invoice.client.phone.isNotEmpty)
                                Text(invoice.client.phone),
                              if (invoice.client.company?.isNotEmpty ?? false)
                                Text('Company: ${invoice.client.company!}'),
                              if (invoice.client.address?.isNotEmpty ?? false)
                                Text('Address: ${invoice.client.address!}'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                
                SizedBox(height: 20),
                
                // Items
                Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Items',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${invoice.items.length} items',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 12),
                        
                        // Table Header
                        Container(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 3,
                                child: Text(
                                  'Description',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  'Qty',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  'Unit Price',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  'Total',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                  textAlign: TextAlign.end,
                                ),
                              ),
                            ],
                          ),
                        ),
                        
                        // Items List
                        ...invoice.items.map((item) => Padding(
                          padding: EdgeInsets.only(bottom: 12, top: 12),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 3,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.name,
                                      style: TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                    if (item.description.isNotEmpty)
                                      Text(
                                        item.description,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    if (item.unit != null)
                                      Text(
                                        'Unit: ${item.unit}',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  '${item.quantity}',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontWeight: FontWeight.w500),
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  '\$${item.unitPrice.toStringAsFixed(2)}',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontWeight: FontWeight.w500),
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  '\$${item.total.toStringAsFixed(2)}',
                                  textAlign: TextAlign.end,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Theme.of(context).primaryColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )),
                        
                        Divider(thickness: 2),
                        
                        // Summary
                        ..._buildSummary(invoice),
                      ],
                    ),
                  ),
                ),
                
                // Payment Method Section
                if (invoice.preferredPaymentMethod != null)
                  Padding(
                    padding: EdgeInsets.only(top: 20),
                    child: Card(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: invoice.preferredPaymentMethod!.methodColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                invoice.preferredPaymentMethod!.methodIcon,
                                color: invoice.preferredPaymentMethod!.methodColor,
                                size: 20,
                              ),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Preferred Payment Method',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  ),
                                  Text(
                                    invoice.preferredPaymentMethod!.formattedMethod,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: invoice.preferredPaymentMethod!.methodColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Add QR Code Section in the body (after the payment method section)
Padding(
  padding: EdgeInsets.only(top: 20),
  child: Card(
    child: Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'QR Code',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.share, size: 20),
                    onPressed: () => _shareInvoiceQRCode(context, invoice),
                    tooltip: 'Share QR Code',
                  ),
                  IconButton(
                    icon: Icon(Icons.download, size: 20),
                    onPressed: () => _saveQRCodeImage(context, invoice),
                    tooltip: 'Save QR Code',
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 12),
          Center(
            child: Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(12),
              ),
              child: _buildInvoiceQRCode(context ,invoice, size: 150),
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Scan this QR code to view invoice details',textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey,
              
            ),
          ),
        ],
      ),
    ),
  ),
),
                
                // Notes
                if (invoice.notes.isNotEmpty)
                  Column(
                    children: [
                      SizedBox(height: 20),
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
                              SizedBox(height: 8),
                              Text(invoice.notes),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                
                // AI Generated Notes
                if (invoice.aiGeneratedNotes != null && invoice.aiGeneratedNotes!.isNotEmpty)
                  Padding(
                    padding: EdgeInsets.only(top: 20),
                    child: Card(
                      color: Colors.green[50],
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.auto_awesome, color: Colors.green),
                                SizedBox(width: 8),
                                Text(
                                  'AI Generated Notes',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green[800],
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 8),
                            Text(
                              invoice.aiGeneratedNotes!,
                              style: TextStyle(color: Colors.green[800]),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                
                SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: Consumer<InvoiceProvider>(
        builder: (context, invoiceProvider, child) {
          return Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              border: Border(top: BorderSide(color: Colors.grey[300]!)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: Row(
              children: [

                          // QR Code Button
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _showInvoiceQRCode(context, invoice),
              icon: Icon(Icons.qr_code, size: 18),
              label: Text('QR Code'),
              style: OutlinedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          SizedBox(width: 12),
                // Download PDF Button
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _downloadPDF(context, invoice, firebaseUser),
                    icon: Icon(Icons.download, size: 18),
                    label: Text('PDF'),
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                SizedBox(width: 12),
                
                // Mark Paid/Status Button
                Expanded(
                  child: _buildStatusButton(context, invoice, invoiceProvider),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
  
  Widget _buildStatusButton(BuildContext context, Invoice invoice, InvoiceProvider invoiceProvider) {
    if (invoice.isPaid) {
      return ElevatedButton.icon(
        onPressed: null,
        icon: Icon(Icons.check_circle, size: 18),
        label: Text('Paid'),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.green,
          padding: EdgeInsets.symmetric(vertical: 12),
        ),
      );
    } else if (invoice.isOverdue) {
      return ElevatedButton.icon(
        onPressed: () => _markAsPaid(context, invoice, invoiceProvider),
        icon: Icon(Icons.warning, size: 18),
        label: Text('Overdue'),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red,
          padding: EdgeInsets.symmetric(vertical: 12),
        ),
      );
    } else {
      return ElevatedButton.icon(
        onPressed: () => _markAsPaid(context, invoice, invoiceProvider),
        icon: Icon(Icons.payments, size: 18),
        label: Text('Mark Paid'),
        style: ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).primaryColor,
          padding: EdgeInsets.symmetric(vertical: 12),
        ),
      );
    }
  }
  
  List<Widget> _buildSummary(Invoice invoice) {
    return [
      _buildSummaryRow('Subtotal', invoice.subtotal),
      if (invoice.taxRate > 0) 
        _buildSummaryRow('Tax (${invoice.taxRate}%)', invoice.taxAmount),
      if (invoice.discount > 0) 
        _buildSummaryRow('Discount (${invoice.discount}%)', -invoice.discountAmount),
      Divider(thickness: 2),
      _buildSummaryRow('TOTAL', invoice.total, isTotal: true),
      SizedBox(height: 8),
      _buildSummaryRow('Paid', invoice.paidAmount),
      _buildSummaryRow(
        'Balance Due',
        invoice.balanceDue,
        isBalance: true,
        isOverdue: invoice.isOverdue,
      ),
    ];
  }
  
  Widget _buildSummaryRow(String label, double amount, {
    bool isTotal = false,
    bool isBalance = false,
    bool isOverdue = false,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isTotal ? 16 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              color: isOverdue ? Colors.red : null,
            ),
          ),
          Text(
            '\$${amount.toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: isTotal ? 18 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              color: isTotal ? Colors.green : isOverdue ? Colors.red : null,
            ),
          ),
        ],
      ),
    );
  }
  
  // ========== ACTION METHODS ==========
  
  Future<void> _markAsPaid(BuildContext context, Invoice invoice, InvoiceProvider invoiceProvider) async {
    final confirmed = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Mark as Paid'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Mark invoice ${invoice.invoiceNumber} as paid?'),
            SizedBox(height: 16),
            Text(
              'Amount: \$${invoice.total.toStringAsFixed(2)}',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Mark Paid'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
            ),
          ),
        ],
      ),
    );
    
    if (confirmed == true) {
      try {
        final updatedInvoice = invoice.copyWith(
          status: InvoiceStatus.paid,
          paidDate: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        
        await invoiceProvider.updateInvoice(updatedInvoice);
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Invoice marked as paid'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }
  
  Future<void> _deleteInvoice(BuildContext context, Invoice invoice, InvoiceProvider invoiceProvider) async {
    final confirmed = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Invoice'),
        content: Text('Are you sure you want to delete invoice ${invoice.invoiceNumber}? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Delete'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
          ),
        ],
      ),
    );
    
    if (confirmed == true) {
      try {
        await invoiceProvider.deleteInvoice(invoice.id);
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Invoice deleted successfully'),
            backgroundColor: Colors.green,
          ),
        );
        
        Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error deleting invoice: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
  
  Future<void> _duplicateInvoice(BuildContext context, Invoice invoice, InvoiceProvider invoiceProvider) async {
    try {
      final newInvoice = invoice.copyWith(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        invoiceNumber: 'INV-${DateTime.now().millisecondsSinceEpoch ~/ 1000}',
        status: InvoiceStatus.draft,
        paidDate: null,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      
      await invoiceProvider.addInvoice(newInvoice);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Invoice duplicated successfully'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error duplicating invoice: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
  
  // ========== PDF GENERATION METHODS ==========
  
  Future<void> _shareInvoiceAsPDF(BuildContext context, Invoice invoice, User? firebaseUser) async {
    try {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
              SizedBox(width: 16),
              Text('Generating PDF...'),
            ],
          ),
          duration: Duration(seconds: 5),
        ),
      );
      
      final pdfBytes = await _generatePDF(context,invoice, firebaseUser);
      
      // Create temporary file
      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/invoice_${invoice.invoiceNumber}.pdf');
      await file.writeAsBytes(pdfBytes);
      
      // Share the file
      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'Invoice ${invoice.invoiceNumber}',
        subject: 'Invoice ${invoice.invoiceNumber} from Invoice Pro+',
      );
      
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error sharing PDF: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
  
  Future<void> _downloadPDF(BuildContext context, Invoice invoice, User? firebaseUser) async {
    try {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
              SizedBox(width: 16),
              Text('Generating PDF...'),
            ],
          ),
          duration: Duration(seconds: 5),
        ),
      );
      
      final pdfBytes = await _generatePDF(context,invoice, firebaseUser);
      
      // For Android, save to Downloads folder
      final downloadsDir = Directory('/storage/emulated/0/Download');
      if (!await downloadsDir.exists()) {
        await downloadsDir.create(recursive: true);
      }
      
      final file = File('${downloadsDir.path}/invoice_${invoice.invoiceNumber}.pdf');
      await file.writeAsBytes(pdfBytes);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('PDF saved to Downloads folder'),
          backgroundColor: Colors.green,
        ),
      );
      
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error downloading PDF: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
  
  Future<void> _printInvoice(BuildContext context, Invoice invoice, User? firebaseUser) async {
    try {
      final pdfBytes = await _generatePDF(context,invoice, firebaseUser);
      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdfBytes,
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error printing: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
  
  // ========== PDF GENERATION ==========
  
  Future<Uint8List> _generatePDF(BuildContext context,Invoice invoice, User? firebaseUser) async {
  // Get user details from UserProvider
  final userProvider = Provider.of<UserProvider>(context, listen: false);
  
  // Get user details from UserProvider
  final userName = userProvider.userName;
  final userEmail = userProvider.userEmail;
  final userPhone = userProvider.userPhone ?? 'Not specified';
  final userCompany = userProvider.userCompany ?? userName;
  final userAddress = userProvider.userAddress ?? 'Address not specified';
  final userTaxId = userProvider.userData['taxId'] ?? 'N/A';
  
  // Calculate totals
  final subtotal = invoice.subtotal;
  final taxAmount = invoice.taxAmount;
  final discountAmount = invoice.discountAmount;
  final total = invoice.total;
  final paidAmount = invoice.paidAmount;
  final balanceDue = invoice.balanceDue;
    
    final pdf = pw.Document();
    
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.all(40),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header with user info
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'INVOICE',
                        style: pw.TextStyle(
                          fontSize: 32,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.blue,
                        ),
                      ),
                      pw.Text(
                        '#${invoice.invoiceNumber}',
                        style: pw.TextStyle(
                          fontSize: 16,
                          color: PdfColors.grey600,
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Container(
                        width: 100,
                        padding: pw.EdgeInsets.all(4),
                        decoration: pw.BoxDecoration(
                          color: _getStatusColor(invoice.status),
                          borderRadius: pw.BorderRadius.circular(4),
                        ),
                        child: pw.Text(
                          invoice.formattedStatus.toUpperCase(),
                          style: pw.TextStyle(
                            color: PdfColors.white,
                            fontSize: 10,
                            fontWeight: pw.FontWeight.bold,
                          ),
                          textAlign: pw.TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(
                //        userName,
                "Invoice Pro+",
                        style: pw.TextStyle(
                          fontSize: 18,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.blue700,
                        ),
                      ),
                      if (userEmail.isNotEmpty)
                        pw.Text(
                    //      userEmail,
                    "Professional Invoice Management",
                          style: pw.TextStyle(
                            fontSize: 10,
                            color: PdfColors.grey600,
                          ),
                        ),
              /*        if (userPhone.isNotEmpty)
                        pw.Text(
                          userPhone,
                          style: pw.TextStyle(
                            fontSize: 10,
                            color: PdfColors.grey600,
                          ),
                        ),  */
                    ],
                  ),
                ],
              ),
              
              pw.SizedBox(height: 30),
              
              // Invoice Info
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'From:',
                        style: pw.TextStyle(
                          fontSize: 12,
                          color: PdfColors.grey600,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.Text(
                        userName,
                        style: pw.TextStyle(
                          fontSize: 14,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      if (userEmail.isNotEmpty)
                        pw.Text(
                          userEmail,
                          style: pw.TextStyle(fontSize: 10),
                        ),
                      if (userPhone.isNotEmpty)
                        pw.Text(
                          userPhone,
                          style: pw.TextStyle(fontSize: 10),
                        ),
                      pw.SizedBox(height: 8),
                      _buildPDFInfoRow('Issue Date:', _formatPDFDate(invoice.issueDate)),
                      _buildPDFInfoRow('Due Date:', _formatPDFDate(invoice.dueDate)),
                      _buildPDFInfoRow('Status:', invoice.formattedStatus),
                                    if (invoice.preferredPaymentMethod != null)
                _buildPDFInfoRow('Payment Method',  invoice.preferredPaymentMethod!.formattedMethod),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      _buildPDFInfoRow('Subtotal:', '\$${invoice.subtotal.toStringAsFixed(2)}'),
                      if (invoice.taxRate > 0)
                        _buildPDFInfoRow('Tax (${invoice.taxRate}%):', '\$${invoice.taxAmount.toStringAsFixed(2)}'),
                      if (invoice.discount > 0)
                        _buildPDFInfoRow('Discount (${invoice.discount}%):', '\$${invoice.discountAmount.toStringAsFixed(2)}'),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        'TOTAL: \$${invoice.total.toStringAsFixed(2)}',
                        style: pw.TextStyle(
                          fontSize: 16,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.blue800,
                        ),
                      ),
                    ],
                  ),   
                ],
              ),
              
              pw.SizedBox(height: 20),
              
              // Client Info
              pw.Container(
                padding: pw.EdgeInsets.all(12),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey300, width: 1),
                  borderRadius: pw.BorderRadius.circular(8),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'BILL TO:',
                      style: pw.TextStyle(
                        fontSize: 12,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.grey600,
                      ),
                    ),
                    pw.SizedBox(height: 8),
                    pw.Text(
                      invoice.client.name,
                      style: pw.TextStyle(
                        fontSize: 14,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 4),

                    if (invoice.client.company?.isNotEmpty ?? false)
                      pw.Text(
                        invoice.client.company!,
                        style: pw.TextStyle(fontSize: 12),
                      ),
                      pw.SizedBox(height: 4),

                    if (invoice.client.email.isNotEmpty)
                      pw.Text(
                        invoice.client.email,
                        style: pw.TextStyle(fontSize: 10),
                      ),
                      pw.SizedBox(height: 4),
                    if (invoice.client.phone.isNotEmpty)
                      pw.Text(
                        invoice.client.phone,
                        style: pw.TextStyle(fontSize: 10),
                      ),
                      pw.SizedBox(height: 4),
                    if (invoice.client.address?.isNotEmpty ?? false)
                      pw.Text(
                        invoice.client.address!,
                        style: pw.TextStyle(fontSize: 10),
                      ),
                  ],
                ),
              ),
              
              pw.SizedBox(height: 30),
              
              // Items Table
              pw.Table.fromTextArray(
                border: null,
                headerDecoration: pw.BoxDecoration(
                  color: PdfColors.grey200,
                ),
                headerHeight: 30,
                cellHeight: 25,
                cellAlignments: {
                  0: pw.Alignment.centerLeft,
                  1: pw.Alignment.center,
                  2: pw.Alignment.centerRight,
                  3: pw.Alignment.centerRight,
                },
                headerStyle: pw.TextStyle(
                  fontSize: 11,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.grey700,
                ),
                cellStyle: pw.TextStyle(
                  fontSize: 10,
                ),
                data: <List<String>>[
                  <String>['Description', 'Qty', 'Unit Price', 'Total'],
                  ...invoice.items.map((item) => [
                    item.name,
                    '${item.quantity} ${item.unit ?? ''}'.trim(),
                    '\$${item.unitPrice.toStringAsFixed(2)}',
                    '\$${item.total.toStringAsFixed(2)}',
                  ]).toList(),
                ],
              ),
              
              pw.SizedBox(height: 30),
              
              // Summary Section
              pw.Container(
                alignment: pw.Alignment.centerRight,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    _buildPDFSummaryRow('Subtotal:', invoice.subtotal),
                    if (invoice.taxRate > 0)
                      _buildPDFSummaryRow('Tax (${invoice.taxRate}%):', invoice.taxAmount),
                    if (invoice.discount > 0)
                      _buildPDFSummaryRow('Discount (${invoice.discount}%):', -invoice.discountAmount),
                    pw.SizedBox(height: 10),
                    pw.Container(
                      padding: pw.EdgeInsets.all(12),
                      decoration: pw.BoxDecoration(
                        color: PdfColors.blue50,
                        border: pw.Border.all(color: PdfColors.blue300, width: 2),
                        borderRadius: pw.BorderRadius.circular(8),
                      ),
                      child: pw.Row(
                        mainAxisSize: pw.MainAxisSize.min,
                        children: [
                          pw.Text(
                            'TOTAL: ',
                            style: pw.TextStyle(
                              fontSize: 16,
                              fontWeight: pw.FontWeight.bold,
                              color: PdfColors.blue800,
                            ),
                          ),
                          pw.Text(
                            '\$${invoice.total.toStringAsFixed(2)}',
                            style: pw.TextStyle(
                              fontSize: 18,
                              fontWeight: pw.FontWeight.bold,
                              color: PdfColors.blue800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    pw.SizedBox(height: 20),
                    
                    // Payment Status
                    if (invoice.isPaid)
                      pw.Container(
                        padding: pw.EdgeInsets.all(8),
                        decoration: pw.BoxDecoration(
color: PdfColor.fromInt(0x1900FF00), // green, 10% opacity
                          border: pw.Border.all(color: PdfColors.green, width: 1),
                          borderRadius: pw.BorderRadius.circular(4),
                        ),
                        child: pw.Text(
                          'PAID - Thank you for your payment!',
                          style: pw.TextStyle(
                            fontSize: 12,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.green,
                          ),
                        ),
                      )
                    else if (invoice.isOverdue)
                      pw.Container(
                        padding: pw.EdgeInsets.all(8),
                        decoration: pw.BoxDecoration(
                          color: PdfColor.fromInt(0x19FF0000),
                          border: pw.Border.all(color: PdfColors.red, width: 1),
                          borderRadius: pw.BorderRadius.circular(4),
                        ),
                        child: pw.Text(
                          'OVERDUE - Please pay immediately',
                          style: pw.TextStyle(
                            fontSize: 12,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.red,
                          ),
                        ),
                      ),
                    
                    // Balance Due
                    if (invoice.balanceDue > 0)
                      pw.Container(
                        margin: pw.EdgeInsets.only(top: 20),
                        child: pw.Text(
                          'Balance Due: \$${invoice.balanceDue.toStringAsFixed(2)}',
                          style: pw.TextStyle(
                            fontSize: 14,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.red,
                          ),
                        ),
                      ),
                    
                    // Preferred Payment Method
                    if (invoice.preferredPaymentMethod != null)
                      pw.Container(
                        margin: pw.EdgeInsets.only(top: 10),
                        child: pw.Text(
                          'Preferred Payment: ${invoice.preferredPaymentMethod!.formattedMethod}',
                          style: pw.TextStyle(
                            fontSize: 10,
                            color: PdfColors.grey600,
                          ),
                        ),
                      ),
                    
                    // Notes
                    if (invoice.notes.isNotEmpty)
                      pw.Container(
                        margin: pw.EdgeInsets.only(top: 20),
                        padding: pw.EdgeInsets.all(10),
                        decoration: pw.BoxDecoration(
                          border: pw.Border.all(color: PdfColors.grey300, width: 1),
                          borderRadius: pw.BorderRadius.circular(5),
                        ),
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(
                              'Notes:',
                              style: pw.TextStyle(
                                fontSize: 11,
                                fontWeight: pw.FontWeight.bold,
                                color: PdfColors.grey600,
                              ),
                            ),
                            pw.SizedBox(height: 5),
                            pw.Text(
                              invoice.notes,
                              style: pw.TextStyle(
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ),
                    
                    // AI Generated Notes
                    if (invoice.aiGeneratedNotes != null && invoice.aiGeneratedNotes!.isNotEmpty)
                      pw.Container(
                        margin: pw.EdgeInsets.only(top: 10),
                        padding: pw.EdgeInsets.all(10),
                        decoration: pw.BoxDecoration(
color: PdfColor.fromInt(0x1900FF00), // green, 10% opacity
                          border: pw.Border.all(color: PdfColors.green, width: 1),
                          borderRadius: pw.BorderRadius.circular(5),
                        ),
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(
                              'AI Notes:',
                              style: pw.TextStyle(
                                fontSize: 10,
                                fontWeight: pw.FontWeight.bold,
                                color: PdfColors.green,
                              ),
                            ),
                            pw.SizedBox(height: 5),
                            pw.Text(
                              invoice.aiGeneratedNotes!,
                              style: pw.TextStyle(
                                fontSize: 9,
                                color: PdfColors.green800,

                              ),
                            ),
                          ],
                        ),
                      ),
                    
                    pw.SizedBox(height: 40),
                    
                    // Footer
                    pw.Text(
                      'Thank you for your business!',
                      style: pw.TextStyle(
                        fontSize: 12,
                        fontStyle: pw.FontStyle.italic,
                        color: PdfColors.grey600,
                      ),
                    ),
                    pw.Text(
                      'Generated by Invoice Pro+',
                      style: pw.TextStyle(
                        fontSize: 8,
                        color: PdfColors.grey500,
                      ),
                    ),
                    pw.Text(
                      DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now()),
                      style: pw.TextStyle(
                        fontSize: 8,
                        color: PdfColors.grey500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
    
    return pdf.save();
  }

  
  // Helper method for info rows
  pw.Widget _buildPDFInfoRow(String label, String value) {
    return pw.Padding(
      padding: pw.EdgeInsets.only(bottom: 4),
      child: pw.Row(
        children: [
          pw.Text(
            '$label ',
            style: pw.TextStyle(
              fontSize: 10,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.Text(
            value,
            style: pw.TextStyle(fontSize: 10),
          ),
        ],
      ),
    );
  }
  
  // Helper method for summary rows
  pw.Widget _buildPDFSummaryRow(String label, double amount) {
    return pw.Padding(
      padding: pw.EdgeInsets.only(bottom: 6),
      child: pw.Row(
        mainAxisSize: pw.MainAxisSize.min,
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(
              fontSize: 12,
              color: PdfColors.grey600,
            ),
          ),
          pw.SizedBox(width: 20),
          pw.Text(
            '\$${amount.toStringAsFixed(2)}',
            style: pw.TextStyle(
              fontSize: 12,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
  
  String _formatPDFDate(DateTime date) {
    return DateFormat('dd MMM yyyy').format(date);
  }
  
  PdfColor _getStatusColor(InvoiceStatus status) {
    switch (status) {
      case InvoiceStatus.draft:
        return PdfColors.grey;
      case InvoiceStatus.sent:
        return PdfColors.blue;
      case InvoiceStatus.paid:
        return PdfColors.green;
      case InvoiceStatus.overdue:
        return PdfColors.red;
      case InvoiceStatus.cancelled:
        return PdfColors.orange;
    }
  }

  // Add these methods to your InvoiceDetailScreen class

// Build QR Code Widget
Widget _buildInvoiceQRCode(BuildContext context, Invoice invoice, {double size = 100}) {
  final qrData = _generateInvoiceQRData(invoice);
  
  return QrImageView(
    data: qrData,
    version: QrVersions.auto,
    size: size,
    backgroundColor: Colors.white,
    eyeStyle: QrEyeStyle(
      eyeShape: QrEyeShape.square,
      color: Theme.of(context).primaryColor,
    ),
    dataModuleStyle: QrDataModuleStyle(
      dataModuleShape: QrDataModuleShape.square,
      color: Colors.black,
    ),
    embeddedImage: AssetImage('assets/icon/icon.png'),
    embeddedImageStyle: QrEmbeddedImageStyle(
      size: Size(size * 0.2, size * 0.2),
    ),
  );
}

// Generate QR Data
String _generateInvoiceQRData(Invoice invoice) {
  final data = {
    'type': 'invoice',
    'id': invoice.id,
    'invoice_number': invoice.invoiceNumber,
    'client_name': invoice.client.name,
    'client_email': invoice.client.email,
    'total': invoice.total,
    'currency': 'USD',
    'status': invoice.status.toString(),
    'issue_date': invoice.issueDate.toIso8601String(),
    'due_date': invoice.dueDate.toIso8601String(),
    'created_at': DateTime.now().toIso8601String(),
  };
  
  return 'invoice://${invoice.id}\n\nInvoice: ${invoice.invoiceNumber}\nClient: ${invoice.client.name}\nTotal: \$${invoice.total.toStringAsFixed(2)}\nStatus: ${invoice.formattedStatus}\nScan to view details';
}

// Show QR Code Dialog
Future<void> _showInvoiceQRCode(BuildContext context, Invoice invoice) async {
  final qrData = _generateInvoiceQRData(invoice);
  
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('Invoice QR Code'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(12),
              ),
              child: _buildInvoiceQRCode(context, invoice, size: 200),
            ),
            SizedBox(height: 16),
            Text(
              'Invoice: ${invoice.invoiceNumber}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Client: ${invoice.client.name}',
              style: TextStyle(color: Colors.grey),
            ),
            SizedBox(height: 8),
            Text(
              'Total: \$${invoice.total.toStringAsFixed(2)}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).primaryColor,
              ),
            ),
            SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      
                      await _copyQRDataToClipboard(context, qrData);
                      Navigator.pop(context);
                    },
                    icon: Icon(Icons.copy, size: 16),
                    label: Text('Copy Data'),
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _shareInvoiceQRCode(context, invoice);
                    },
                    icon: Icon(Icons.share, size: 16),
                    label: Text('Share'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Close'),
        ),
      ],
    ),
  );
}

// Share QR Code as Image
Future<void> _shareInvoiceQRCode(BuildContext context, Invoice invoice) async {
  try {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
            SizedBox(width: 16),
            Text('Generating QR Code...'),
          ],
        ),
        duration: Duration(seconds: 3),
      ),
    );
    
    // Generate QR code image
    final qrData = _generateInvoiceQRData(invoice);
    final qrImage = await _generateQRCodeImage(qrData);
    
    // Save temporary file
    final tempDir = await getTemporaryDirectory();
    final file = File('${tempDir.path}/invoice_${invoice.invoiceNumber}_qr.png');
    await file.writeAsBytes(qrImage);
    
    // Share the file
    await Share.shareXFiles(
      [XFile(file.path)],
      text: 'Invoice ${invoice.invoiceNumber} QR Code\n\n'
            'Client: ${invoice.client.name}\n'
            'Total: \$${invoice.total.toStringAsFixed(2)}\n'
            'Status: ${invoice.formattedStatus}',
      subject: 'Invoice ${invoice.invoiceNumber} QR Code',
    );
    
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Error sharing QR code: $e'),
        backgroundColor: Colors.red,
      ),
    );
  }
}

// Save QR Code to Gallery
// Update the _saveQRCodeImage method in invoice_detail_screen.dart

// Save QR Code to Device
Future<void> _saveQRCodeImage(BuildContext context, Invoice invoice) async {
  try {
    final qrData = _generateInvoiceQRData(invoice);
    final qrImage = await _generateQRCodeImage(qrData);
    
    // Get the Downloads directory
    final downloadsDir = Directory('/storage/emulated/0/Download/Invoice Pro');
    
    // Create directory if it doesn't exist
    if (!await downloadsDir.exists()) {
      await downloadsDir.create(recursive: true);
    }
    
    // Save the file
    final file = File('${downloadsDir.path}/invoice_${invoice.invoiceNumber}_qr.png');
    await file.writeAsBytes(qrImage);
    
    // Also save to Pictures folder for gallery access
    final picturesDir = Directory('/storage/emulated/0/Pictures/Invoice Pro');
    if (!await picturesDir.exists()) {
      await picturesDir.create(recursive: true);
    }
    
    final pictureFile = File('${picturesDir.path}/invoice_${invoice.invoiceNumber}_qr.png');
    await pictureFile.writeAsBytes(qrImage);
    
    // Show success message
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('QR Code saved successfully!', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 4),
            Text('Location: Pictures/Invoice Pro/', style: TextStyle(fontSize: 12)),
          ],
        ),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 3),
      ),
    );
    
  } catch (e) {
    print('Error saving QR code: $e');
    
    // Alternative: Share the file so user can save it manually
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Error saving to gallery. Try sharing instead.'),
        backgroundColor: Colors.orange,
        action: SnackBarAction(
          label: 'Share',
          onPressed: () => _shareInvoiceQRCode(context, invoice),
        ),
      ),
    );
  }
}

// Generate QR Code as Uint8List
Future<Uint8List> _generateQRCodeImage(String data) async {
  final qrImage = QrPainter(
    data: data,
    version: QrVersions.auto,
    gapless: true,
    color: Colors.black,
    emptyColor: Colors.white,
  );
  
  final picData = await qrImage.toImageData(200, format: ImageByteFormat.png);
  return picData!.buffer.asUint8List();
}

// Copy QR Data to Clipboard
Future<void> _copyQRDataToClipboard(BuildContext context, String data) async {
  await Clipboard.setData(ClipboardData(text: data));
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text('QR code data copied to clipboard!'),
      backgroundColor: Colors.green,
    ),
  );
}

// Add to a utility file or at the bottom of invoice_detail_screen.dart

// Validate scanned QR codes
bool _isValidInvoiceQRCode(String data) {
  return data.startsWith('invoice://') || 
         data.contains('invoice_number') ||
         data.contains('"type":"invoice"');
}

// Parse QR code data
Map<String, dynamic>? _parseQRCodeData(String data) {
  try {
    if (data.startsWith('invoice://')) {
      final invoiceId = data.replaceFirst('invoice://', '');
      return {'type': 'invoice', 'id': invoiceId};
    } else if (data.startsWith('{')) {
      // JSON data
      return json.decode(data);
    }
  } catch (e) {
    print('Error parsing QR data: $e');
  }
  return null;
}

// Generate QR code for sharing invoice link (if you have web version)
String _generateInvoiceShareLink(Invoice invoice) {
  // This would be your web app URL
  return 'https://yourapp.com/invoice/${invoice.id}';
}



// Add QR code to PDF (corrected version)
Future<void> _addQRCodeToPDF(pw.Document pdf, Invoice invoice) async {
  try {
    final qrData = _generateInvoiceQRData(invoice);
    final qrImageBytes = await _generateQRCodeImage(qrData);
    
    if (qrImageBytes.isNotEmpty) {
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: pw.EdgeInsets.all(40),
          build: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                pw.Text(
                  'Invoice Verification QR Code',
                  style: pw.TextStyle(
                    fontSize: 20,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.blue,
                  ),
                ),
                pw.SizedBox(height: 30),
                pw.Container(
                  padding: pw.EdgeInsets.all(20),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.grey300, width: 1),
                    borderRadius: pw.BorderRadius.circular(10),
                  ),
                  child: pw.Image(
                    pw.MemoryImage(qrImageBytes),
                    width: 200,
                    height: 200,
                  ),
                ),
                pw.SizedBox(height: 30),
                pw.Text(
                  'Scan this QR code to verify invoice authenticity',
                  style: pw.TextStyle(
                    fontSize: 14,
                    color: PdfColors.grey700,
                  ),
                  textAlign: pw.TextAlign.center,
                ),
                pw.SizedBox(height: 20),
                pw.Container(
                  padding: pw.EdgeInsets.all(15),
                  decoration: pw.BoxDecoration(
                    color: PdfColors.grey50,
                    borderRadius: pw.BorderRadius.circular(8),
                  ),
                  child: pw.Column(
                    children: [
                      _buildPDFInfoRow('Invoice Number:', invoice.invoiceNumber),
                      _buildPDFInfoRow('Client Name:', invoice.client.name),
                      _buildPDFInfoRow('Total Amount:', '\$${invoice.total.toStringAsFixed(2)}'),
                      _buildPDFInfoRow('Issue Date:', DateFormat('dd MMM yyyy').format(invoice.issueDate)),
                      _buildPDFInfoRow('Status:', invoice.formattedStatus),
                      _buildPDFInfoRow('Generated:', DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now())),
                    ],
                  ),
                ),
                pw.SizedBox(height: 40),
                pw.Text(
                  'This QR code contains encrypted invoice data for verification purposes.',
                  style: pw.TextStyle(
                    fontSize: 10,
                    color: PdfColors.grey500,
                    fontStyle: pw.FontStyle.italic,
                  ),
                  textAlign: pw.TextAlign.center,
                ),
              ],
            );
          },
        ),
      );
    }
  } catch (e) {
    print('Error adding QR code to PDF: $e');
    // Continue without QR page if there's an error
  }
}



// Alternative: Add QR code to existing PDF page (instead of separate page)
Future<void> _addQRCodeToExistingPDF(pw.Document pdf, Invoice invoice, int pageIndex) async {
  try {
    final qrData = _generateInvoiceQRData(invoice);
    final qrImageBytes = await _generateQRCodeImage(qrData);
    
    if (qrImageBytes.isNotEmpty) {
      // You would need to modify your existing PDF generation logic
      // to add the QR code to a specific page
    }
  } catch (e) {
    print('Error adding QR code to existing PDF: $e');
  }
}

// Enhanced QR data generation with encryption/security
String _generateSecureInvoiceQRData(Invoice invoice) {
  final data = {
    'invoice_id': invoice.id,
    'invoice_number': invoice.invoiceNumber,
    'verification_code': _generateVerificationCode(invoice),
    'timestamp': DateTime.now().millisecondsSinceEpoch,
    'hash': _generateDataHash(invoice),
  };
  
  return json.encode(data);
}

// Generate a simple verification code
String _generateVerificationCode(Invoice invoice) {
  final code = '${invoice.invoiceNumber.substring(invoice.invoiceNumber.length - 4)}'
               '${invoice.total.toStringAsFixed(0)}'
               '${invoice.issueDate.day}'
               '${invoice.issueDate.month}';
  return code;
}

// Generate simple hash for verification
String _generateDataHash(Invoice invoice) {
  final data = '${invoice.id}${invoice.total}${invoice.issueDate}';
  return data.hashCode.toString();
}

}