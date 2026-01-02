// lib/core/services/share_service.dart
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import './pdf_service.dart';
import '../models/invoice.dart';

class ShareService {
  static Future<void> shareInvoice(Invoice invoice, BuildContext context) {
    return showModalBottomSheet(
      context: context,
      builder: (context) {
        return ShareOptionsSheet(invoice: invoice);
      },
    );
  }
  
static Future<void> shareViaWhatsApp(Invoice invoice) async {
 /* try {
    final file = await PDFService.generateInvoicePDF(invoice);

    final message =
        'Invoice ${invoice.invoiceNumber} - \$${invoice.total.toStringAsFixed(2)}';

    await WhatsappShare.shareFile(
      phone: '', // optional: recipient number with country code
      filePath: [file.path], // ✅ MUST be a List<String>
      text: message,
    );
  } catch (e) {
    // fallback to text only
    await WhatsappShare.share(
      phone: '',
      text:
          'Invoice ${invoice.invoiceNumber}: \$${invoice.total.toStringAsFixed(2)}',
    );
  }  */
}

  
  static Future<void> shareViaEmail(Invoice invoice) async {
    try {
      final file = await PDFService.generateInvoicePDF(invoice);
      
      final emailUrl = Uri(
        scheme: 'mailto',
        path: invoice.client.email,
        queryParameters: {
          'subject': 'Invoice ${invoice.invoiceNumber}',
          'body': _generateEmailBody(invoice),
          'attachment': file.path,
        },
      ).toString();
      
      if (await canLaunch(emailUrl)) {
        await launch(emailUrl);
      }
    } catch (e) {
      // Fallback to share sheet
      await sharePDF(invoice);
    }
  }
  
  static Future<void> shareViaMessenger(Invoice invoice) async {
    try {
      final messengerUrl = 'fb-messenger://share?link=${Uri.encodeFull(
        'Check out invoice ${invoice.invoiceNumber}: \$${invoice.total.toStringAsFixed(2)}'
      )}';
      
      if (await canLaunch(messengerUrl)) {
        await launch(messengerUrl);
      }
    } catch (e) {
      await sharePDF(invoice);
    }
  }
  
  static Future<void> sharePDF(Invoice invoice) async {
    final file = await PDFService.generateInvoicePDF(invoice);
    await Share.shareXFiles(
      [XFile(file.path)],
      text: 'Invoice ${invoice.invoiceNumber}',
    );
  }
  
  static Future<void> saveToDevice(Invoice invoice) async {
    final file = await PDFService.generateInvoicePDF(invoice);
    // You can implement file picker to choose save location
  }
  
  static String _generateEmailBody(Invoice invoice) {
    return '''
Dear ${invoice.client.name},

Please find attached your invoice ${invoice.invoiceNumber}.

Invoice Details:
- Invoice #: ${invoice.invoiceNumber}
- Issue Date: ${invoice.issueDate.toString().split(' ')[0]}
- Due Date: ${invoice.dueDate.toString().split(' ')[0]}
- Total Amount: \$${invoice.total.toStringAsFixed(2)}

Thank you for your business!

Best regards,
Invoice Pro+ Team
''';
  }
}

class ShareOptionsSheet extends StatelessWidget {
  final Invoice invoice;
  
  ShareOptionsSheet({required this.invoice});
  
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Share Invoice',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 16),
          Wrap(
            spacing: 20,
            runSpacing: 20,
            children: [
              _buildShareOption(
                icon: Icons.picture_as_pdf,
                label: 'PDF',
                color: Colors.red,
                onTap: () {
                  Navigator.pop(context);
                  ShareService.sharePDF(invoice);
                },
              ),
              _buildShareOption(
                icon: Icons.email,
                label: 'Email',
                color: Colors.blue,
                onTap: () {
                  Navigator.pop(context);
                  ShareService.shareViaEmail(invoice);
                },
              ),
              _buildShareOption(
                icon: Icons.chat,
                label: 'WhatsApp',
                color: Colors.green,
                onTap: () {
                  Navigator.pop(context);
                  ShareService.shareViaWhatsApp(invoice);
                },
              ),
              _buildShareOption(
                icon: Icons.message,
                label: 'Messenger',
                color: Colors.blue[800]!,
                onTap: () {
                  Navigator.pop(context);
                  ShareService.shareViaMessenger(invoice);
                },
              ),
              _buildShareOption(
                icon: Icons.print,
                label: 'Print',
                color: Colors.orange,
                onTap: () {
                  Navigator.pop(context);
                  PDFService.printPDF(invoice);
                },
              ),
              _buildShareOption(
                icon: Icons.download,
                label: 'Save',
                color: Colors.purple,
                onTap: () {
                  Navigator.pop(context);
                  ShareService.saveToDevice(invoice);
                },
              ),
            ],
          ),
          SizedBox(height: 24),
          OutlinedButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
            style: OutlinedButton.styleFrom(
              minimumSize: Size(double.infinity, 50),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildShareOption({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 80,
        child: Column(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: color.withOpacity(0.3)),
              ),
              child: Icon(icon, color: color, size: 30),
            ),
            SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}