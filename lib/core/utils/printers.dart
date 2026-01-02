// lib/core/utils/printers.dart
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:pdf/widgets.dart' as pw;
import '../services/pdf_service.dart';
import '../models/invoice.dart';
import 'package:pdf/pdf.dart';


class Printers {
  static Future<void> printInvoice(Invoice invoice) async {
    try {
      final pdf = await PDFService.generateInvoicePDF(invoice);
      await Printing.layoutPdf(
        onLayout: (format) => pdf.readAsBytes(),
      );
    } catch (e) {
      throw Exception('Printing failed: $e');
    }
  }

  static Future<void> printMultipleInvoices(List<Invoice> invoices) async {
    final pdf = pw.Document();
    
    for (var invoice in invoices) {
      pdf.addPage(
        pw.MultiPage(
      pageFormat: PdfPageFormat.a4, // ✅ FIXED
          margin: pw.EdgeInsets.all(40),
          build: (pw.Context context) {
            return [
              _buildInvoiceHeader(invoice),
              pw.SizedBox(height: 20),
              _buildInvoiceSummary(invoice),
            ];
          },
        ),
      );
    }
    
    await Printing.layoutPdf(
      onLayout: (format) => pdf.save(),
    );
  }

  static pw.Widget _buildInvoiceHeader(Invoice invoice) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'Invoice ${invoice.invoiceNumber}',
          style: pw.TextStyle(
            fontSize: 24,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(height: 10),
        pw.Text('Date: ${_formatDate(invoice.issueDate)}'),
        pw.Text('Due Date: ${_formatDate(invoice.dueDate)}'),
        pw.Text('Status: ${invoice.formattedStatus}'),
      ],
    );
  }

  static pw.Widget _buildInvoiceSummary(Invoice invoice) {
    return pw.Table(
      border: pw.TableBorder.all(),
      children: [
        pw.TableRow(
          children: [
            pw.Padding(
              padding: pw.EdgeInsets.all(8),
              child: pw.Text('Description'),
            ),
            pw.Padding(
              padding: pw.EdgeInsets.all(8),
              child: pw.Text('Amount'),
            ),
          ],
        ),
        ...invoice.items.map((item) => pw.TableRow(
          children: [
            pw.Padding(
              padding: pw.EdgeInsets.all(8),
              child: pw.Text(item.name),
            ),
            pw.Padding(
              padding: pw.EdgeInsets.all(8),
              child: pw.Text('\$${item.total.toStringAsFixed(2)}'),
            ),
          ],
        )).toList(),
        pw.TableRow(
          children: [
            pw.Padding(
              padding: pw.EdgeInsets.all(8),
              child: pw.Text(
                'Total',
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              ),
            ),
            pw.Padding(
              padding: pw.EdgeInsets.all(8),
              child: pw.Text(
                '\$${invoice.total.toStringAsFixed(2)}',
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              ),
            ),
          ],
        ),
      ],
    );
  }

  static String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  // Thermal printer support
  static Future<void> printToThermalPrinter(Invoice invoice) async {
    // This is a simplified version for thermal printers
    // In production, use a thermal printer plugin like esc_pos_printer
    final receipt = '''
INVOICE
${invoice.invoiceNumber}
Date: ${_formatDate(invoice.issueDate)}
Due: ${_formatDate(invoice.dueDate)}
----------------
${invoice.items.map((item) => '${item.name} x${item.quantity} \$${item.total.toStringAsFixed(2)}').join('\n')}
----------------
Subtotal: \$${invoice.subtotal.toStringAsFixed(2)}
Tax: \$${invoice.taxAmount.toStringAsFixed(2)}
Discount: \$${invoice.discountAmount.toStringAsFixed(2)}
TOTAL: \$${invoice.total.toStringAsFixed(2)}
----------------
${invoice.client.name}
${invoice.client.phone}
${invoice.client.email}
----------------
Thank you!
''';

    // In production, send to thermal printer
    print(receipt);
  }

  // Print preview
  static Future<void> showPrintPreview(BuildContext context, Invoice invoice) async {
    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Print Invoice'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.print),
                title: Text('Standard Printer'),
                onTap: () async {
                  Navigator.pop(context);
                  await printInvoice(invoice);
                },
              ),
              ListTile(
                leading: Icon(Icons.receipt),
                title: Text('Thermal Printer'),
                onTap: () async {
                  Navigator.pop(context);
                  await printToThermalPrinter(invoice);
                },
              ),
              ListTile(
                leading: Icon(Icons.picture_as_pdf),
                title: Text('Save as PDF'),
                onTap: () async {
                  Navigator.pop(context);
                  await PDFService.generateInvoicePDF(invoice);
                },
              ),
            ],
          ),
        );
      },
    );
  }
}