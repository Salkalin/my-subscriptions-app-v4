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

class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.isRead,
    required this.type,
    this.sourceKey,
  });

  final String id;
  final String title;
  final String body;
  final DateTime createdAt;
  final bool isRead;
  final String type;
  final String? sourceKey;

  AppNotification copyWith({
    String? id,
    String? title,
    String? body,
    DateTime? createdAt,
    bool? isRead,
    String? type,
    String? sourceKey,
  }) {
    return AppNotification(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      createdAt: createdAt ?? this.createdAt,
      isRead: isRead ?? this.isRead,
      type: type ?? this.type,
      sourceKey: sourceKey ?? this.sourceKey,
    );
  }

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Уведомление',
      body: json['body'] as String? ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      isRead: json['isRead'] as bool? ?? false,
      type: json['type'] as String? ?? 'general',
      sourceKey: json['sourceKey'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'createdAt': createdAt.toIso8601String(),
      'isRead': isRead,
      'type': type,
      'sourceKey': sourceKey,
    };
  }
}

class SubscriptionCategory {
  const SubscriptionCategory({
    required this.id,
    required this.name,
    required this.colorValue,
  });

  final String id;
  final String name;
  final int colorValue;

  SubscriptionCategory copyWith({
    String? id,
    String? name,
    int? colorValue,
  }) {
    return SubscriptionCategory(
      id: id ?? this.id,
      name: name ?? this.name,
      colorValue: colorValue ?? this.colorValue,
    );
  }

  factory SubscriptionCategory.fromJson(Map<String, dynamic> json) {
    return SubscriptionCategory(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Другое',
      colorValue: json['colorValue'] as int? ?? 0xFFFF7A1A,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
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
    required this.themeMode,
    required this.accentColorValue,
    required this.backgroundColorValue,
  });

  final bool notify7Days;
  final bool notify3Days;
  final bool notify1Day;
  final bool faceIdEnabled;
  final String timezone;
  final bool autoTopUpEnabled;
  final double autoTopUpThreshold;
  final double autoTopUpAmount;
  final String themeMode;
  final int accentColorValue;
  final int backgroundColorValue;

  static const defaults = UserSettings(
    notify7Days: true,
    notify3Days: true,
    notify1Day: true,
    faceIdEnabled: false,
    timezone: 'Europe/Moscow',
    autoTopUpEnabled: false,
    autoTopUpThreshold: 1000,
    autoTopUpAmount: 3000,
    themeMode: 'system',
    accentColorValue: 0xFFF97316,
    backgroundColorValue: 0xFFF8F7F3,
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
    String? themeMode,
    int? accentColorValue,
    int? backgroundColorValue,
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
      themeMode: themeMode ?? this.themeMode,
      accentColorValue: accentColorValue ?? this.accentColorValue,
      backgroundColorValue: backgroundColorValue ?? this.backgroundColorValue,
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
      autoTopUpThreshold:
          (json['autoTopUpThreshold'] as num?)?.toDouble() ?? 1000,
      autoTopUpAmount: (json['autoTopUpAmount'] as num?)?.toDouble() ?? 3000,
      themeMode: json['themeMode'] as String? ?? 'system',
      accentColorValue:
          (json['accentColorValue'] as num?)?.toInt() ?? 0xFFF97316,
      backgroundColorValue:
          (json['backgroundColorValue'] as num?)?.toInt() ?? 0xFFF8F7F3,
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
      'themeMode': themeMode,
      'accentColorValue': accentColorValue,
      'backgroundColorValue': backgroundColorValue,
    };
  }
}

class AppSnapshot {
  const AppSnapshot({
    required this.seenOnboarding,
    required this.isLoggedIn,
    required this.phone,
    required this.displayName,
    required this.walletBalance,
    required this.subscriptions,
    required this.transactions,
    required this.appNotifications,
    required this.merchantSubscriptions,
    required this.categories,
    required this.settings,
  });

  final bool seenOnboarding;
  final bool isLoggedIn;
  final String? phone;
  final String? displayName;
  final double walletBalance;
  final List<Subscription> subscriptions;
  final List<WalletTransaction> transactions;
  final List<AppNotification> appNotifications;
  final List<MerchantSubscription> merchantSubscriptions;
  final List<SubscriptionCategory> categories;
  final UserSettings settings;

  static const defaultCategories = <SubscriptionCategory>[
    SubscriptionCategory(
      id: 'entertainment',
      name: 'Развлечения',
      colorValue: 0xFFE94B5F,
    ),
    SubscriptionCategory(id: 'music', name: 'Музыка', colorValue: 0xFF22C55E),
    SubscriptionCategory(id: 'work', name: 'Работа', colorValue: 0xFF7C3AED),
    SubscriptionCategory(
      id: 'services',
      name: 'Сервисы',
      colorValue: 0xFF3B82F6,
    ),
    SubscriptionCategory(
      id: 'health',
      name: 'Здоровье',
      colorValue: 0xFFEC4899,
    ),
    SubscriptionCategory(id: 'other', name: 'Другое', colorValue: 0xFFFF7A1A),
  ];

  static List<SubscriptionCategory> normalizedCategories(
    List<SubscriptionCategory> source,
  ) {
    final result = <SubscriptionCategory>[];

    for (final category in source) {
      final name = category.name.trim();
      if (name.isEmpty) continue;

      final exists = result.any(
        (item) => item.name.toLowerCase() == name.toLowerCase(),
      );

      if (!exists) {
        result.add(category.copyWith(name: name));
      }
    }

    if (result.isEmpty) {
      result.addAll(defaultCategories);
    }

    final hasOther = result.any(
      (item) => item.name.toLowerCase() == 'другое',
    );

    if (!hasOther) {
      result.add(
        const SubscriptionCategory(
          id: 'other',
          name: 'Другое',
          colorValue: 0xFFFF7A1A,
        ),
      );
    }

    return result;
  }

  static List<AppNotification> _notificationsFromJson(Object? value) {
    if (value is! List) {
      return [];
    }

    final parsed = <AppNotification>[];

    for (final item in value) {
      if (item is Map<String, dynamic>) {
        parsed.add(AppNotification.fromJson(item));
      } else if (item is Map) {
        parsed.add(
          AppNotification.fromJson(Map<String, dynamic>.from(item)),
        );
      }
    }

    parsed.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return parsed.take(100).toList();
  }

  static List<SubscriptionCategory> _categoriesFromJson(Object? value) {
    if (value is! List) {
      return defaultCategories;
    }

    final parsed = <SubscriptionCategory>[];

    for (final item in value) {
      if (item is Map<String, dynamic>) {
        parsed.add(SubscriptionCategory.fromJson(item));
      } else if (item is Map) {
        parsed.add(
          SubscriptionCategory.fromJson(Map<String, dynamic>.from(item)),
        );
      }
    }

    return normalizedCategories(parsed);
  }

  factory AppSnapshot.empty() {
    return const AppSnapshot(
      seenOnboarding: false,
      isLoggedIn: false,
      phone: null,
      displayName: null,
      walletBalance: 0,
      subscriptions: [],
      transactions: [],
      appNotifications: [],
      merchantSubscriptions: [],
      categories: AppSnapshot.defaultCategories,
      settings: UserSettings.defaults,
    );
  }

  factory AppSnapshot.fromJson(Map<String, dynamic> json) {
    return AppSnapshot(
      seenOnboarding: json['seenOnboarding'] as bool? ?? false,
      isLoggedIn: json['isLoggedIn'] as bool? ?? false,
      phone: json['phone'] as String?,
      displayName: json['displayName'] as String?,
      walletBalance: (json['walletBalance'] as num?)?.toDouble() ?? 0,
      subscriptions: (json['subscriptions'] as List<dynamic>? ?? [])
          .map((item) => Subscription.fromJson(item as Map<String, dynamic>))
          .toList(),
      transactions: (json['transactions'] as List<dynamic>? ?? [])
          .take(100)
          .map((item) => WalletTransaction.fromJson(item as Map<String, dynamic>))
          .toList(),
      appNotifications: AppSnapshot._notificationsFromJson(
        json['appNotifications'],
      ),
      merchantSubscriptions:
          (json['merchantSubscriptions'] as List<dynamic>? ?? [])
              .map(
                (item) =>
                    MerchantSubscription.fromJson(item as Map<String, dynamic>),
              )
              .toList(),
      categories: AppSnapshot._categoriesFromJson(json['categories']),
      settings: UserSettings.fromJson(
        json['settings'] as Map<String, dynamic>? ?? {},
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'seenOnboarding': seenOnboarding,
      'isLoggedIn': isLoggedIn,
      'phone': phone,
      'displayName': displayName,
      'walletBalance': walletBalance,
      'subscriptions': subscriptions.map((item) => item.toJson()).toList(),
      'transactions': transactions.take(100).map((item) => item.toJson()).toList(),
      'appNotifications':
          appNotifications.take(100).map((item) => item.toJson()).toList(),
      'merchantSubscriptions':
          merchantSubscriptions.map((item) => item.toJson()).toList(),
      'categories': categories.map((item) => item.toJson()).toList(),
      'settings': settings.toJson(),
    };
  }
}
