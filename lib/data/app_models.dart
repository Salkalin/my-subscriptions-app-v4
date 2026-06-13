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

class PurchasedReward {
  const PurchasedReward({
    required this.id,
    required this.rewardId,
    required this.title,
    required this.pointsCost,
    required this.activationCode,
    required this.purchasedAt,
  });

  final String id;
  final String rewardId;
  final String title;
  final int pointsCost;
  final String activationCode;
  final DateTime purchasedAt;

  factory PurchasedReward.fromJson(Map<String, dynamic> json) {
    return PurchasedReward(
      id: json['id'] as String? ?? '',
      rewardId: json['rewardId'] as String? ?? '',
      title: json['title'] as String? ?? 'Награда',
      pointsCost: (json['pointsCost'] as num?)?.toInt() ?? 0,
      activationCode: json['activationCode'] as String? ?? '',
      purchasedAt: DateTime.tryParse(json['purchasedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'rewardId': rewardId,
      'title': title,
      'pointsCost': pointsCost,
      'activationCode': activationCode,
      'purchasedAt': purchasedAt.toIso8601String(),
    };
  }
}


class ProfileFriendState {
  const ProfileFriendState({
    required this.friendKey,
    required this.relation,
    required this.isHidden,
    required this.updatedAt,
  });

  final String friendKey;
  final String relation;
  final bool isHidden;
  final DateTime updatedAt;

  ProfileFriendState copyWith({
    String? friendKey,
    String? relation,
    bool? isHidden,
    DateTime? updatedAt,
  }) {
    return ProfileFriendState(
      friendKey: friendKey ?? this.friendKey,
      relation: relation ?? this.relation,
      isHidden: isHidden ?? this.isHidden,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory ProfileFriendState.fromJson(Map<String, dynamic> json) {
    return ProfileFriendState(
      friendKey: json['friendKey'] as String? ?? '',
      relation: json['relation'] as String? ?? 'friend',
      isHidden: json['isHidden'] as bool? ?? false,
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'friendKey': friendKey,
      'relation': relation,
      'isHidden': isHidden,
      'updatedAt': updatedAt.toIso8601String(),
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

  WalletTransaction copyWith({
    String? id,
    String? title,
    double? amount,
    DateTime? date,
    String? type,
    String? subscriptionId,
  }) {
    return WalletTransaction(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      type: type ?? this.type,
      subscriptionId: subscriptionId ?? this.subscriptionId,
    );
  }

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
    required this.soundNotifications,
    required this.faceIdEnabled,
    required this.timezone,
    required this.autoTopUpEnabled,
    required this.autoTopUpThreshold,
    required this.autoTopUpAmount,
    required this.themeMode,
    required this.accentColorValue,
    required this.backgroundColorValue,
    required this.profileSubscriptionsVisibility,
    required this.profileAchievementsVisibility,
    required this.profilePointsVisibility,
    required this.profileChallengeVisibility,
    required this.profileShowPoints,
    required this.profileShowChallenge,
    required this.biometricEnabled,
    required this.tariffPlan,
  });

  final bool notify7Days;
  final bool notify3Days;
  final bool notify1Day;
  final bool soundNotifications;
  final bool faceIdEnabled;
  final String timezone;
  final bool autoTopUpEnabled;
  final double autoTopUpThreshold;
  final double autoTopUpAmount;
  final String themeMode;
  final int accentColorValue;
  final int backgroundColorValue;
  final String profileSubscriptionsVisibility;
  final String profileAchievementsVisibility;
  final String profilePointsVisibility;
  final String profileChallengeVisibility;
  final bool profileShowPoints;
  final bool profileShowChallenge;
  final bool biometricEnabled;
  final String tariffPlan;

  static const defaults = UserSettings(
    notify7Days: true,
    notify3Days: true,
    notify1Day: true,
    soundNotifications: true,
    faceIdEnabled: false,
    timezone: 'Europe/Moscow',
    autoTopUpEnabled: false,
    autoTopUpThreshold: 1000,
    autoTopUpAmount: 3000,
    themeMode: 'system',
    accentColorValue: 0xFFF97316,
    backgroundColorValue: 0xFFF8F7F3,
    profileSubscriptionsVisibility: 'Друзья',
    profileAchievementsVisibility: 'Все',
    profilePointsVisibility: 'Все',
    profileChallengeVisibility: 'Друзья',
    profileShowPoints: true,
    profileShowChallenge: true,
    biometricEnabled: false,
    tariffPlan: 'basic',
  );

  UserSettings copyWith({
    bool? notify7Days,
    bool? notify3Days,
    bool? notify1Day,
    bool? soundNotifications,
    bool? faceIdEnabled,
    String? timezone,
    bool? autoTopUpEnabled,
    double? autoTopUpThreshold,
    double? autoTopUpAmount,
    String? themeMode,
    int? accentColorValue,
    int? backgroundColorValue,
    String? profileSubscriptionsVisibility,
    String? profileAchievementsVisibility,
    String? profilePointsVisibility,
    String? profileChallengeVisibility,
    bool? profileShowPoints,
    bool? profileShowChallenge,
    bool? biometricEnabled,
    String? tariffPlan,
  }) {
    return UserSettings(
      notify7Days: notify7Days ?? this.notify7Days,
      notify3Days: notify3Days ?? this.notify3Days,
      notify1Day: notify1Day ?? this.notify1Day,
      soundNotifications: soundNotifications ?? this.soundNotifications,
      faceIdEnabled: faceIdEnabled ?? this.faceIdEnabled,
      timezone: timezone ?? this.timezone,
      autoTopUpEnabled: autoTopUpEnabled ?? this.autoTopUpEnabled,
      autoTopUpThreshold: autoTopUpThreshold ?? this.autoTopUpThreshold,
      autoTopUpAmount: autoTopUpAmount ?? this.autoTopUpAmount,
      themeMode: themeMode ?? this.themeMode,
      accentColorValue: accentColorValue ?? this.accentColorValue,
      backgroundColorValue: backgroundColorValue ?? this.backgroundColorValue,
      profileSubscriptionsVisibility:
          _normalizeProfileVisibility(profileSubscriptionsVisibility ?? this.profileSubscriptionsVisibility),
      profileAchievementsVisibility:
          _normalizeProfileVisibility(profileAchievementsVisibility ?? this.profileAchievementsVisibility),
      profilePointsVisibility:
          _normalizeProfileVisibility(profilePointsVisibility ?? this.profilePointsVisibility),
      profileChallengeVisibility:
          _normalizeProfileVisibility(profileChallengeVisibility ?? this.profileChallengeVisibility),
      profileShowPoints: profileShowPoints ?? this.profileShowPoints,
      profileShowChallenge: profileShowChallenge ?? this.profileShowChallenge,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      tariffPlan: _normalizeTariffPlan(tariffPlan ?? this.tariffPlan),
    );
  }

  factory UserSettings.fromJson(Map<String, dynamic> json) {
    return UserSettings(
      notify7Days: json['notify7Days'] as bool? ?? true,
      notify3Days: json['notify3Days'] as bool? ?? true,
      notify1Day: json['notify1Day'] as bool? ?? true,
      soundNotifications: json['soundNotifications'] as bool? ?? true,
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
      profileSubscriptionsVisibility: _normalizeProfileVisibility(
        json['profileSubscriptionsVisibility'] as String? ?? 'Друзья',
      ),
      profileAchievementsVisibility: _normalizeProfileVisibility(
        json['profileAchievementsVisibility'] as String? ?? 'Все',
      ),
      profilePointsVisibility: _normalizeProfileVisibility(
        json['profilePointsVisibility'] as String? ?? 'Все',
      ),
      profileChallengeVisibility: _normalizeProfileVisibility(
        json['profileChallengeVisibility'] as String? ?? 'Друзья',
      ),
      profileShowPoints: json['profileShowPoints'] as bool? ?? true,
      profileShowChallenge: json['profileShowChallenge'] as bool? ?? true,
      biometricEnabled: json['biometricEnabled'] as bool? ?? false,
      tariffPlan: _normalizeTariffPlan(json['tariffPlan'] as String? ?? 'basic'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'notify7Days': notify7Days,
      'notify3Days': notify3Days,
      'notify1Day': notify1Day,
      'soundNotifications': soundNotifications,
      'faceIdEnabled': faceIdEnabled,
      'timezone': timezone,
      'autoTopUpEnabled': autoTopUpEnabled,
      'autoTopUpThreshold': autoTopUpThreshold,
      'autoTopUpAmount': autoTopUpAmount,
      'themeMode': themeMode,
      'accentColorValue': accentColorValue,
      'backgroundColorValue': backgroundColorValue,
      'profileSubscriptionsVisibility': profileSubscriptionsVisibility,
      'profileAchievementsVisibility': profileAchievementsVisibility,
      'profilePointsVisibility': profilePointsVisibility,
      'profileChallengeVisibility': profileChallengeVisibility,
      'profileShowPoints': profileShowPoints,
      'profileShowChallenge': profileShowChallenge,
      'biometricEnabled': biometricEnabled,
      'tariffPlan': tariffPlan,
    };
  }

  static String _normalizeTariffPlan(String value) {
    final normalized = value.trim().toLowerCase();
    if (normalized == 'basic' || normalized == 'pro' || normalized == 'premium' || normalized == 'business') {
      return normalized;
    }

    return 'basic';
  }

  static String _normalizeProfileVisibility(String value) {
    final normalized = value.trim();
    if (normalized == 'Только я' || normalized == 'Друзья' || normalized == 'Все') {
      return normalized;
    }

    return 'Друзья';
  }
}

class AppSnapshot {
  const AppSnapshot({
    required this.seenOnboarding,
    required this.isLoggedIn,
    required this.phone,
    required this.displayName,
    required this.profileEmail,
    required this.profileBirthDate,
    required this.profileAge,
    required this.authPasscode,
    required this.walletBalance,
    required this.subscriptions,
    required this.transactions,
    required this.appNotifications,
    required this.purchasedRewards,
    required this.profileFriendStates,
    required this.merchantSubscriptions,
    required this.categories,
    required this.settings,
  });

  final bool seenOnboarding;
  final bool isLoggedIn;
  final String? phone;
  final String? displayName;
  final String? profileEmail;
  final String? profileBirthDate;
  final int? profileAge;
  final String authPasscode;
  final double walletBalance;
  final List<Subscription> subscriptions;
  final List<WalletTransaction> transactions;
  final List<AppNotification> appNotifications;
  final List<PurchasedReward> purchasedRewards;
  final List<ProfileFriendState> profileFriendStates;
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

  static List<PurchasedReward> _purchasedRewardsFromJson(Object? value) {
    if (value is! List) {
      return [];
    }

    final parsed = <PurchasedReward>[];

    for (final item in value) {
      if (item is Map<String, dynamic>) {
        parsed.add(PurchasedReward.fromJson(item));
      } else if (item is Map) {
        parsed.add(
          PurchasedReward.fromJson(Map<String, dynamic>.from(item)),
        );
      }
    }

    parsed.sort((a, b) => b.purchasedAt.compareTo(a.purchasedAt));
    return parsed;
  }


  static List<ProfileFriendState> _profileFriendStatesFromJson(Object? value) {
    if (value is! List) {
      return [];
    }

    final parsed = <ProfileFriendState>[];

    for (final item in value) {
      if (item is Map<String, dynamic>) {
        parsed.add(ProfileFriendState.fromJson(item));
      } else if (item is Map) {
        parsed.add(
          ProfileFriendState.fromJson(Map<String, dynamic>.from(item)),
        );
      }
    }

    return parsed.where((item) => item.friendKey.trim().isNotEmpty).toList();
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
      profileEmail: null,
      profileBirthDate: null,
      profileAge: null,
      authPasscode: '123456',
      walletBalance: 0,
      subscriptions: [],
      transactions: [],
      appNotifications: [],
      purchasedRewards: [],
      profileFriendStates: [],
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
      profileEmail: json['profileEmail'] as String?,
      profileBirthDate: json['profileBirthDate'] as String?,
      profileAge: (json['profileAge'] as num?)?.toInt(),
      authPasscode: (json['authPasscode'] as String?)?.trim().isNotEmpty == true
          ? (json['authPasscode'] as String).trim()
          : '123456',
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
      purchasedRewards: AppSnapshot._purchasedRewardsFromJson(
        json['purchasedRewards'],
      ),
      profileFriendStates: AppSnapshot._profileFriendStatesFromJson(
        json['profileFriendStates'],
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
      'profileEmail': profileEmail,
      'profileBirthDate': profileBirthDate,
      'profileAge': profileAge,
      'authPasscode': authPasscode,
      'walletBalance': walletBalance,
      'subscriptions': subscriptions.map((item) => item.toJson()).toList(),
      'transactions': transactions.take(100).map((item) => item.toJson()).toList(),
      'appNotifications':
          appNotifications.take(100).map((item) => item.toJson()).toList(),
      'purchasedRewards':
          purchasedRewards.map((item) => item.toJson()).toList(),
      'profileFriendStates':
          profileFriendStates.map((item) => item.toJson()).toList(),
      'merchantSubscriptions':
          merchantSubscriptions.map((item) => item.toJson()).toList(),
      'categories': categories.map((item) => item.toJson()).toList(),
      'settings': settings.toJson(),
    };
  }
}
