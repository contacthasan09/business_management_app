// lib/core/models/subscription.dart
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';



@HiveType(typeId: 10)
enum SubscriptionPlan {
  @HiveField(0)
  free,
  
  @HiveField(1)
  basic,
  
  @HiveField(2)
  standard,
  
  @HiveField(3)
  advanced,
}

@HiveType(typeId: 11)
enum SubscriptionStatus {
  @HiveField(0)
  trial,
  
  @HiveField(1)
  active,
  
  @HiveField(2)
  expired,
  
  @HiveField(3)
  cancelled,
}

@HiveType(typeId: 12)
enum BillingCycle {
  @HiveField(0)
  monthly,
  
  @HiveField(1)
  every_6_months,
  
  @HiveField(2)
  yearly,
}

@HiveType(typeId: 13)
class Subscription {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String userId;
  
  @HiveField(2)
  final SubscriptionPlan plan;
  
  @HiveField(3)
  final BillingCycle billingCycle;
  
  @HiveField(4)
  final SubscriptionStatus status;
  
  @HiveField(5)
  final DateTime startDate;
  
  @HiveField(6)
  final DateTime? trialEndDate;
  
  @HiveField(7)
  final DateTime? currentPeriodEnd;
  
  @HiveField(8)
  final DateTime? cancelledAt;
  
  @HiveField(9)
  final DateTime createdAt;
  
  @HiveField(10)
  final DateTime updatedAt;
  
  @HiveField(11)
  final String? stripeSubscriptionId;
  
  @HiveField(12)
  final String? paypalSubscriptionId;
  
  @HiveField(13)
  final bool autoRenew;
  
  @HiveField(14)
  final String currency; // 'BDT' or 'USD'
  
  @HiveField(15)
  final double price; // Price in selected currency

  Subscription({
    required this.id,
    required this.userId,
    required this.plan,
    required this.billingCycle,
    required this.status,
    required this.startDate,
    this.trialEndDate,
    this.currentPeriodEnd,
    this.cancelledAt,
    required this.createdAt,
    required this.updatedAt,
    this.stripeSubscriptionId,
    this.paypalSubscriptionId,
    this.autoRenew = true,
    required this.currency,
    required this.price,
  });

  factory Subscription.freeTrial(String userId) {
    final now = DateTime.now();
    final trialEndDate = now.add(Duration(days: 30)); // 1 month free trial
    
    return Subscription(
      id: 'sub_${now.millisecondsSinceEpoch}',
      userId: userId,
      plan: SubscriptionPlan.free,
      billingCycle: BillingCycle.monthly,
      status: SubscriptionStatus.trial,
      startDate: now,
      trialEndDate: trialEndDate,
      currentPeriodEnd: trialEndDate,
      createdAt: now,
      updatedAt: now,
      currency: 'USD', // Default currency
      price: 0.0,
    );
  }

  factory Subscription.create({
    required String userId,
    required SubscriptionPlan plan,
    required BillingCycle billingCycle,
    required String currency,
    required double price,
  }) {
    final now = DateTime.now();
    DateTime periodEnd;
    
    switch (billingCycle) {
      case BillingCycle.monthly:
        periodEnd = now.add(Duration(days: 30));
        break;
      case BillingCycle.every_6_months:
        periodEnd = now.add(Duration(days: 180));
        break;
      case BillingCycle.yearly:
        periodEnd = now.add(Duration(days: 365));
        break;
    }
    
    return Subscription(
      id: 'sub_${now.millisecondsSinceEpoch}',
      userId: userId,
      plan: plan,
      billingCycle: billingCycle,
      status: SubscriptionStatus.active,
      startDate: now,
      currentPeriodEnd: periodEnd,
      createdAt: now,
      updatedAt: now,
      currency: currency,
      price: price,
    );
  }

  // Getters
  bool get isActive => 
      status == SubscriptionStatus.active || status == SubscriptionStatus.trial;
  
  bool get isTrial => status == SubscriptionStatus.trial;
  
  bool get isExpired => status == SubscriptionStatus.expired;
  
  bool get isCancelled => status == SubscriptionStatus.cancelled;
  
  bool get hasTrial => trialEndDate != null;
  
  bool get isInTrialPeriod {
    if (trialEndDate == null) return false;
    return DateTime.now().isBefore(trialEndDate!);
  }
  
  int get daysLeftInTrial {
    if (trialEndDate == null) return 0;
    final now = DateTime.now();
    if (now.isAfter(trialEndDate!)) return 0;
    return trialEndDate!.difference(now).inDays;
  }
  
  int get daysLeftInSubscription {
    if (currentPeriodEnd == null) return 0;
    final now = DateTime.now();
    if (now.isAfter(currentPeriodEnd!)) return 0;
    return currentPeriodEnd!.difference(now).inDays;
  }
  
  String get formattedPlanName {
    switch (plan) {
      case SubscriptionPlan.free:
        return 'Free';
      case SubscriptionPlan.basic:
        return 'Basic';
      case SubscriptionPlan.standard:
        return 'Standard';
      case SubscriptionPlan.advanced:
        return 'Advanced';
    }
  }
  
  String get formattedBillingCycle {
    switch (billingCycle) {
      case BillingCycle.monthly:
        return 'Monthly';
      case BillingCycle.every_6_months:
        return 'Every 6 Months';
      case BillingCycle.yearly:
        return 'Yearly';
    }
  }
  
  String get formattedStatus {
    switch (status) {
      case SubscriptionStatus.trial:
        return 'Trial';
      case SubscriptionStatus.active:
        return 'Active';
      case SubscriptionStatus.expired:
        return 'Expired';
      case SubscriptionStatus.cancelled:
        return 'Cancelled';
    }
  }
  
  String get formattedPrice {
    final symbol = currency == 'BDT' ? '৳' : '\$';
    return '$symbol${price.toStringAsFixed(2)}';
  }

  String get formattedTotalPrice {
    final symbol = currency == 'BDT' ? '৳' : '\$';
    double total = price;
    
    if (billingCycle == BillingCycle.every_6_months) {
      total = price * 6;
    } else if (billingCycle == BillingCycle.yearly) {
      total = price * 12;
    }
    
    return '$symbol${total.toStringAsFixed(2)}';
  }

  // Copy with
  Subscription copyWith({
    String? id,
    String? userId,
    SubscriptionPlan? plan,
    BillingCycle? billingCycle,
    SubscriptionStatus? status,
    DateTime? startDate,
    DateTime? trialEndDate,
    DateTime? currentPeriodEnd,
    DateTime? cancelledAt,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? stripeSubscriptionId,
    String? paypalSubscriptionId,
    bool? autoRenew,
    String? currency,
    double? price,
  }) {
    return Subscription(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      plan: plan ?? this.plan,
      billingCycle: billingCycle ?? this.billingCycle,
      status: status ?? this.status,
      startDate: startDate ?? this.startDate,
      trialEndDate: trialEndDate ?? this.trialEndDate,
      currentPeriodEnd: currentPeriodEnd ?? this.currentPeriodEnd,
      cancelledAt: cancelledAt ?? this.cancelledAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      stripeSubscriptionId: stripeSubscriptionId ?? this.stripeSubscriptionId,
      paypalSubscriptionId: paypalSubscriptionId ?? this.paypalSubscriptionId,
      autoRenew: autoRenew ?? this.autoRenew,
      currency: currency ?? this.currency,
      price: price ?? this.price,
    );
  }

  // JSON serialization
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'plan': plan.index,
      'billingCycle': billingCycle.index,
      'status': status.index,
      'startDate': startDate.toIso8601String(),
      'trialEndDate': trialEndDate?.toIso8601String(),
      'currentPeriodEnd': currentPeriodEnd?.toIso8601String(),
      'cancelledAt': cancelledAt?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'stripeSubscriptionId': stripeSubscriptionId,
      'paypalSubscriptionId': paypalSubscriptionId,
      'autoRenew': autoRenew,
      'currency': currency,
      'price': price,
    };
  }

  factory Subscription.fromMap(Map<String, dynamic> map) {
    return Subscription(
      id: map['id'],
      userId: map['userId'],
      plan: SubscriptionPlan.values[map['plan']],
      billingCycle: BillingCycle.values[map['billingCycle']],
      status: SubscriptionStatus.values[map['status']],
      startDate: DateTime.parse(map['startDate']),
      trialEndDate: map['trialEndDate'] != null 
          ? DateTime.parse(map['trialEndDate']) 
          : null,
      currentPeriodEnd: map['currentPeriodEnd'] != null 
          ? DateTime.parse(map['currentPeriodEnd']) 
          : null,
      cancelledAt: map['cancelledAt'] != null 
          ? DateTime.parse(map['cancelledAt']) 
          : null,
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: DateTime.parse(map['updatedAt']),
      stripeSubscriptionId: map['stripeSubscriptionId'],
      paypalSubscriptionId: map['paypalSubscriptionId'],
      autoRenew: map['autoRenew'] ?? true,
      currency: map['currency'] ?? 'USD',
      price: map['price'] ?? 0.0,
    );
  }
}

// Subscription Package Model
class SubscriptionPackage {
  final SubscriptionPlan plan;
  final String name;
  final String description;
  final List<String> features;
  final Map<String, Map<BillingCycle, double>> prices; // {'BDT': {monthly: 100}, 'USD': {monthly: 1}}
  final bool isPopular;
  final Color color;

  SubscriptionPackage({
    required this.plan,
    required this.name,
    required this.description,
    required this.features,
    required this.prices,
    this.isPopular = false,
    required this.color,
  });

  double getPrice(String currency, BillingCycle cycle) {
    return prices[currency]?[cycle] ?? 0.0;
  }

  String getFormattedPrice(String currency, BillingCycle cycle) {
    final price = getPrice(currency, cycle);
    final symbol = currency == 'BDT' ? '৳' : '\$';
    return '$symbol${price.toStringAsFixed(2)}';
  }

  String getFormattedTotalPrice(String currency, BillingCycle cycle) {
    double price = getPrice(currency, cycle);
    
    if (cycle == BillingCycle.every_6_months) {
      price = price * 6;
    } else if (cycle == BillingCycle.yearly) {
      price = price * 12;
    }
    
    final symbol = currency == 'BDT' ? '৳' : '\$';
    return '$symbol${price.toStringAsFixed(2)}';
  }

  double getMonthlyEquivalent(String currency, BillingCycle cycle) {
    final price = getPrice(currency, cycle);
    
    if (cycle == BillingCycle.every_6_months) {
      return price / 6;
    } else if (cycle == BillingCycle.yearly) {
      return price / 12;
    }
    
    return price;
  }

  // Predefined packages
  static List<SubscriptionPackage> get packages => [
    SubscriptionPackage(
      plan: SubscriptionPlan.basic,
      name: 'Basic',
      description: 'Perfect for freelancers and small businesses',
      isPopular: false,
      color: Colors.blue,
      features: [
        'Up to 50 invoices/month',
        '5 clients',
        'Basic invoice templates',
        'PDF export',
        'Email support',
        'Dashboard analytics',
      ],
      prices: {
        'BDT': {
          BillingCycle.monthly: 199.0,
          BillingCycle.every_6_months: 999.0, // ~167/month
          BillingCycle.yearly: 1799.0, // ~150/month
        },
        'USD': {
          BillingCycle.monthly: 2.99,
          BillingCycle.every_6_months: 14.99, // ~2.50/month
          BillingCycle.yearly: 26.99, // ~2.25/month
        },
      },
    ),
    
    SubscriptionPackage(
      plan: SubscriptionPlan.standard,
      name: 'Standard',
      description: 'For growing businesses with more needs',
      isPopular: true,
      color: Colors.purple,
      features: [
        'Up to 200 invoices/month',
        'Unlimited clients',
        'Advanced invoice templates',
        'PDF & Excel export',
        'Priority email support',
        'Advanced analytics',
        'Recurring invoices',
        'Payment reminders',
        'Multi-currency support',
      ],
      prices: {
        'BDT': {
          BillingCycle.monthly: 499.0,
          BillingCycle.every_6_months: 2499.0, // ~416/month
          BillingCycle.yearly: 4499.0, // ~375/month
        },
        'USD': {
          BillingCycle.monthly: 6.99,
          BillingCycle.every_6_months: 34.99, // ~5.83/month
          BillingCycle.yearly: 62.99, // ~5.25/month
        },
      },
    ),
    
    SubscriptionPackage(
      plan: SubscriptionPlan.advanced,
      name: 'Advanced',
      description: 'Complete solution for enterprises',
      isPopular: false,
      color: Colors.orange,
      features: [
        'Unlimited invoices',
        'Unlimited clients & items',
        'Custom invoice templates',
        'Advanced exports (PDF, Excel, CSV)',
        '24/7 phone & email support',
        'Real-time analytics',
        'AI-powered insights',
        'Team collaboration',
        'API access',
        'White-labeling',
        'Custom domain',
        'Advanced security',
      ],
      prices: {
        'BDT': {
          BillingCycle.monthly: 999.0,
          BillingCycle.every_6_months: 4999.0, // ~833/month
          BillingCycle.yearly: 8999.0, // ~750/month
        },
        'USD': {
          BillingCycle.monthly: 12.99,
          BillingCycle.every_6_months: 64.99, // ~10.83/month
          BillingCycle.yearly: 116.99, // ~9.75/month
        },
      },
    ),
  ];

  // Free trial package
  static SubscriptionPackage get freeTrialPackage => SubscriptionPackage(
    plan: SubscriptionPlan.free,
    name: 'Free Trial',
    description: 'Try all features for 30 days',
    isPopular: false,
    color: Colors.green,
    features: [
      'All features unlocked',
      '30-day free trial',
      'Up to 10 invoices',
      'Up to 5 clients',
      'Basic support',
      'No credit card required',
    ],
    prices: {
      'BDT': {
        BillingCycle.monthly: 0.0,
      },
      'USD': {
        BillingCycle.monthly: 0.0,
      },
    },
  );
}

// User Limits based on subscription
class SubscriptionLimits {
  final int maxInvoicesPerMonth;
  final int maxClients;
  final int maxItems;
  final bool recurringInvoices;
  final bool aiFeatures;
  final bool advancedAnalytics;
  final bool teamCollaboration;
  final bool whiteLabeling;
  final bool apiAccess;
  final bool customTemplates;
  final bool paymentReminders;
  final bool multiCurrency;
  final bool prioritySupport;

  SubscriptionLimits({
    required this.maxInvoicesPerMonth,
    required this.maxClients,
    required this.maxItems,
    required this.recurringInvoices,
    required this.aiFeatures,
    required this.advancedAnalytics,
    required this.teamCollaboration,
    required this.whiteLabeling,
    required this.apiAccess,
    required this.customTemplates,
    required this.paymentReminders,
    required this.multiCurrency,
    required this.prioritySupport,
  });

  factory SubscriptionLimits.fromPlan(SubscriptionPlan plan) {
    switch (plan) {
      case SubscriptionPlan.free:
        return SubscriptionLimits(
          maxInvoicesPerMonth: 10,
          maxClients: 5,
          maxItems: 20,
          recurringInvoices: false,
          aiFeatures: false,
          advancedAnalytics: false,
          teamCollaboration: false,
          whiteLabeling: false,
          apiAccess: false,
          customTemplates: false,
          paymentReminders: false,
          multiCurrency: false,
          prioritySupport: false,
        );
      case SubscriptionPlan.basic:
        return SubscriptionLimits(
          maxInvoicesPerMonth: 50,
          maxClients: 50,
          maxItems: 100,
          recurringInvoices: true,
          aiFeatures: false,
          advancedAnalytics: true,
          teamCollaboration: false,
          whiteLabeling: false,
          apiAccess: false,
          customTemplates: false,
          paymentReminders: true,
          multiCurrency: false,
          prioritySupport: false,
        );
      case SubscriptionPlan.standard:
        return SubscriptionLimits(
          maxInvoicesPerMonth: 200,
          maxClients: 500,
          maxItems: 1000,
          recurringInvoices: true,
          aiFeatures: true,
          advancedAnalytics: true,
          teamCollaboration: true,
          whiteLabeling: false,
          apiAccess: false,
          customTemplates: true,
          paymentReminders: true,
          multiCurrency: true,
          prioritySupport: true,
        );
      case SubscriptionPlan.advanced:
        return SubscriptionLimits(
          maxInvoicesPerMonth: -1, // Unlimited
          maxClients: -1, // Unlimited
          maxItems: -1, // Unlimited
          recurringInvoices: true,
          aiFeatures: true,
          advancedAnalytics: true,
          teamCollaboration: true,
          whiteLabeling: true,
          apiAccess: true,
          customTemplates: true,
          paymentReminders: true,
          multiCurrency: true,
          prioritySupport: true,
        );
    }
  }
}