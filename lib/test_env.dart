// lib/test_env.dart
import 'package:flutter_dotenv/flutter_dotenv.dart';

void main() async {
  print('Testing .env file loading...');
  
  try {
    // Method 1: Direct load
    await dotenv.load(fileName: '.env');
    print('✅ Success! Loaded .env file');
    print('DEEPSEEK_API_KEY: ${dotenv.get('DEEPSEEK_API_KEY')}');
  } catch (e) {
    print('❌ Method 1 failed: $e');
  }
  
  try {
    // Method 2: Load from assets
    await dotenv.load(fileName: 'assets/.env');
    print('✅ Success! Loaded from assets/.env');
  } catch (e) {
    print('❌ Method 2 failed: $e');
  }
}