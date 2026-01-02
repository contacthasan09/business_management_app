// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:invoice_pro_plus/firebase_options.dart';
import 'package:invoice_pro_plus/providers/subscription_provider.dart';
import 'package:provider/provider.dart';

// Models
import 'package:invoice_pro_plus/core/models/invoice.dart';

// Screens
import 'package:invoice_pro_plus/modules/auth/login_screen.dart';
import 'package:invoice_pro_plus/modules/auth/signup_screen.dart';
import 'package:invoice_pro_plus/modules/invoices/create_invoice_screen.dart';
import 'package:invoice_pro_plus/modules/invoices/invoice_detail_screen.dart';
import 'package:invoice_pro_plus/modules/dashboard/dashboard_screen.dart';
import 'package:invoice_pro_plus/modules/settings/settings_screen.dart';

// Providers
import 'package:invoice_pro_plus/providers/user_provider.dart';
import 'package:invoice_pro_plus/providers/invoice_provider.dart';
import 'package:invoice_pro_plus/providers/client_provider.dart';
import 'package:invoice_pro_plus/providers/ai_provider.dart';
import 'package:invoice_pro_plus/providers/theme_provider.dart';

// Services & Config
import 'package:invoice_pro_plus/core/services/database_service.dart';
import 'package:invoice_pro_plus/config/theme.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
   print('🚀 Starting app...');
  
  // Initialize Firebase
  print('🔥 Initializing Firebase...');
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  // Handle hot restart issues
  await _handleHotRestart();
  
  // Initialize environment
  await _initializeEnvironment();
  
  try {
    print('🔄 Starting app initialization...');
    
    print('🗄️ Initializing database...');
    await DatabaseService.init();
    print('✅ Database initialized successfully!');
    
    // Set preferred orientations
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    
    print('🚀 Launching app...');
    runApp(MyApp());
  } catch (e, stackTrace) {
    print('❌ Error during initialization: $e');
    print('Stack trace: $stackTrace');
    
    // Show simplified error screen
    runApp(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, color: Colors.red, size: 80),
                  SizedBox(height: 24),
                  Text(
                    'Initialization Error',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                    ),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'There was an error initializing the app.',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                  SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      // Try to restart the app
                      main();
                    },
                    child: Text('Retry'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> _handleHotRestart() async {
  print('🔥 Handling hot restart cleanup...');
  try {
    // Close any open Hive boxes from previous runs
    await DatabaseService.closeIfOpen();
  } catch (e) {
    print('⚠️ Could not close database: $e');
  }
}

Future<void> _initializeEnvironment() async {
  print('📁 Initializing environment...');
  
  try {
    // Load .env file
    await dotenv.load(fileName: '.env');
    print('✅ Environment loaded');
  } catch (e) {
    print('⚠️ Using default environment configuration');
  }
  
  // Ensure we have default values
  _ensureDefaultValues();
}

void _ensureDefaultValues() {
  // Set default values if not present
  final defaults = {
    'APP_NAME': 'Invoice Pro+',
    'APP_VERSION': '1.0.0',
    'ENVIRONMENT': 'development',
  };
  
  for (final entry in defaults.entries) {
    if (dotenv.get(entry.key, fallback: '').isEmpty) {
      dotenv.env[entry.key] = entry.value;
    }
  }
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => InvoiceProvider()),
        ChangeNotifierProvider(create: (_) => ClientProvider()),
        ChangeNotifierProvider(create: (_) => AIProvider()),
        ChangeNotifierProvider(create: (_) => SubscriptionProvider()), // Add this
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: dotenv.get('APP_NAME', fallback: 'Invoice Pro+'),
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.themeMode,
            home: AuthWrapper(),
            routes: {
              '/login': (context) => LoginScreen(),
              '/signup': (context) => SignUpScreen(),
        //      '/forgot-password': (context) => ForgotPasswordScreen(),
              '/dashboard': (context) => DashboardScreen(),
              '/create-invoice': (context) => CreateInvoiceScreen(),
              '/settings': (context) => SettingsScreen(),
            },
            onGenerateRoute: (settings) {
              if (settings.name == '/invoice-detail') {
                final invoice = settings.arguments as Invoice;
                return MaterialPageRoute(
                  builder: (context) => InvoiceDetailScreen(invoice: invoice),
                );
              }
              return null;
            },
          );
        },
      ),
    );
  }
}

// Auth wrapper to check login state
// Update the AuthWrapper in main.dart
class AuthWrapper extends StatefulWidget {
  @override
  _AuthWrapperState createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _timeoutReached = false;

  @override
  void initState() {
    super.initState();
    // Set a timeout to prevent infinite loading
    Future.delayed(Duration(seconds: 10), () {
      if (mounted && !_timeoutReached) {
        setState(() {
          _timeoutReached = true;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    
    // Show splash screen while checking auth state
    if (userProvider.isLoading && !_timeoutReached) {
      return _buildSplashScreen();
    }
    
    // If timeout reached, force show login screen
    if (_timeoutReached) {
      return LoginScreen();
    }
    
    // Check if user is logged in
    if (userProvider.isLoggedIn) {
      return DashboardScreen();
    }
    
    // User is not logged in, show login screen
    return LoginScreen();
  }
  
  Widget _buildSplashScreen() {
    return Scaffold(
      backgroundColor: Colors.blue,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Icon(
                Icons.receipt_long,
                size: 60,
                color: Colors.blue,
              ),
            ),
            SizedBox(height: 30),
            Text(
              'Invoice Pro+',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 10),
            Text(
              'Professional Invoice Management',
              style: TextStyle(
                color: Colors.white.withOpacity(0.8),
                fontSize: 14,
              ),
            ),
            SizedBox(height: 40),
            CircularProgressIndicator(
              color: Colors.white,
              strokeWidth: 2,
            ),
            SizedBox(height: 20),
            Text(
              'Loading...',
              style: TextStyle(
                color: Colors.white.withOpacity(0.8),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}