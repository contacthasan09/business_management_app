// Create a new service for PDF persistence
// lib/core/services/pdf_storage_service.dart
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../models/invoice.dart';

class PDFStorageService {
  static Future<File> saveGeneratedPDF(
    Invoice invoice,
    Uint8List pdfBytes, {
    String? userId,
  }) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final pdfDir = Directory('${directory.path}/pdfs');
      
      if (!await pdfDir.exists()) {
        await pdfDir.create(recursive: true);
      }
      
      final fileName = 'invoice_${invoice.invoiceNumber}_${userId ?? 'local'}_${DateTime.now().millisecondsSinceEpoch}.pdf';
      final file = File('${pdfDir.path}/$fileName');
      
      await file.writeAsBytes(pdfBytes);
      
      // Save reference in settings
      final settingsFile = File('${pdfDir.path}/pdf_references.json');
      List<String> references = [];
      
      if (await settingsFile.exists()) {
        final content = await settingsFile.readAsString();
        references = List<String>.from(json.decode(content));
      }
      
      references.add(json.encode({
        'invoiceId': invoice.id,
        'invoiceNumber': invoice.invoiceNumber,
        'fileName': fileName,
        'userId': userId,
        'createdAt': DateTime.now().toIso8601String(),
      }));
      
      await settingsFile.writeAsString(json.encode(references));
      
      return file;
    } catch (e) {
      print('❌ Error saving PDF: $e');
      rethrow;
    }
  }
  
  static Future<List<File>> getUserPDFs(String? userId) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final pdfDir = Directory('${directory.path}/pdfs');
      
      if (!await pdfDir.exists()) {
        return [];
      }
      
      final settingsFile = File('${pdfDir.path}/pdf_references.json');
      if (!await settingsFile.exists()) {
        return [];
      }
      
      final content = await settingsFile.readAsString();
      final references = List<Map<String, dynamic>>.from(json.decode(content));
      
      final userReferences = references.where((ref) => 
        ref['userId'] == userId || ref['userId'] == null
      ).toList();
      
      final files = <File>[];
      for (final ref in userReferences) {
        final file = File('${pdfDir.path}/${ref['fileName']}');
        if (await file.exists()) {
          files.add(file);
        }
      }
      
      return files;
    } catch (e) {
      print('❌ Error loading PDFs: $e');
      return [];
    }
  }
}