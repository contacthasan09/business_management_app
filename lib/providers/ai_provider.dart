// lib/providers/ai_provider.dart
import 'package:flutter/material.dart';
import '../core/services/ai_service.dart';
import '../core/models/client.dart';
import '../core/models/invoice.dart';
import '../core/models/ai_prompt.dart';

class AIProvider extends ChangeNotifier {
  bool _isGenerating = false;
  String? _error;
  AIResponse? _lastResponse;
  Map<String, dynamic> _usageStats = {};

  bool get isGenerating => _isGenerating;
  String? get error => _error;
  AIResponse? get lastResponse => _lastResponse;
  Map<String, dynamic> get usageStats => _usageStats;

  AIProvider() {
    _updateUsageStats();
  }

  Future<AIResponse> generateInvoiceContent({
    required String businessType,
    Client? client,
    List<InvoiceItem>? items,
    String? customPrompt,
  }) async {
    try {
      _isGenerating = true;
      _error = null;
      notifyListeners();

      final prompt = customPrompt ?? '''
Generate professional invoice content for a $businessType business.
${client != null ? 'Client: ${client.name}' : ''}
${items != null ? 'Items: ${items.map((i) => i.name).join(', ')}' : ''}

Include:
1. Professional invoice notes
2. Payment terms
3. Thank you message
4. Contact information

Make it professional and clear.
''';

      final response = await AIService.generateInvoiceContent(
        AIPrompt(
          prompt: prompt,
          variables: {
            'businessType': businessType,
            'client': client?.name ?? '',
            'items': items?.map((i) => i.name).toList() ?? [],
          },
          type: PromptType.invoiceDescription,
        ),
      );

      _lastResponse = response;
      _updateUsageStats();

      return response;
    } catch (e) {
      _error = 'AI generation failed: $e';
      return AIResponse(success: false, error: _error);
    } finally {
      _isGenerating = false;
      notifyListeners();
    }
  }

  Future<AIResponse> generateInvoiceNotes({
    required Client? client,
    required List<InvoiceItem> items,
    required double total,
    String? specialInstructions,
  }) async {
    try {
      _isGenerating = true;
      _error = null;
      notifyListeners();

      final response = await AIService.generateInvoiceDescription(
        clientName: client?.name ?? 'Valued Client',
        services: items.map((item) => item.name).toList(),
        totalAmount: total,
        specialRequirements: specialInstructions,
      );

      _lastResponse = response;
      _updateUsageStats();

      return response;
    } catch (e) {
      _error = 'Failed to generate notes: $e';
      return AIResponse(success: false, error: _error);
    } finally {
      _isGenerating = false;
      notifyListeners();
    }
  }

Future<AIResponse> generateItemSuggestions({
  required String businessType,
}) async {
  try {
    _isGenerating = true;
    _error = null;
    notifyListeners();

    final response = await AIService.generateItemDescriptions([
      'Service 1',
      'Service 2',
      'Product 1',
      'Product 2',
    ]);

    _lastResponse = response;
    _updateUsageStats();

    return response;
  } catch (e) {
    _error = 'Failed to generate item suggestions: $e';
    return AIResponse(success: false, error: _error);
  } finally {
    _isGenerating = false;
    notifyListeners();
  }
}


  Future<AIResponse> generatePaymentReminder({
    required String clientName,
    required String invoiceNumber,
    required double amountDue,
    required DateTime dueDate,
    String? previousReminders,
  }) async {
    try {
      _isGenerating = true;
      _error = null;
      notifyListeners();

      final response = await AIService.generatePaymentReminder(
        clientName: clientName,
        invoiceNumber: invoiceNumber,
        amountDue: amountDue,
        dueDate: dueDate,
        previousReminders: previousReminders,
      );

      _lastResponse = response;
      _updateUsageStats();

      return response;
    } catch (e) {
      _error = 'Failed to generate payment reminder: $e';
      return AIResponse(success: false, error: _error);
    } finally {
      _isGenerating = false;
      notifyListeners();
    }
  }

  Future<AIResponse> generateProfessionalEmail({
    required String purpose,
    required String clientName,
    required Map<String, dynamic> details,
    String? tone,
  }) async {
    try {
      _isGenerating = true;
      _error = null;
      notifyListeners();

      final response = await AIService.generateProfessionalEmail(
        purpose: purpose,
        clientName: clientName,
        details: details,
      );

      _lastResponse = response;
      _updateUsageStats();

      return response;
    } catch (e) {
      _error = 'Failed to generate email: $e';
      return AIResponse(success: false, error: _error);
    } finally {
      _isGenerating = false;
      notifyListeners();
    }
  }

Map<String, dynamic> getUsageRemaining() {
  final hourly = _usageStats['hourly'] ?? {'used': 0, 'remaining': 50};
  final daily = _usageStats['daily'] ?? {'used': 0, 'remaining': 200};

  return {
    'hourly': {
      'used': hourly['used'],
      'remaining': hourly['remaining'],
    },
    'daily': {
      'used': daily['used'],
      'remaining': daily['remaining'],
    },
  };
}

/// 🔹 Helper getters (THIS fixes your issue)
int getHourlyRemaining() {
  return (getUsageRemaining()['hourly']['remaining'] as num).toInt();
}

int getDailyRemaining() {
  return (getUsageRemaining()['daily']['remaining'] as num).toInt();
}


  void _updateUsageStats() {
    _usageStats = AIService.getUsageStats();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void clearLastResponse() {
    _lastResponse = null;
    notifyListeners();
  }
}