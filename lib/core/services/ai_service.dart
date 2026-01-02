// lib/core/services/ai_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../../config/env.dart';
import '../models/ai_prompt.dart';

class AIService {
  static final String _apiKey = Env.deepSeekApiKey;
  static const String _baseUrl = 'https://api.deepseek.com';
  
  static final Map<String, String> _headers = {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $_apiKey',
  };
  
  // Request tracking
  static int _hourlyCount = 0;
  static int _dailyCount = 0;
  static DateTime _lastHourlyReset = DateTime.now();
  static DateTime _lastDailyReset = DateTime.now();
  
  static Future<AIResponse> generateInvoiceContent(AIPrompt prompt) async {
    try {
      // Check rate limits
      _checkRateLimits();
      
      final response = await http.post(
        Uri.parse('$_baseUrl/chat/completions'),
        headers: _headers,
        body: jsonEncode({
          'model': 'deepseek-chat',
          'messages': [
            {
              'role': 'system',
              'content': 'You are a professional invoice assistant. Generate professional, concise invoice content.'
            },
            {
              'role': 'user',
              'content': prompt.toString()
            }
          ],
          'max_tokens': 500,
          'temperature': 0.7,
        }),
      );
      
      // Update counters
      _hourlyCount++;
      _dailyCount++;
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final content = data['choices'][0]['message']['content'];
        
        return AIResponse(
          success: true,
          content: content,
          promptTokens: data['usage']['prompt_tokens'],
          completionTokens: data['usage']['completion_tokens'],
        );
      } else {
        return AIResponse(
          success: false,
          error: 'API Error: ${response.statusCode}',
        );
      }
    } catch (e) {
      return AIResponse(
        success: false,
        error: 'Exception: $e',
      );
    }
  }
  
  // Specific invoice generation methods
  static Future<AIResponse> generateInvoiceDescription({
    required String clientName,
    required List<String> services,
    required double totalAmount,
    String? specialRequirements,
  }) async {
    final prompt = AIPrompt.invoiceDescription(
      clientName: clientName,
      services: services,
      totalAmount: totalAmount,
      specialRequirements: specialRequirements,
    );
    
    return await generateInvoiceContent(prompt);
  }
  
  static Future<AIResponse> generatePaymentReminder({
    required String clientName,
    required String invoiceNumber,
    required double amountDue,
    required DateTime dueDate,
    String? previousReminders,
  }) async {
    final prompt = AIPrompt.paymentReminder(
      clientName: clientName,
      invoiceNumber: invoiceNumber,
      amountDue: amountDue,
      dueDate: dueDate,
      previousReminders: previousReminders,
    );
    
    return await generateInvoiceContent(prompt);
  }
  
  static Future<AIResponse> generateProfessionalEmail({
    required String purpose,
    required String clientName,
    required Map<String, dynamic> details,
  }) async {
    final prompt = AIPrompt.professionalEmail(
      purpose: purpose,
      clientName: clientName,
      details: details,
    );
    
    return await generateInvoiceContent(prompt);
  }
  
  // Batch processing for multiple items
  static Future<AIResponse> generateItemDescriptions(List<String> itemNames) async {
    final prompt = AIPrompt.batchItemDescriptions(itemNames);
    return await generateInvoiceContent(prompt);
  }
  
  // Rate limit management
  static void _checkRateLimits() {
    final now = DateTime.now();
    
    // Reset hourly counter if needed
    if (now.difference(_lastHourlyReset).inHours >= 1) {
      _hourlyCount = 0;
      _lastHourlyReset = now;
    }
    
    // Reset daily counter if needed
    if (now.difference(_lastDailyReset).inDays >= 1) {
      _dailyCount = 0;
      _lastDailyReset = now;
    }
    
    // Check limits
    if (_hourlyCount >= 50) {
      throw Exception('Hourly limit reached (50 requests/hour). Please try again later.');
    }
    
    if (_dailyCount >= 200) {
      throw Exception('Daily limit reached (200 requests/day). Please try again tomorrow.');
    }
  }
  
  // Get current usage
  static Map<String, dynamic> getUsageStats() {
    final now = DateTime.now();
    final hoursRemaining = 1 - now.difference(_lastHourlyReset).inMinutes / 60;
    final hourlyRemaining = 50 - _hourlyCount;
    
    return {
      'hourly': {
        'used': _hourlyCount,
        'remaining': hourlyRemaining,
        'resetIn': hoursRemaining,
      },
      'daily': {
        'used': _dailyCount,
        'remaining': 200 - _dailyCount,
      },
    };
  }
}

class AIResponse {
  final bool success;
  final String? content;
  final String? error;
  final int? promptTokens;
  final int? completionTokens;
  
  AIResponse({
    required this.success,
    this.content,
    this.error,
    this.promptTokens,
    this.completionTokens,
  });
}