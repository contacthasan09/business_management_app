// lib/modules/qr/qr_scanner_screen.dart - UPDATED
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:clipboard/clipboard.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:share_plus/share_plus.dart';

class QRScannerScreen extends StatefulWidget {
  @override
  _QRScannerScreenState createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends State<QRScannerScreen> {
  MobileScannerController cameraController = MobileScannerController();
  String? scannedResult;
  bool isFlashOn = false;
  bool isScanning = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('QR Code Scanner'),
        actions: [
          IconButton(
            icon: Icon(isFlashOn ? Icons.flash_on : Icons.flash_off),
            onPressed: () {
              setState(() {
                isFlashOn = !isFlashOn;
              });
              cameraController.toggleTorch();
            },
          ),
          IconButton(
            icon: Icon(isScanning ? Icons.pause : Icons.play_arrow),
            onPressed: () {
              setState(() {
                isScanning = !isScanning;
              });
              if (isScanning) {
                cameraController.start();
              } else {
                cameraController.stop();
              }
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          // QR Scanner View
          MobileScanner(
            controller: cameraController,
            onDetect: (capture) {
              final List<Barcode> barcodes = capture.barcodes;
              for (final barcode in barcodes) {
                if (barcode.rawValue != null && scannedResult != barcode.rawValue) {
                  setState(() {
                    scannedResult = barcode.rawValue;
                    isScanning = false;
                  });
                  cameraController.stop();
                  _processScannedData(barcode.rawValue!);
                  break;
                }
              }
            },
          ),
          
          // Scanner Overlay
          _buildScannerOverlay(),
          
          // Results Panel
          if (scannedResult != null)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: _buildResultPanel(),
            ),
        ],
      ),
    );
  }

  Widget _buildScannerOverlay() {
    return Center(
      child: Container(
        width: 250,
        height: 250,
        decoration: BoxDecoration(
          border: Border.all(
            color: Colors.purple,
            width: 3,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.qr_code_scanner,
              color: Colors.purple,
              size: 60,
            ),
            SizedBox(height: 10),
            Text(
              'Position QR code within frame',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultPanel() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            'Scanned Result:',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.grey[700],
            ),
          ),
          SizedBox(height: 10),
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
            ),
            child: SelectableText(
              scannedResult!,
              style: TextStyle(fontSize: 14),
              maxLines: 3,
            ),
          ),
          SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton.icon(
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: scannedResult!));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Copied to clipboard!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                },
                icon: Icon(Icons.copy),
                label: Text('Copy'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                ),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  Share.share(
                    'QR Code Content: $scannedResult',
                    subject: 'Scanned QR Code',
                  );
                },
                icon: Icon(Icons.share),
                label: Text('Share'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                ),
              ),
              ElevatedButton.icon(
                onPressed: _scanAnother,
                icon: Icon(Icons.refresh),
                label: Text('Scan Again'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _processScannedData(String data) {
    // Check if it's an invoice QR code
    if (data.startsWith('invoice://')) {
      final invoiceId = data.replaceFirst('invoice://', '');
      _showInvoiceDialog(invoiceId);
    } else if (data.startsWith('http')) {
      _showUrlDialog(data);
    } else {
      _showGenericDataDialog(data);
    }
  }

  void _showInvoiceDialog(String invoiceId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Invoice Found'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.receipt, size: 50, color: Colors.purple),
            SizedBox(height: 10),
            Text('Invoice ID: $invoiceId'),
            SizedBox(height: 20),
            Text('Do you want to open this invoice?'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Navigate to invoice detail
              // You'll need to implement this based on your app structure
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Opening invoice: $invoiceId'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: Text('Open Invoice'),
          ),
        ],
      ),
    );
  }

  void _showUrlDialog(String url) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('URL Detected'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.link, size: 50, color: Colors.blue),
            SizedBox(height: 10),
            SelectableText(url),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // You could use url_launcher here
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Opening URL...'),
                  backgroundColor: Colors.blue,
                ),
              );
            },
            child: Text('Open URL'),
          ),
        ],
      ),
    );
  }

  void _showGenericDataDialog(String data) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Scanned Content'),
        content: SingleChildScrollView(
          child: SelectableText(data),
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

  void _scanAnother() {
    setState(() {
      scannedResult = null;
      isScanning = true;
    });
    cameraController.start();
  }

  @override
  void dispose() {
    cameraController.dispose();
    super.dispose();
  }
}