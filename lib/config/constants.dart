// lib/config/constants.dart
class AppConstants {
  // App Info
  static const String appName = 'Invoice Pro+';
  static const String appVersion = '1.0.0';
  
  // API Constants
  static const String deepSeekBaseUrl = 'https://api.deepseek.com';
  static const int deepSeekHourlyLimit = 50;
  static const int deepSeekDailyLimit = 200;
  
  // Database
  static const String invoiceBox = 'invoices';
  static const String clientBox = 'clients';
  static const String itemBox = 'items';
  static const String paymentBox = 'payments';
  
  // Theme
  static const double defaultPadding = 16.0;
  static const double cardRadius = 12.0;
  static const double buttonRadius = 10.0;
  
  // Date Formats
  static const String dateFormat = 'dd MMM yyyy';
  static const String dateTimeFormat = 'dd MMM yyyy HH:mm';
  static const String monthYearFormat = 'MMM yyyy';
  
  // Default Values
  static const double defaultTaxRate = 0.0;
  static const double defaultDiscount = 0.0;
  static const int defaultDueDays = 30;
  
  // Colors
  static const int primaryColor = 0xFF4361EE;
  static const int secondaryColor = 0xFF3A0CA3;
  static const int accentColor = 0xFF7209B7;
  static const int successColor = 0xFF4CC9F0;
  static const int warningColor = 0xFFF72585;
  static const int dangerColor = 0xFFEF476F;
  static const int infoColor = 0xFF4895EF;
}