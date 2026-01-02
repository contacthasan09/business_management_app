// lib/core/models/user.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:invoice_pro_plus/core/models/subscription.dart';

class User {
  final String uid;
  final String email;
  final String name;
  final String? phone;
  final String? photoURL;
  final String? companyName;
  final String? address;
  final String? city;
  final String? state;
  final String? country;
  final String? postalCode;
  final String? taxId;
  final String? businessType;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isEmailVerified;
  final bool isActive;
  final List<String>? roles;
  final Map<String, dynamic>? settings;
  final String currency; // For general app currency
  final String? timezone;
  final String? language;
  final String? stripeCustomerId;
  final String? paypalMerchantId;
  final String? bankAccountDetails;
  final String? invoiceTemplate;
  final double defaultTaxRate;
  final int defaultDueDays;
  final String? signatureURL;
  
  // Subscription related fields
  final SubscriptionPlan? currentSubscriptionPlan;
  final SubscriptionStatus? subscriptionStatus;
  final DateTime? subscriptionEndDate;
  final String? subscriptionId;
  final String? preferredCurrency; // For subscription currency preference

  User({
    required this.uid,
    required this.email,
    required this.name,
    this.phone,
    this.photoURL,
    this.companyName,
    this.address,
    this.city,
    this.state,
    this.country,
    this.postalCode,
    this.taxId,
    this.businessType,
    required this.createdAt,
    required this.updatedAt,
    this.isEmailVerified = false,
    this.isActive = true,
    this.roles,
    this.settings,
    this.currency = 'USD',
    this.timezone = 'UTC',
    this.language = 'en',
    this.stripeCustomerId,
    this.paypalMerchantId,
    this.bankAccountDetails,
    this.invoiceTemplate = 'default',
    this.defaultTaxRate = 0.0,
    this.defaultDueDays = 30,
    this.signatureURL,
    
    // Subscription fields
    this.currentSubscriptionPlan,
    this.subscriptionStatus,
    this.subscriptionEndDate,
    this.subscriptionId,
    this.preferredCurrency,
  });

  // Factory constructor to create from Firestore DocumentSnapshot
  factory User.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    
    return User(
      uid: doc.id,
      email: data['email'] ?? '',
      name: data['name'] ?? 'User',
      phone: data['phone'],
      photoURL: data['photoURL'],
      companyName: data['companyName'],
      address: data['address'],
      city: data['city'],
      state: data['state'],
      country: data['country'],
      postalCode: data['postalCode'],
      taxId: data['taxId'],
      businessType: data['businessType'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
      isEmailVerified: data['isEmailVerified'] ?? false,
      isActive: data['isActive'] ?? true,
      roles: List<String>.from(data['roles'] ?? []),
      settings: Map<String, dynamic>.from(data['settings'] ?? {}),
      currency: data['currency'] ?? 'USD',
      timezone: data['timezone'] ?? 'UTC',
      language: data['language'] ?? 'en',
      stripeCustomerId: data['stripeCustomerId'],
      paypalMerchantId: data['paypalMerchantId'],
      bankAccountDetails: data['bankAccountDetails'],
      invoiceTemplate: data['invoiceTemplate'] ?? 'default',
      defaultTaxRate: (data['defaultTaxRate'] ?? 0.0).toDouble(),
      defaultDueDays: data['defaultDueDays'] ?? 30,
      signatureURL: data['signatureURL'],
      
      // Subscription fields
      currentSubscriptionPlan: data['currentSubscriptionPlan'] != null 
          ? SubscriptionPlan.values[data['currentSubscriptionPlan']]
          : null,
      subscriptionStatus: data['subscriptionStatus'] != null
          ? SubscriptionStatus.values[data['subscriptionStatus']]
          : null,
      subscriptionEndDate: data['subscriptionEndDate'] != null
          ? (data['subscriptionEndDate'] as Timestamp).toDate()
          : null,
      subscriptionId: data['subscriptionId'],
      preferredCurrency: data['preferredCurrency'],
    );
  }

  // Factory constructor to create from Map
  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      uid: map['uid'],
      email: map['email'],
      name: map['name'],
      phone: map['phone'],
      photoURL: map['photoURL'],
      companyName: map['companyName'],
      address: map['address'],
      city: map['city'],
      state: map['state'],
      country: map['country'],
      postalCode: map['postalCode'],
      taxId: map['taxId'],
      businessType: map['businessType'],
      createdAt: map['createdAt'] is Timestamp 
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.parse(map['createdAt']),
      updatedAt: map['updatedAt'] is Timestamp 
          ? (map['updatedAt'] as Timestamp).toDate()
          : DateTime.parse(map['updatedAt']),
      isEmailVerified: map['isEmailVerified'] ?? false,
      isActive: map['isActive'] ?? true,
      roles: List<String>.from(map['roles'] ?? []),
      settings: Map<String, dynamic>.from(map['settings'] ?? {}),
      currency: map['currency'] ?? 'USD',
      timezone: map['timezone'] ?? 'UTC',
      language: map['language'] ?? 'en',
      stripeCustomerId: map['stripeCustomerId'],
      paypalMerchantId: map['paypalMerchantId'],
      bankAccountDetails: map['bankAccountDetails'],
      invoiceTemplate: map['invoiceTemplate'] ?? 'default',
      defaultTaxRate: (map['defaultTaxRate'] ?? 0.0).toDouble(),
      defaultDueDays: map['defaultDueDays'] ?? 30,
      signatureURL: map['signatureURL'],
      
      // Subscription fields
      currentSubscriptionPlan: map['currentSubscriptionPlan'] != null
          ? SubscriptionPlan.values[map['currentSubscriptionPlan']]
          : null,
      subscriptionStatus: map['subscriptionStatus'] != null
          ? SubscriptionStatus.values[map['subscriptionStatus']]
          : null,
      subscriptionEndDate: map['subscriptionEndDate'] != null
          ? DateTime.parse(map['subscriptionEndDate'])
          : null,
      subscriptionId: map['subscriptionId'],
      preferredCurrency: map['preferredCurrency'],
    );
  }

  // Convert to Map for Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'uid': uid,
      'email': email,
      'name': name,
      if (phone != null) 'phone': phone,
      if (photoURL != null) 'photoURL': photoURL,
      if (companyName != null) 'companyName': companyName,
      if (address != null) 'address': address,
      if (city != null) 'city': city,
      if (state != null) 'state': state,
      if (country != null) 'country': country,
      if (postalCode != null) 'postalCode': postalCode,
      if (taxId != null) 'taxId': taxId,
      if (businessType != null) 'businessType': businessType,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'isEmailVerified': isEmailVerified,
      'isActive': isActive,
      if (roles != null && roles!.isNotEmpty) 'roles': roles,
      if (settings != null && settings!.isNotEmpty) 'settings': settings,
      'currency': currency,
      'timezone': timezone,
      'language': language,
      if (stripeCustomerId != null) 'stripeCustomerId': stripeCustomerId,
      if (paypalMerchantId != null) 'paypalMerchantId': paypalMerchantId,
      if (bankAccountDetails != null) 'bankAccountDetails': bankAccountDetails,
      'invoiceTemplate': invoiceTemplate,
      'defaultTaxRate': defaultTaxRate,
      'defaultDueDays': defaultDueDays,
      if (signatureURL != null) 'signatureURL': signatureURL,
      
      // Subscription fields
      if (currentSubscriptionPlan != null) 'currentSubscriptionPlan': currentSubscriptionPlan!.index,
      if (subscriptionStatus != null) 'subscriptionStatus': subscriptionStatus!.index,
      if (subscriptionEndDate != null) 'subscriptionEndDate': Timestamp.fromDate(subscriptionEndDate!),
      if (subscriptionId != null) 'subscriptionId': subscriptionId,
      if (preferredCurrency != null) 'preferredCurrency': preferredCurrency,
    };
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'email': email,
      'name': name,
      'phone': phone,
      'photoURL': photoURL,
      'companyName': companyName,
      'address': address,
      'city': city,
      'state': state,
      'country': country,
      'postalCode': postalCode,
      'taxId': taxId,
      'businessType': businessType,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isEmailVerified': isEmailVerified,
      'isActive': isActive,
      'roles': roles,
      'settings': settings,
      'currency': currency,
      'timezone': timezone,
      'language': language,
      'stripeCustomerId': stripeCustomerId,
      'paypalMerchantId': paypalMerchantId,
      'bankAccountDetails': bankAccountDetails,
      'invoiceTemplate': invoiceTemplate,
      'defaultTaxRate': defaultTaxRate,
      'defaultDueDays': defaultDueDays,
      'signatureURL': signatureURL,
      
      // Subscription fields
      'currentSubscriptionPlan': currentSubscriptionPlan?.index,
      'subscriptionStatus': subscriptionStatus?.index,
      'subscriptionEndDate': subscriptionEndDate?.toIso8601String(),
      'subscriptionId': subscriptionId,
      'preferredCurrency': preferredCurrency,
    };
  }

  // Factory constructor from JSON
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      uid: json['uid'],
      email: json['email'],
      name: json['name'],
      phone: json['phone'],
      photoURL: json['photoURL'],
      companyName: json['companyName'],
      address: json['address'],
      city: json['city'],
      state: json['state'],
      country: json['country'],
      postalCode: json['postalCode'],
      taxId: json['taxId'],
      businessType: json['businessType'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      isEmailVerified: json['isEmailVerified'] ?? false,
      isActive: json['isActive'] ?? true,
      roles: List<String>.from(json['roles'] ?? []),
      settings: Map<String, dynamic>.from(json['settings'] ?? {}),
      currency: json['currency'] ?? 'USD',
      timezone: json['timezone'] ?? 'UTC',
      language: json['language'] ?? 'en',
      stripeCustomerId: json['stripeCustomerId'],
      paypalMerchantId: json['paypalMerchantId'],
      bankAccountDetails: json['bankAccountDetails'],
      invoiceTemplate: json['invoiceTemplate'] ?? 'default',
      defaultTaxRate: (json['defaultTaxRate'] ?? 0.0).toDouble(),
      defaultDueDays: json['defaultDueDays'] ?? 30,
      signatureURL: json['signatureURL'],
      
      // Subscription fields
      currentSubscriptionPlan: json['currentSubscriptionPlan'] != null
          ? SubscriptionPlan.values[json['currentSubscriptionPlan']]
          : null,
      subscriptionStatus: json['subscriptionStatus'] != null
          ? SubscriptionStatus.values[json['subscriptionStatus']]
          : null,
      subscriptionEndDate: json['subscriptionEndDate'] != null
          ? DateTime.parse(json['subscriptionEndDate'])
          : null,
      subscriptionId: json['subscriptionId'],
      preferredCurrency: json['preferredCurrency'],
    );
  }

  // Copy with method
  User copyWith({
    String? uid,
    String? email,
    String? name,
    String? phone,
    String? photoURL,
    String? companyName,
    String? address,
    String? city,
    String? state,
    String? country,
    String? postalCode,
    String? taxId,
    String? businessType,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isEmailVerified,
    bool? isActive,
    List<String>? roles,
    Map<String, dynamic>? settings,
    String? currency,
    String? timezone,
    String? language,
    String? stripeCustomerId,
    String? paypalMerchantId,
    String? bankAccountDetails,
    String? invoiceTemplate,
    double? defaultTaxRate,
    int? defaultDueDays,
    String? signatureURL,
    
    // Subscription fields
    SubscriptionPlan? currentSubscriptionPlan,
    SubscriptionStatus? subscriptionStatus,
    DateTime? subscriptionEndDate,
    String? subscriptionId,
    String? preferredCurrency,
  }) {
    return User(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      photoURL: photoURL ?? this.photoURL,
      companyName: companyName ?? this.companyName,
      address: address ?? this.address,
      city: city ?? this.city,
      state: state ?? this.state,
      country: country ?? this.country,
      postalCode: postalCode ?? this.postalCode,
      taxId: taxId ?? this.taxId,
      businessType: businessType ?? this.businessType,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      isActive: isActive ?? this.isActive,
      roles: roles ?? this.roles,
      settings: settings ?? this.settings,
      currency: currency ?? this.currency,
      timezone: timezone ?? this.timezone,
      language: language ?? this.language,
      stripeCustomerId: stripeCustomerId ?? this.stripeCustomerId,
      paypalMerchantId: paypalMerchantId ?? this.paypalMerchantId,
      bankAccountDetails: bankAccountDetails ?? this.bankAccountDetails,
      invoiceTemplate: invoiceTemplate ?? this.invoiceTemplate,
      defaultTaxRate: defaultTaxRate ?? this.defaultTaxRate,
      defaultDueDays: defaultDueDays ?? this.defaultDueDays,
      signatureURL: signatureURL ?? this.signatureURL,
      
      // Subscription fields
      currentSubscriptionPlan: currentSubscriptionPlan ?? this.currentSubscriptionPlan,
      subscriptionStatus: subscriptionStatus ?? this.subscriptionStatus,
      subscriptionEndDate: subscriptionEndDate ?? this.subscriptionEndDate,
      subscriptionId: subscriptionId ?? this.subscriptionId,
      preferredCurrency: preferredCurrency ?? this.preferredCurrency,
    );
  }

  // Utility methods
  String get displayName => name;
  
  String get displayEmail => email;
  
  String? get displayPhone => phone;
  
  String? get displayCompany => companyName;
  
  String? get displayAddress {
    List<String> parts = [];
    if (address != null && address!.isNotEmpty) parts.add(address!);
    if (city != null && city!.isNotEmpty) parts.add(city!);
    if (state != null && state!.isNotEmpty) parts.add(state!);
    if (country != null && country!.isNotEmpty) parts.add(country!);
    if (postalCode != null && postalCode!.isNotEmpty) parts.add(postalCode!);
    return parts.isNotEmpty ? parts.join(', ') : null;
  }
  
  bool get hasCompanyInfo => companyName != null && companyName!.isNotEmpty;
  
  bool get hasAddressInfo => displayAddress != null;
  
  bool get hasTaxInfo => taxId != null && taxId!.isNotEmpty;
  
  bool get hasPaymentInfo => stripeCustomerId != null || 
                            paypalMerchantId != null || 
                            bankAccountDetails != null;
  
  bool get hasSignature => signatureURL != null && signatureURL!.isNotEmpty;
  
  bool get isAdmin => roles?.contains('admin') ?? false;
  
  bool get isProUser => roles?.contains('pro') ?? false;
  
  // Subscription related getters
  bool get hasActiveSubscription {
    return subscriptionStatus == SubscriptionStatus.active || 
           subscriptionStatus == SubscriptionStatus.trial;
  }
  
  bool get isInTrial {
    return subscriptionStatus == SubscriptionStatus.trial;
  }
  
  bool get isSubscriptionExpired {
    return subscriptionStatus == SubscriptionStatus.expired;
  }
  
  bool get isSubscriptionCancelled {
    return subscriptionStatus == SubscriptionStatus.cancelled;
  }
  
  String? get formattedSubscriptionPlan {
    if (currentSubscriptionPlan == null) return null;
    switch (currentSubscriptionPlan!) {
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
  
  String? get formattedSubscriptionStatus {
    if (subscriptionStatus == null) return null;
    switch (subscriptionStatus!) {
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
  
  int? get daysLeftInSubscription {
    if (subscriptionEndDate == null) return null;
    final now = DateTime.now();
    if (now.isAfter(subscriptionEndDate!)) return 0;
    return subscriptionEndDate!.difference(now).inDays;
  }
  
  // Get subscription currency (falls back to app currency)
  String get subscriptionCurrency => preferredCurrency ?? currency;
  
  // Settings getters
  String get invoicePrefix => settings?['invoicePrefix'] ?? 'INV';
  
  String get quotePrefix => settings?['quotePrefix'] ?? 'QUO';
  
  String get receiptPrefix => settings?['receiptPrefix'] ?? 'RCPT';
  
  bool get autoGenerateInvoiceNumber => settings?['autoGenerateInvoiceNumber'] ?? true;
  
  bool get sendInvoiceAutomatically => settings?['sendInvoiceAutomatically'] ?? false;
  
  bool get sendPaymentReminders => settings?['sendPaymentReminders'] ?? true;
  
  int get reminderDaysBeforeDue => settings?['reminderDaysBeforeDue'] ?? 3;
  
  bool get includeTaxInPrice => settings?['includeTaxInPrice'] ?? false;
  
  bool get showTaxBreakdown => settings?['showTaxBreakdown'] ?? true;
  
  String get dateFormat => settings?['dateFormat'] ?? 'dd/MM/yyyy';
  
  String get timeFormat => settings?['timeFormat'] ?? '24h';
  
  String get numberFormat => settings?['numberFormat'] ?? '1,234.56';
  
  bool get darkMode => settings?['darkMode'] ?? false;
  
  bool get notificationsEnabled => settings?['notificationsEnabled'] ?? true;
  
  bool get emailNotifications => settings?['emailNotifications'] ?? true;
  
  bool get pushNotifications => settings?['pushNotifications'] ?? true;
  
  bool get autoBackup => settings?['autoBackup'] ?? true;
  
  String get backupFrequency => settings?['backupFrequency'] ?? 'daily';
  
  // Update settings
  User updateSetting(String key, dynamic value) {
    final newSettings = Map<String, dynamic>.from(settings ?? {});
    newSettings[key] = value;
    return copyWith(settings: newSettings);
  }

  // Add role
  User addRole(String role) {
    final newRoles = List<String>.from(roles ?? []);
    if (!newRoles.contains(role)) {
      newRoles.add(role);
    }
    return copyWith(roles: newRoles);
  }

  // Remove role
  User removeRole(String role) {
    final newRoles = List<String>.from(roles ?? []);
    newRoles.remove(role);
    return copyWith(roles: newRoles);
  }

  // Check if has role
  bool hasRole(String role) {
    return roles?.contains(role) ?? false;
  }

  // Get user initials for avatar
  String get initials {
    if (name.isEmpty) return 'U';
    final parts = name.split(' ');
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return (parts[0][0] + parts[parts.length - 1][0]).toUpperCase();
  }

  // Get avatar color based on name
  int get avatarColor {
    int hash = 0;
    for (int i = 0; i < name.length; i++) {
      hash = name.codeUnitAt(i) + ((hash << 5) - hash);
    }
    return hash & 0xFFFFFF;
  }

  // Validate user data
  bool get isValid {
    return uid.isNotEmpty && 
           email.isNotEmpty && 
           name.isNotEmpty &&
           createdAt.isBefore(DateTime.now()) &&
           updatedAt.isAfter(createdAt);
  }

  // Check if user is premium (based on subscription)
  bool get isPremium {
    return currentSubscriptionPlan == SubscriptionPlan.standard ||
           currentSubscriptionPlan == SubscriptionPlan.advanced ||
           hasRole('admin');
  }

  // Get subscription plan name (compatible with old getter)
  String? get subscriptionPlanName {
    if (hasRole('admin')) return 'Admin';
    if (hasRole('pro')) return 'Pro';
    if (hasRole('premium')) return 'Premium';
    if (hasRole('basic')) return 'Basic';
    return formattedSubscriptionPlan ?? 'Free';
  }

  // Get storage limit in MB based on subscription
  int get storageLimitMB {
    switch (currentSubscriptionPlan) {
      case SubscriptionPlan.advanced:
        return 10240; // 10GB
      case SubscriptionPlan.standard:
        return 5120; // 5GB
      case SubscriptionPlan.basic:
        return 2048; // 2GB
      case SubscriptionPlan.free:
      default:
        return 512; // 512MB
    }
  }

  // Get invoice limit per month based on subscription
  int get invoiceLimit {
    switch (currentSubscriptionPlan) {
      case SubscriptionPlan.advanced:
        return 999999; // Unlimited
      case SubscriptionPlan.standard:
        return 1000;
      case SubscriptionPlan.basic:
        return 500;
      case SubscriptionPlan.free:
      default:
        return 100;
    }
  }

  // Check if user can create more invoices
  bool canCreateInvoice(int currentMonthCount) {
    return currentMonthCount < invoiceLimit || hasRole('admin');
  }

  // Get features available to user based on subscription
  List<String> get availableFeatures {
    List<String> features = ['create_invoice', 'pdf_export', 'basic_reports'];
    
    if (currentSubscriptionPlan == SubscriptionPlan.basic) {
      features.addAll(['recurring_invoices', 'payment_reminders', 'advanced_reports']);
    }
    
    if (currentSubscriptionPlan == SubscriptionPlan.standard) {
      features.addAll([
        'recurring_invoices',
        'payment_reminders',
        'advanced_reports',
        'bulk_invoicing',
        'client_portal',
        'multi_currency',
        'custom_templates',
        'ai_features',
      ]);
    }
    
    if (currentSubscriptionPlan == SubscriptionPlan.advanced) {
      features.addAll([
        'recurring_invoices',
        'payment_reminders',
        'advanced_reports',
        'bulk_invoicing',
        'client_portal',
        'multi_currency',
        'custom_templates',
        'ai_features',
        'team_collaboration',
        'api_access',
        'white_labeling',
        'custom_domain',
      ]);
    }
    
    if (hasRole('admin')) {
      features.addAll(['team_management', 'white_label', 'custom_domain']);
    }
    
    return features;
  }

  // Check if feature is available
  bool hasFeature(String feature) {
    return availableFeatures.contains(feature) || hasRole('admin');
  }

  @override
  String toString() {
    return 'User(uid: $uid, name: $name, email: $email, subscription: ${formattedSubscriptionPlan})';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is User && other.uid == uid;
  }

  @override
  int get hashCode => uid.hashCode;
}

// User Statistics
class UserStats {
  final int totalInvoices;
  final int totalClients;
  final int totalItems;
  final double totalRevenue;
  final double outstandingBalance;
  final double overdueAmount;
  final int invoicesThisMonth;
  final double revenueThisMonth;
  final Map<String, int> invoicesByStatus;
  final Map<String, double> revenueByMonth;

  UserStats({
    required this.totalInvoices,
    required this.totalClients,
    required this.totalItems,
    required this.totalRevenue,
    required this.outstandingBalance,
    required this.overdueAmount,
    required this.invoicesThisMonth,
    required this.revenueThisMonth,
    required this.invoicesByStatus,
    required this.revenueByMonth,
  });

  factory UserStats.empty() {
    return UserStats(
      totalInvoices: 0,
      totalClients: 0,
      totalItems: 0,
      totalRevenue: 0.0,
      outstandingBalance: 0.0,
      overdueAmount: 0.0,
      invoicesThisMonth: 0,
      revenueThisMonth: 0.0,
      invoicesByStatus: {},
      revenueByMonth: {},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalInvoices': totalInvoices,
      'totalClients': totalClients,
      'totalItems': totalItems,
      'totalRevenue': totalRevenue,
      'outstandingBalance': outstandingBalance,
      'overdueAmount': overdueAmount,
      'invoicesThisMonth': invoicesThisMonth,
      'revenueThisMonth': revenueThisMonth,
      'invoicesByStatus': invoicesByStatus,
      'revenueByMonth': revenueByMonth,
    };
  }
}

// User Preferences
class UserPreferences {
  final String theme;
  final String language;
  final String currency;
  final bool darkMode;
  final bool notifications;
  final bool autoSave;
  final bool backupEnabled;
  final String backupFrequency;
  final String dateFormat;
  final String timeFormat;

  UserPreferences({
    this.theme = 'system',
    this.language = 'en',
    this.currency = 'USD',
    this.darkMode = false,
    this.notifications = true,
    this.autoSave = true,
    this.backupEnabled = true,
    this.backupFrequency = 'daily',
    this.dateFormat = 'dd/MM/yyyy',
    this.timeFormat = '24h',
  });

  factory UserPreferences.fromMap(Map<String, dynamic> map) {
    return UserPreferences(
      theme: map['theme'] ?? 'system',
      language: map['language'] ?? 'en',
      currency: map['currency'] ?? 'USD',
      darkMode: map['darkMode'] ?? false,
      notifications: map['notifications'] ?? true,
      autoSave: map['autoSave'] ?? true,
      backupEnabled: map['backupEnabled'] ?? true,
      backupFrequency: map['backupFrequency'] ?? 'daily',
      dateFormat: map['dateFormat'] ?? 'dd/MM/yyyy',
      timeFormat: map['timeFormat'] ?? '24h',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'theme': theme,
      'language': language,
      'currency': currency,
      'darkMode': darkMode,
      'notifications': notifications,
      'autoSave': autoSave,
      'backupEnabled': backupEnabled,
      'backupFrequency': backupFrequency,
      'dateFormat': dateFormat,
      'timeFormat': timeFormat,
    };
  }
}