// lib/providers/subscription_provider.dart
import 'package:flutter/material.dart';
import '../core/services/subscription_service.dart';
import '../core/models/subscription.dart';

class SubscriptionProvider extends ChangeNotifier {
  final SubscriptionService _subscriptionService = SubscriptionService();
  
  Subscription? _currentSubscription;
  SubscriptionLimits? _limits;
  bool _isLoading = false;
  String? _error;
  Map<String, dynamic> _stats = {};

  // Getters
  Subscription? get currentSubscription => _currentSubscription;
  SubscriptionLimits? get limits => _limits;
  bool get isLoading => _isLoading;
  String? get error => _error;
  Map<String, dynamic> get stats => _stats;

  // Check subscription validity
  bool get isSubscriptionValid {
    return _currentSubscription?.isActive ?? false;
  }

  bool get isTrial {
    return _currentSubscription?.isTrial ?? false;
  }

  bool get isTrialActive {
    return _currentSubscription?.isInTrialPeriod ?? false;
  }

  int get daysLeftInTrial {
    return _currentSubscription?.daysLeftInTrial ?? 0;
  }

  // Initialize
  Future<void> initialize() async {
    try {
      _isLoading = true;
      notifyListeners();

      await _loadSubscription();
      await _loadLimits();
      await _loadStats();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to initialize subscription: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load subscription
  Future<void> _loadSubscription() async {
    try {
      _currentSubscription = await _subscriptionService.getCurrentUserSubscription();
    } catch (e) {
      _error = 'Failed to load subscription: $e';
    }
  }

  // Load limits
  Future<void> _loadLimits() async {
    try {
      _limits = await _subscriptionService.getCurrentUserLimits();
    } catch (e) {
      _error = 'Failed to load limits: $e';
    }
  }

  // Load stats
  Future<void> _loadStats() async {
    try {
      _stats = await _subscriptionService.getSubscriptionStats();
    } catch (e) {
      _error = 'Failed to load stats: $e';
    }
  }

  // Subscribe to plan
  Future<void> subscribe({
    required SubscriptionPlan plan,
    required BillingCycle billingCycle,
    required String currency,
    required String paymentMethodId,
    required String paymentProvider,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _currentSubscription = await _subscriptionService.subscribeToPlan(
        plan: plan,
        billingCycle: billingCycle,
        currency: currency,
        paymentMethodId: paymentMethodId,
        paymentProvider: paymentProvider,
      );

      await _loadLimits();
      await _loadStats();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to subscribe: $e';
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // Cancel subscription
  Future<void> cancelSubscription() async {
    try {
      _isLoading = true;
      notifyListeners();

      await _subscriptionService.cancelSubscription();
      await _loadSubscription();
      await _loadLimits();
      await _loadStats();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to cancel subscription: $e';
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // Upgrade subscription
  Future<void> upgradeSubscription({
    required SubscriptionPlan newPlan,
    required BillingCycle newBillingCycle,
    required String currency,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      _currentSubscription = await _subscriptionService.upgradeSubscription(
        newPlan: newPlan,
        newBillingCycle: newBillingCycle,
        currency: currency,
      );

      await _loadLimits();
      await _loadStats();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to upgrade subscription: $e';
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // Check if feature is available
  Future<bool> canUseFeature(String feature) async {
    return await _subscriptionService.canUseFeature(feature);
  }

  // Check if can create invoice
  Future<bool> canCreateInvoice(int currentMonthCount) async {
    return await _subscriptionService.canCreateInvoice(currentMonthCount);
  }

  // Refresh subscription data
  Future<void> refresh() async {
    await _loadSubscription();
    await _loadLimits();
    await _loadStats();
    notifyListeners();
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Get available packages
  List<SubscriptionPackage> getAvailablePackages() {
    return SubscriptionPackage.packages;
  }

  // Get free trial package
  SubscriptionPackage get freeTrialPackage {
    return SubscriptionPackage.freeTrialPackage;
  }

  // Format currency
  String formatCurrency(double amount, String currency) {
    final symbol = currency == 'BDT' ? '৳' : '\$';
    return '$symbol${amount.toStringAsFixed(2)}';
  }
}