// lib/core/services/pdf_service.dart
import 'dart:io';
import 'package:invoice_pro_plus/core/models/payment.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import 'package:pdf/widgets.dart';
import 'package:printing/printing.dart';
import '../models/invoice.dart';

class PDFService {
  // Generate PDF with user details
  static Future<File> generateInvoicePDF(
    Invoice invoice, {
    String? userName,
    String? userEmail,
    String? userPhone,
    String? userCompany,
    String? userAddress,
  }) async {
    final pdf = pw.Document();
    
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.all(40),
        build: (pw.Context context) {
          return [
            // Header with user name
            _buildHeader(invoice, userName: userName, userCompany: userCompany),
            pw.SizedBox(height: 30),
            
            // Invoice Info with user email
            _buildInvoiceInfo(invoice, userEmail: userEmail, userPhone: userPhone),
            pw.SizedBox(height: 20),
            
            // Bill To section
            _buildBillToSection(invoice),
            pw.SizedBox(height: 30),
            
            // Items Table
            _buildItemsTable(invoice),
            pw.SizedBox(height: 30),
            
            // Totals
            _buildTotals(invoice),
            pw.SizedBox(height: 40),
            
            // Footer with user contact info
            _buildFooter(
              invoice,
              userEmail: userEmail,
              userPhone: userPhone,
              userAddress: userAddress,
            ),
          ];
        },
      ),
    );
    
    // Save PDF
    final output = await getTemporaryDirectory();
    final file = File('${output.path}/invoice_${invoice.invoiceNumber}.pdf');
    await file.writeAsBytes(await pdf.save());
    
    return file;
  }
  
  // Header with user/company info
  static pw.Widget _buildHeader(
    Invoice invoice, {
    String? userName,
    String? userCompany,
  }) {
    return pw.Row(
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
                color: PdfColors.grey,
              ),
            ),
          ],
        ),
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            // Show company name if available, otherwise user name
            if (userCompany != null && userCompany.isNotEmpty)
              pw.Text(
                userCompany,
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                ),
              )
            else if (userName != null)
              pw.Text(
                userName,
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                ),
              )
            else
              pw.Text(
                'Invoice Pro+',
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            pw.Text(
              'Professional Invoice Management',
              style: pw.TextStyle(fontSize: 10),
            ),
          ],
        ),
      ],
    );
  }
  
  // Invoice info with user contact details
  static pw.Widget _buildInvoiceInfo(
    Invoice invoice, {
    String? userEmail,
    String? userPhone,
  }) {
    return pw.Container(
      padding: pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // From section
              pw.Text(
                'From:',
                style: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              if (userEmail != null) pw.Text(userEmail),
              if (userPhone != null) pw.Text(userPhone),
              pw.SizedBox(height: 8),
              
              // Invoice details
              _buildInfoRow('Issue Date:', _formatDate(invoice.issueDate)),
              _buildInfoRow('Due Date:', _formatDate(invoice.dueDate)),
              _buildInfoRow('Status:', invoice.formattedStatus),
            ],
          ),
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Text(
                'Invoice Summary',
                style: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              pw.SizedBox(height: 8),
              _buildInfoRow('Subtotal:', '\$${invoice.subtotal.toStringAsFixed(2)}'),
              if (invoice.taxRate > 0)
                _buildInfoRow('Tax:', '\$${invoice.taxAmount.toStringAsFixed(2)}'),
              if (invoice.discount > 0)
                _buildInfoRow('Discount:', '\$${invoice.discountAmount.toStringAsFixed(2)}'),
              pw.Divider(),
              _buildInfoRow(
                'Total:',
                '\$${invoice.total.toStringAsFixed(2)}',
                isBold: true,
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  // Bill To section
  static pw.Widget _buildBillToSection(Invoice invoice) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(
          child: pw.Container(
            padding: pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.grey300),
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'Bill To:',
                  style: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                pw.SizedBox(height: 8),
                pw.Text(
                  invoice.client.name,
                  style: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                if (invoice.client.company != null && invoice.client.company!.isNotEmpty)
                  pw.Text(
                    invoice.client.company!,
                    style: pw.TextStyle(fontSize: 12),
                  ),
                if (invoice.client.address != null && invoice.client.address!.isNotEmpty)
                  pw.Text(
                    invoice.client.address!,
                    style: pw.TextStyle(fontSize: 12),
                  ),
                if (invoice.client.email.isNotEmpty)
                  pw.Text(
                    invoice.client.email,
                    style: pw.TextStyle(fontSize: 12),
                  ),
                if (invoice.client.phone.isNotEmpty)
                  pw.Text(
                    invoice.client.phone,
                    style: pw.TextStyle(fontSize: 12),
                  ),
              ],
            ),
          ),
        ),
        pw.SizedBox(width: 16),
        pw.Expanded(
          child: pw.Container(
            padding: pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.grey300),
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'Payment Details:',
                  style: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                pw.SizedBox(height: 8),
                if (invoice.preferredPaymentMethod != null)
                  _buildInfoRow(
                    'Preferred Method:',
                    invoice.preferredPaymentMethod!.formattedMethod,
                  ),
                _buildInfoRow(
                  'Due Date:',
                  _formatDate(invoice.dueDate),
                ),
                _buildInfoRow(
                  'Days Until Due:',
                  invoice.daysUntilDue.toString(),
                ),
                if (invoice.isOverdue)
                  pw.Text(
                    'OVERDUE by ${invoice.daysOverdue} days',
                    style: pw.TextStyle(
                      color: PdfColors.red,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                pw.SizedBox(height: 8),
                _buildInfoRow(
                  'Balance Due:',
                  '\$${invoice.balanceDue.toStringAsFixed(2)}',
                  isBold: true,
                  color: invoice.balanceDue > 0 ? PdfColors.red : PdfColors.green,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
  
  static pw.Widget _buildInfoRow(
    String label,
    String value, {
    bool isBold = false,
    PdfColor? color,
  }) {
    return pw.Padding(
      padding: pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              fontSize: 11,
            ),
          ),
          pw.SizedBox(width: 4),
          pw.Expanded(
            child: pw.Text(
              value,
              style: pw.TextStyle(
                fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
                fontSize: 11,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  static pw.Widget _buildItemsTable(Invoice invoice) {
    return pw.Table(
      border: pw.TableBorder.all(),
      columnWidths: {
        0: pw.FlexColumnWidth(3), // Description
        1: pw.FlexColumnWidth(1), // Qty
        2: pw.FlexColumnWidth(1), // Unit Price
        3: pw.FlexColumnWidth(1), // Total
      },
      children: [
        // Header
        pw.TableRow(
          decoration: pw.BoxDecoration(color: PdfColors.grey200),
          children: [
            pw.Padding(
              padding: pw.EdgeInsets.all(10),
              child: pw.Text(
                'Description',
                style: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
            pw.Padding(
              padding: pw.EdgeInsets.all(10),
              child: pw.Text(
                'Qty',
                style: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 12,
                ),
                textAlign: pw.TextAlign.center,
              ),
            ),
            pw.Padding(
              padding: pw.EdgeInsets.all(10),
              child: pw.Text(
                'Unit Price',
                style: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 12,
                ),
                textAlign: pw.TextAlign.right,
              ),
            ),
            pw.Padding(
              padding: pw.EdgeInsets.all(10),
              child: pw.Text(
                'Total',
                style: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 12,
                ),
                textAlign: pw.TextAlign.right,
              ),
            ),
          ],
        ),
        
        // Items
        ...invoice.items.map((item) => pw.TableRow(
          children: [
            pw.Padding(
              padding: pw.EdgeInsets.all(10),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    item.name,
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  ),
                  if (item.description.isNotEmpty)
                    pw.Text(
                      item.description,
                      style: pw.TextStyle(fontSize: 10),
                    ),
                ],
              ),
            ),
            pw.Padding(
              padding: pw.EdgeInsets.all(10),
              child: pw.Text(
                '${item.quantity} ${item.unit ?? ''}'.trim(),
                textAlign: pw.TextAlign.center,
              ),
            ),
            pw.Padding(
              padding: pw.EdgeInsets.all(10),
              child: pw.Text(
                '\$${item.unitPrice.toStringAsFixed(2)}',
                textAlign: pw.TextAlign.right,
              ),
            ),
            pw.Padding(
              padding: pw.EdgeInsets.all(10),
              child: pw.Text(
                '\$${item.total.toStringAsFixed(2)}',
                textAlign: pw.TextAlign.right,
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              ),
            ),
          ],
        )).toList(),
      ],
    );
  }
  
  static pw.Widget _buildTotals(Invoice invoice) {
    return pw.Container(
      alignment: pw.Alignment.centerRight,
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.end,
        children: [
          _buildTotalRow('Subtotal:', invoice.subtotal),
          if (invoice.taxRate > 0)
            _buildTotalRow(
              'Tax (${invoice.taxRate.toStringAsFixed(1)}%):',
              invoice.taxAmount,
            ),
          if (invoice.discount > 0)
            _buildTotalRow(
              'Discount (${invoice.discount.toStringAsFixed(1)}%):',
              -invoice.discountAmount,
              isNegative: true,
            ),
          pw.Divider(),
          _buildTotalRow('TOTAL:', invoice.total, isTotal: true),
          pw.SizedBox(height: 8),
          _buildTotalRow('Amount Paid:', invoice.paidAmount),
          _buildTotalRow(
            'BALANCE DUE:',
            invoice.balanceDue,
            isBalance: true,
            isBold: true,
          ),
        ],
      ),
    );
  }
  
  static pw.Widget _buildTotalRow(
    String label,
    double amount, {
    bool isTotal = false,
    bool isBalance = false,
    bool isNegative = false,
    bool isBold = false,
  }) {
    return pw.Container(
      width: 250,
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(
              fontWeight: isBold || isTotal ? pw.FontWeight.bold : pw.FontWeight.normal,
              fontSize: isTotal ? 14 : 12,
            ),
          ),
          pw.Text(
            '\$${amount.toStringAsFixed(2)}',
            style: pw.TextStyle(
              fontWeight: isBold || isTotal ? pw.FontWeight.bold : pw.FontWeight.normal,
              fontSize: isTotal ? 16 : 12,
              color: isBalance
                  ? (amount > 0 ? PdfColors.red : PdfColors.green)
                  : (isNegative ? PdfColors.red : PdfColors.black),
            ),
          ),
        ],
      ),
    );
  }
  
  static pw.Widget _buildFooter(
    Invoice invoice, {
    String? userEmail,
    String? userPhone,
    String? userAddress,
  }) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.center,
      children: [
        pw.Divider(),
        pw.SizedBox(height: 20),
        
        // Thank you message
        pw.Text(
          'Thank you for your business!',
          style: pw.TextStyle(
            fontSize: 14,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(height: 8),
        
        // Payment terms
        pw.Text(
          'Payment Terms:',
          style: pw.TextStyle(
            fontSize: 12,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.Text(
          'Payment is due within ${invoice.daysUntilDue} days. Late payments may incur a 1.5% monthly interest charge.',
          style: pw.TextStyle(fontSize: 10),
          textAlign: pw.TextAlign.center,
        ),
        
        // Contact information
        pw.SizedBox(height: 16),
        pw.Text(
          'Contact Information:',
          style: pw.TextStyle(
            fontSize: 12,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        if (userEmail != null)
          pw.Text(
            'Email: $userEmail',
            style: pw.TextStyle(fontSize: 10),
          ),
        if (userPhone != null)
          pw.Text(
            'Phone: $userPhone',
            style: pw.TextStyle(fontSize: 10),
          ),
        if (userAddress != null)
          pw.Text(
            'Address: $userAddress',
            style: pw.TextStyle(fontSize: 10),
          ),
        
        // Invoice notes
        if (invoice.notes.isNotEmpty)
          pw.Column(
            children: [
              pw.SizedBox(height: 16),
              pw.Text(
                'Notes:',
                style: pw.TextStyle(
                  fontSize: 12,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.Text(
                invoice.notes,
                style: pw.TextStyle(fontSize: 10),
                textAlign: pw.TextAlign.center,
              ),
            ],
          ),
        
        // AI generated notes if available
        if (invoice.aiGeneratedNotes != null && invoice.aiGeneratedNotes!.isNotEmpty)
          pw.Column(
            children: [
              pw.SizedBox(height: 16),
              pw.Container(
                padding: pw.EdgeInsets.all(8),
                decoration: pw.BoxDecoration(
                  color: PdfColors.green50,
                  borderRadius: pw.BorderRadius.circular(4),
                ),
                child: pw.Column(
                  children: [
                    pw.Text(
                      'AI Generated Notes:',
                      style: pw.TextStyle(
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.green,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      invoice.aiGeneratedNotes!,
                      style: pw.TextStyle(fontSize: 9),
                      textAlign: pw.TextAlign.center,
                    ),
                  ],
                ),
              ),
            ],
          ),
        
        // Footer text
        pw.SizedBox(height: 20),
        pw.Text(
          'This is a computer-generated invoice. No signature required.',
          style: pw.TextStyle(
            fontSize: 8,
            color: PdfColors.grey,
            fontStyle: pw.FontStyle.italic,
          ),
        ),
        pw.Text(
          'Generated by Invoice Pro+',
          style: pw.TextStyle(
            fontSize: 8,
            color: PdfColors.grey,
          ),
        ),
      ],
    );
  }
  
  static String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    return '$day/$month/$year';
  }
  
  // Preview PDF
  static Future<void> previewPDF(
    Invoice invoice, {
    String? userName,
    String? userEmail,
    String? userPhone,
    String? userCompany,
    String? userAddress,
  }) async {
    final file = await generateInvoicePDF(
      invoice,
      userName: userName,
      userEmail: userEmail,
      userPhone: userPhone,
      userCompany: userCompany,
      userAddress: userAddress,
    );
    await OpenFile.open(file.path);
  }
  
  // Print PDF
  static Future<void> printPDF(
    Invoice invoice, {
    String? userName,
    String? userEmail,
    String? userPhone,
    String? userCompany,
    String? userAddress,
  }) async {
    final file = await generateInvoicePDF(
      invoice,
      userName: userName,
      userEmail: userEmail,
      userPhone: userPhone,
      userCompany: userCompany,
      userAddress: userAddress,
    );
    await Printing.layoutPdf(
      onLayout: (format) => file.readAsBytes(),
    );
  }
  
  // Save PDF to device
  static Future<File?> savePDFToDevice(
    Invoice invoice, {
    String? userName,
    String? userEmail,
    String? userPhone,
    String? userCompany,
    String? userAddress,
  }) async {
    try {
      final downloadsDirectory = await getDownloadsDirectory();
      if (downloadsDirectory == null) return null;
      
      final file = await generateInvoicePDF(
        invoice,
        userName: userName,
        userEmail: userEmail,
        userPhone: userPhone,
        userCompany: userCompany,
        userAddress: userAddress,
      );
      
      final newPath = '${downloadsDirectory.path}/Invoice_${invoice.invoiceNumber}.pdf';
      return await file.copy(newPath);
    } catch (e) {
      print('Error saving PDF: $e');
      return null;
    }
  }
  
  // Share PDF via email or other apps
  static Future<String?> getPDFPath(
    Invoice invoice, {
    String? userName,
    String? userEmail,
    String? userPhone,
    String? userCompany,
    String? userAddress,
  }) async {
    final file = await generateInvoicePDF(
      invoice,
      userName: userName,
      userEmail: userEmail,
      userPhone: userPhone,
      userCompany: userCompany,
      userAddress: userAddress,
    );
    return file.path;
  }
  
  // Generate multiple invoices as a single PDF
  static Future<File> generateBulkInvoicesPDF(
    List<Invoice> invoices, {
    String? userName,
    String? userEmail,
    String? userPhone,
    String? userCompany,
    String? userAddress,
  }) async {
    final pdf = pw.Document();
    
    for (var i = 0; i < invoices.length; i++) {
      final invoice = invoices[i];
      
      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: pw.EdgeInsets.all(40),
          build: (pw.Context context) {
            return [
              _buildHeader(invoice, userName: userName, userCompany: userCompany),
              pw.SizedBox(height: 20),
              _buildInvoiceInfo(invoice, userEmail: userEmail, userPhone: userPhone),
              pw.SizedBox(height: 20),
              _buildBillToSection(invoice),
              pw.SizedBox(height: 20),
              _buildItemsTable(invoice),
              pw.SizedBox(height: 20),
              _buildTotals(invoice),
              pw.SizedBox(height: 20),
              _buildFooter(
                invoice,
                userEmail: userEmail,
                userPhone: userPhone,
                userAddress: userAddress,
              ),
            ];
          },
        ),
      );
      
      // Add page break for next invoice
      if (i < invoices.length - 1) {
        pdf.addPage(pw.Page(build: (Context context) { return pw.Container(); })); // Blank page as separator
      }
    }
    
    final output = await getTemporaryDirectory();
    final file = File('${output.path}/bulk_invoices_${DateTime.now().millisecondsSinceEpoch}.pdf');
    await file.writeAsBytes(await pdf.save());
    
    return file;
  }
}