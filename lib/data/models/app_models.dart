class Subscription {
  const Subscription({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    required this.period,
    required this.nextPaymentDate,
    required this.isActive,
    required this.colorValue,
  });

  final String id;
  final String title;
  final String description;
  final String category;
  final double price;
  final String period;
  final DateTime nextPaymentDate;
  final bool isActive;
  final int colorValue;

  Subscription copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    double? price,
    String? period,
    DateTime? nextPaymentDate,
    bool? isActive,
    int? colorValue,
  }) {
    return Subscription(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      price: price ?? this.price,
      period: period ?? this.period,
      nextPaymentDate: nextPaymentDate ?? this.nextPaymentDate,
      isActive: isActive ?? this.isActive,
      colorValue: colorValue ?? this.colorValue,
    );
  }

  factory Subscription.fromJson(Map<String, dynamic> json) {
    return Subscription(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      category: json['category'] as String,
      price: (json['price'] as num).toDouble(),
      period: json['period'] as String,
      nextPaymentDate: DateTime.parse(json['nextPaymentDate'] as String),
      isActive: json['isActive'] as bool,
      colorValue: json['colorValue'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'price': price,
      'period': period,
      'nextPaymentDate': nextPaymentDate.toIso8601String(),
      'isActive': isActive,
      'colorValue': colorValue,
    };
  }
}

class WalletTransaction {
  const WalletTransaction({
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.type,
    this.subscriptionId,
  });

  final String id;
  final String title;
  final double amount;
  final DateTime date;
  final String type;
  final String? subscriptionId;

  factory WalletTransaction.fromJson(Map<String, dynamic> json) {
    return WalletTransaction(
      id: json['id'] as String,
      title: json['title'] as String,
      amount: (json['amount'] as num).toDouble(),
      date: DateTime.parse(json['date'] as String),
      type: json['type'] as String,
      subscriptionId: json['subscriptionId'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'date': date.toIso8601String(),
      'type': type,
      'subscriptionId': subscriptionId,
    };
  }
}

class MerchantSubscription {
  const MerchantSubscription({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.period,
    required this.subscribers,
    required this.earned,
  });

  final String id;
  final String title;
  final String description;
  final double price;
  final String period;
  final int subscribers;
  final double earned;

  MerchantSubscription copyWith({
    String? id,
    String? title,
    String? description,
    double? price,
    String? period,
    int? subscribers,
    double? earned,
  }) {
    return MerchantSubscription(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      price: price ?? this.price,
      period: period ?? this.period,
      subscribers: subscribers ?? this.subscribers,
      earned: earned ?? this.earned,
    );
  }

  factory MerchantSubscription.fromJson(Map<String, dynamic> json) {
    return MerchantSubscription(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      price: (json['price'] as num).toDouble(),
      period: json['period'] as String,
      subscribers: json['subscribers'] as int,
      earned: (json['earned'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'price': price,
      'period': period,
      'subscribers': subscribers,
      'earned': earned,
    };
  }
}

class UserSettings {
  const UserSettings({
    required this.notify7Days,
    required this.notify3Days,
    required this.notify1Day,
    required this.faceIdEnabled,
    required this.timezone,
    required this.autoTopUpEnabled,
    required this.autoTopUpThreshold,
    required this.autoTopUpAmount,
  });

  final bool notify7Days;
  final bool notify3Days;
  final bool notify1Day;
  final bool faceIdEnabled;
  final String timezone;
  final bool autoTopUpEnabled;
  final double autoTopUpThreshold;
  final double autoTopUpAmount;

  static const defaults = UserSettings(
    notify7Days: true,
    notify3Days: true,
    notify1Day: true,
    faceIdEnabled: false,
    timezone: 'Europe/Moscow',
    autoTopUpEnabled: false,
    autoTopUpThreshold: 1000,
    autoTopUpAmount: 3000,
  );

  UserSettings copyWith({
    bool? notify7Days,
    bool? notify3Days,
    bool? notify1Day,
    bool? faceIdEnabled,
    String? timezone,
    bool? autoTopUpEnabled,
    double? autoTopUpThreshold,
    double? autoTopUpAmount,
  }) {
    return UserSettings(
      notify7Days: notify7Days ?? this.notify7Days,
      notify3Days: notify3Days ?? this.notify3Days,
      notify1Day: notify1Day ?? this.notify1Day,
      faceIdEnabled: faceIdEnabled ?? this.faceIdEnabled,
      timezone: timezone ?? this.timezone,
      autoTopUpEnabled: autoTopUpEnabled ?? this.autoTopUpEnabled,
      autoTopUpThreshold: autoTopUpThreshold ?? this.autoTopUpThreshold,
      autoTopUpAmount: autoTopUpAmount ?? this.autoTopUpAmount,
    );
  }

  factory UserSettings.fromJson(Map<String, dynamic> json) {
    return UserSettings(
      notify7Days: json['notify7Days'] as bool? ?? true,
      notify3Days: json['notify3Days'] as bool? ?? true,
      notify1Day: json['notify1Day'] as bool? ?? true,
      faceIdEnabled: json['faceIdEnabled'] as bool? ?? false,
      timezone: json['timezone'] as String? ?? 'Europe/Moscow',
      autoTopUpEnabled: json['autoTopUpEnabled'] as bool? ?? false,
      autoTopUpThreshold: (json['autoTopUpThreshold'] as num?)?.toDouble() ?? 1000,
      autoTopUpAmount: (json['autoTopUpAmount'] as num?)?.toDouble() ?? 3000,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'notify7Days': notify7Days,
      'notify3Days': notify3Days,
      'notify1Day': notify1Day,
      'faceIdEnabled': faceIdEnabled,
      'timezone': timezone,
      'autoTopUpEnabled': autoTopUpEnabled,
      'autoTopUpThreshold': autoTopUpThreshold,
      'autoTopUpAmount': autoTopUpAmount,
    };
  }
}

class AppSnapshot {
  const AppSnapshot({
    required this.seenOnboarding,
    required this.isLoggedIn,
    required this.phone,
    required this.walletBalance,
    required this.subscriptions,
    required this.transactions,
    required this.merchantSubscriptions,
    required this.settings,
  });

  final bool seenOnboarding;
  final bool isLoggedIn;
  final String? phone;
  final double walletBalance;
  final List<Subscription> subscriptions;
  final List<WalletTransaction> transactions;
  final List<MerchantSubscription> merchantSubscriptions;
  final UserSettings settings;

  factory AppSnapshot.empty() {
    return const AppSnapshot(
      seenOnboarding: false,
      isLoggedIn: false,
      phone: null,
      walletBalance: 0,
      subscriptions: [],
      transactions: [],
      merchantSubscriptions: [],
      settings: UserSettings.defaults,
    );
  }

  factory AppSnapshot.fromJson(Map<String, dynamic> json) {
    return AppSnapshot(
      seenOnboarding: json['seenOnboarding'] as bool? ?? false,
      isLoggedIn: json['isLoggedIn'] as bool? ?? false,
      phone: json['phone'] as String?,
      walletBalance: (json['walletBalance'] as num?)?.toDouble() ?? 0,
      subscriptions: (json['subscriptions'] as List<dynamic>? ?? [])
          .map((item) => Subscription.fromJson(item as Map<String, dynamic>))
          .toList(),
      transactions: (json['transactions'] as List<dynamic>? ?? [])
          .take(100)
          .map((item) => WalletTransaction.fromJson(item as Map<String, dynamic>))
          .toList(),
      merchantSubscriptions: (json['merchantSubscriptions'] as List<dynamic>? ?? [])
          .map((item) => MerchantSubscription.fromJson(item as Map<String, dynamic>))
          .toList(),
      settings: UserSettings.fromJson(json['settings'] as Map<String, dynamic>? ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'seenOnboarding': seenOnboarding,
      'isLoggedIn': isLoggedIn,
      'phone': phone,
      'walletBalance': walletBalance,
      'subscriptions': subscriptions.map((item) => item.toJson()).toList(),
      'transactions': transactions.take(100).map((item) => item.toJson()).toList(),
      'merchantSubscriptions': merchantSubscriptions.map((item) => item.toJson()).toList(),
      'settings': settings.toJson(),
    };
  }
}
