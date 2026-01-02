// lib/config/env.dart
class Env {
  // DeepSeek API Configuration
  static const String deepSeekApiKey = String.fromEnvironment(
    'DEEPSEEK_API_KEY',
    defaultValue: 'sk-f04be4e48093441eb57bd8ccad66daa0',
  );
  
  // Stripe Configuration
  static const String stripePublishableKey = String.fromEnvironment(
    'STRIPE_PUBLISHABLE_KEY',
    defaultValue: '',
  );
  
  static const String stripeSecretKey = String.fromEnvironment(
    'STRIPE_SECRET_KEY',
    defaultValue: '',
  );
  
  // App Configuration
  static const String appName = 'Invoice Pro+';
  static const String companyName = 'Invoice Pro+ Inc.';
  static const String companyEmail = 'support@invoiceproplus.com';
  static const String companyPhone = '+1 (555) 123-4567';
  static const String companyAddress = '123 Business St, City, State 12345';
  
  // API Base URLs
  static const String deepSeekBaseUrl = 'https://api.deepseek.com';
  
  // Feature Flags
  static const bool enableAI = true;
  static const bool enableStripe = true;
  static const bool enableNotifications = true;
  static const bool enableBackup = true;
  
  // Limits
  static const int maxInvoicesFree = 100;
  static const int maxClientsFree = 50;
  static const int maxItemsFree = 200;
  
  // Default Settings
  static const double defaultTaxRate = 0.0;
  static const double defaultDiscount = 0.0;
  static const int defaultDueDays = 30;
  static const String currencySymbol = '\$';
  static const String currencyCode = 'USD';
}