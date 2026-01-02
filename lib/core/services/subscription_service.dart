// lib/core/services/subscription_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:invoice_pro_plus/core/models/subscription.dart';

class SubscriptionService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get current user subscription
  Future<Subscription?> getCurrentUserSubscription() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return null;

      final subscriptionDoc = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('subscriptions')
          .doc('current')
          .get();

      if (!subscriptionDoc.exists) {
        // Create free trial subscription for new user
        return await _createFreeTrialSubscription(user.uid);
      }

      return Subscription.fromMap(
        subscriptionDoc.data() as Map<String, dynamic>,
      );
    } catch (e) {
      print('❌ Error getting subscription: $e');
      return null;
    }
  }

  // Create free trial subscription
  Future<Subscription> _createFreeTrialSubscription(String userId) async {
    final subscription = Subscription.freeTrial(userId);
    
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('subscriptions')
        .doc('current')
        .set(subscription.toMap());

    return subscription;
  }

  // Subscribe to a plan
  Future<Subscription> subscribeToPlan({
    required SubscriptionPlan plan,
    required BillingCycle billingCycle,
    required String currency,
    required String paymentMethodId,
    required String paymentProvider, // 'stripe' or 'paypal'
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      // Get package price
      final package = SubscriptionPackage.packages
          .firstWhere((pkg) => pkg.plan == plan);
      final price = package.getPrice(currency, billingCycle);

      // Create subscription
      final subscription = Subscription.create(
        userId: user.uid,
        plan: plan,
        billingCycle: billingCycle,
        currency: currency,
        price: price,
      );

      // Process payment (you'll need to integrate with Stripe/PayPal)
      await _processPayment(
        paymentMethodId: paymentMethodId,
        paymentProvider: paymentProvider,
        amount: price,
        currency: currency,
        subscriptionId: subscription.id,
      );

      // Save subscription to Firestore
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('subscriptions')
          .doc('current')
          .set(subscription.toMap());

      // Update user plan in users collection
      await _firestore.collection('users').doc(user.uid).update({
        'subscriptionPlan': plan.index,
        'subscriptionStatus': SubscriptionStatus.active.index,
        'subscriptionEndDate': subscription.currentPeriodEnd?.toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
      });

      return subscription;
    } catch (e) {
      print('❌ Error subscribing to plan: $e');
      rethrow;
    }
  }

  // Process payment (placeholder - implement with Stripe/PayPal)
  Future<void> _processPayment({
    required String paymentMethodId,
    required String paymentProvider,
    required double amount,
    required String currency,
    required String subscriptionId,
  }) async {
    // TODO: Implement Stripe/PayPal payment processing
    print('💳 Processing payment: $amount $currency via $paymentProvider');
    await Future.delayed(Duration(seconds: 1)); // Simulate payment
  }

  // Cancel subscription
  Future<void> cancelSubscription() async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      final subscription = await getCurrentUserSubscription();
      if (subscription == null) throw Exception('No subscription found');

      // Update subscription status
      final updatedSubscription = subscription.copyWith(
        status: SubscriptionStatus.cancelled,
        cancelledAt: DateTime.now(),
        autoRenew: false,
      );

      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('subscriptions')
          .doc('current')
          .update(updatedSubscription.toMap());

      // Update user document
      await _firestore.collection('users').doc(user.uid).update({
        'subscriptionStatus': SubscriptionStatus.cancelled.index,
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      print('❌ Error cancelling subscription: $e');
      rethrow;
    }
  }

  // Upgrade subscription
  Future<Subscription> upgradeSubscription({
    required SubscriptionPlan newPlan,
    required BillingCycle newBillingCycle,
    required String currency,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      final currentSubscription = await getCurrentUserSubscription();
      if (currentSubscription == null) throw Exception('No subscription found');

      // Calculate prorated amount
      final proratedAmount = _calculateProratedAmount(
        currentSubscription,
        newPlan,
        newBillingCycle,
        currency,
      );

      // Get new package price
      final newPackage = SubscriptionPackage.packages
          .firstWhere((pkg) => pkg.plan == newPlan);
      final newPrice = newPackage.getPrice(currency, newBillingCycle);

      // Create new subscription
      final newSubscription = Subscription.create(
        userId: user.uid,
        plan: newPlan,
        billingCycle: newBillingCycle,
        currency: currency,
        price: newPrice,
      );

      // Save to Firestore
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('subscriptions')
          .doc('current')
          .set(newSubscription.toMap());

      return newSubscription;
    } catch (e) {
      print('❌ Error upgrading subscription: $e');
      rethrow;
    }
  }

  // Calculate prorated amount for upgrade/downgrade
  double _calculateProratedAmount(
    Subscription currentSubscription,
    SubscriptionPlan newPlan,
    BillingCycle newBillingCycle,
    String currency,
  ) {
    // TODO: Implement prorated calculation
    // This should calculate how much of the current subscription is unused
    // and apply that as credit to the new subscription
    return 0.0;
  }

  // Check subscription validity
  Future<bool> isSubscriptionValid() async {
    final subscription = await getCurrentUserSubscription();
    if (subscription == null) return false;

    // Check if subscription is active
    if (!subscription.isActive) return false;

    // Check if trial is still valid
    if (subscription.isTrial && !subscription.isInTrialPeriod) {
      // Mark trial as expired
      await _markTrialExpired(subscription);
      return false;
    }

    // Check if subscription period has ended
    if (subscription.currentPeriodEnd != null &&
        DateTime.now().isAfter(subscription.currentPeriodEnd!)) {
      await _markSubscriptionExpired(subscription);
      return false;
    }

    return true;
  }

  // Mark trial as expired
  Future<void> _markTrialExpired(Subscription subscription) async {
    final updated = subscription.copyWith(
      status: SubscriptionStatus.expired,
    );
    
    await _firestore
        .collection('users')
        .doc(subscription.userId)
        .collection('subscriptions')
        .doc('current')
        .update(updated.toMap());
  }

  // Mark subscription as expired
  Future<void> _markSubscriptionExpired(Subscription subscription) async {
    final updated = subscription.copyWith(
      status: SubscriptionStatus.expired,
    );
    
    await _firestore
        .collection('users')
        .doc(subscription.userId)
        .collection('subscriptions')
        .doc('current')
        .update(updated.toMap());
  }

  // Get subscription limits
  Future<SubscriptionLimits> getCurrentUserLimits() async {
    final subscription = await getCurrentUserSubscription();
    final plan = subscription?.plan ?? SubscriptionPlan.free;
    return SubscriptionLimits.fromPlan(plan);
  }

  // Check if feature is available
  Future<bool> canUseFeature(String feature) async {
    final limits = await getCurrentUserLimits();
    
    switch (feature) {
      case 'recurring_invoices':
        return limits.recurringInvoices;
      case 'ai_features':
        return limits.aiFeatures;
      case 'team_collaboration':
        return limits.teamCollaboration;
      case 'white_labeling':
        return limits.whiteLabeling;
      case 'api_access':
        return limits.apiAccess;
      case 'custom_templates':
        return limits.customTemplates;
      case 'payment_reminders':
        return limits.paymentReminders;
      case 'multi_currency':
        return limits.multiCurrency;
      case 'priority_support':
        return limits.prioritySupport;
      default:
        return true;
    }
  }

  // Check invoice limit
  Future<bool> canCreateInvoice(int currentMonthCount) async {
    final limits = await getCurrentUserLimits();
    if (limits.maxInvoicesPerMonth == -1) return true; // Unlimited
    return currentMonthCount < limits.maxInvoicesPerMonth;
  }

  // Get subscription statistics
  Future<Map<String, dynamic>> getSubscriptionStats() async {
    final subscription = await getCurrentUserSubscription();
    
    if (subscription == null) {
      return {
        'hasSubscription': false,
        'isTrial': false,
        'daysLeft': 0,
        'planName': 'Free',
        'status': 'Inactive',
      };
    }
    
    return {
      'hasSubscription': true,
      'isTrial': subscription.isTrial,
      'daysLeft': subscription.isTrial 
          ? subscription.daysLeftInTrial 
          : subscription.daysLeftInSubscription,
      'planName': subscription.formattedPlanName,
      'status': subscription.formattedStatus,
      'billingCycle': subscription.formattedBillingCycle,
      'price': subscription.formattedPrice,
      'currency': subscription.currency,
      'autoRenew': subscription.autoRenew,
      'nextBillingDate': subscription.currentPeriodEnd,
    };
  }
}