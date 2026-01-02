// lib/providers/user_provider.dart
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../core/models/user_model.dart' hide User;
import '../core/services/auth_service.dart';

class UserProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  
  User? _user;
  Map<String, dynamic> _userData = {};
  bool _isLoading = true;
  String? _error;
  bool _initialized = false;
    StreamSubscription? _authSubscription;


  // Getters
  User? get user => _user;
  Map<String, dynamic> get userData => _userData;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _user != null;
  
  // User details for PDF generation
  String get userName => _userData['name'] ?? 'Your Company Name';
  String get userEmail => _userData['email'] ?? 'your.email@company.com';
  String? get userPhone => _userData['phone'];
  String? get userPhoto => _userData['photoURL'];
  String? get userCompany => _userData['companyName'];
  String? get userAddress => _userData['address'];

  UserProvider() {
    _initialize();
  }

    @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  // Initialize the provider
  void _initialize() {
    if (_initialized) return;

      print('🔐 Initializing UserProvider...');

        // First, check current auth state immediately
  _checkInitialAuthState();

    
    // Listen to auth state changes
    _authSubscription = _authService.userStream.listen((User? firebaseUser) {
      _handleAuthChange(firebaseUser);
    }, onError: (error) {
          print('❌ Auth stream error: $error');

      _error = 'Auth stream error: $error';
      _isLoading = false;
      notifyListeners();
    });
    
    _initialized = true;
  }

  Future<void> _checkInitialAuthState() async {
  try {
    print('🔄 Checking initial auth state...');
    final firebaseUser = FirebaseAuth.instance.currentUser;
    print('👤 Initial auth state: ${firebaseUser?.uid ?? "No user"}');
    
    if (firebaseUser != null) {
      _user = firebaseUser;
      await _loadUserData(firebaseUser.uid);
    } else {
      _user = null;
      _userData = {};
    }
    
    _isLoading = false;
    notifyListeners();
  } catch (e) {
    print('❌ Initial auth check error: $e');
    _error = 'Initial auth check failed: $e';
    _isLoading = false;
    notifyListeners();
  }
}

  // Handle auth state changes
  Future<void> _handleAuthChange(User? firebaseUser) async {
      print('🔄 Auth change detected. Firebase user: ${firebaseUser?.uid}');

    try {
      if (firebaseUser == null) {
              print('👤 No user logged in');

        _user = null;
        _userData = {};
      } else {
              print('👤 User logged in: ${firebaseUser.uid}');

        _user = firebaseUser;
        await _loadUserData(firebaseUser.uid);
      }
      _isLoading = false;
          print('✅ Auth check completed. isLoading: $_isLoading, isLoggedIn: ${_user != null}');

      notifyListeners();
    } catch (e) {
          print('❌ Auth change error: $e');

      _error = 'Auth change error: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load user data from Firestore
  // Load user data from Firestore
  Future<void> _loadUserData(String uid) async {
    try {
      final data = await _authService.getUserData(uid);
      _userData = data;
    } catch (e) {
      _error = 'Failed to load user data: $e';
      // Even if loading fails, we should continue
    }
  }

  // ========== AUTH METHODS ==========

  // Sign up with email
  Future<void> signUpWithEmail({
    required String email,
    required String password,
    required String name,
    required String phone,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _authService.signUpWithEmail(
        email: email,
        password: password,
        name: name,
        phone: phone,
      );

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Sign up failed: $e';
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // Sign in with email
  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _authService.signInWithEmail(
        email: email,
        password: password,
      );

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Sign in failed: $e';
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // Sign in with Google
/*  Future<void> signInWithGoogle() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _authService.signInWithGoogle();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Google sign in failed: $e';
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  } */

  // Sign out
  Future<void> signOut() async {
    try {
      _isLoading = true;
      notifyListeners();

      await _authService.signOut();

      _user = null;
      _userData = {};
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Sign out failed: $e';
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // Reset password
  Future<void> resetPassword(String email) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _authService.resetPassword(email);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Password reset failed: $e';
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // ========== PROFILE METHODS ==========

  // Update profile
  Future<void> updateProfile({
    String? name,
    String? phone,
    String? photoURL,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _authService.updateProfile(
        name: name,
        phone: phone,
        photoURL: photoURL,
      );

      // Update local data
      if (name != null) _userData['name'] = name;
      if (phone != null) _userData['phone'] = phone;
      if (photoURL != null) _userData['photoURL'] = photoURL;
      _userData['updatedAt'] = DateTime.now();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Profile update failed: $e';
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // Refresh user data
  Future<void> refreshUserData() async {
    if (_user != null) {
      await _loadUserData(_user!.uid);
    }
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Get user details for PDF
  Map<String, String?> getPdfUserDetails() {
    return {
      'name': userName,
      'email': userEmail,
      'phone': userPhone,
      'company': userCompany,
      'address': userAddress,
    };
  }

  // Get user initials for avatar
  String get userInitials {
    final name = userName;
    if (name.isEmpty) return '?';
    
    final parts = name.split(' ');
    if (parts.length == 1) return parts[0][0].toUpperCase();
    
    final first = parts[0][0];
    final last = parts.last[0];
    return '${first.toUpperCase()}${last.toUpperCase()}';
  }

  // Check if user has company info
  bool get hasCompanyInfo {
    return userCompany != null && userCompany!.isNotEmpty;
  }

  // Check if user has address info
  bool get hasAddressInfo {
    return userAddress != null && userAddress!.isNotEmpty;
  }

  // Get complete address
  String? get completeAddress {
    if (userAddress == null) return null;
    return userAddress;
  }
}