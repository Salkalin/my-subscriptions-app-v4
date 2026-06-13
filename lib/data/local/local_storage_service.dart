import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../models/app_models.dart';
import 'app_database.dart';

class LocalStorageService {
  LocalStorageService({AppDatabase? database})
      : _database = database ?? AppDatabase.instance;

  static const _legacySnapshotKey = 'my_subscriptions_snapshot_v1';
  static const _snapshotSavedKey = 'snapshot_saved_v1';

  final AppDatabase _database;

  SharedPreferences? _prefs;

  Future<SharedPreferences> get _instance async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  Future<AppSnapshot> load() async {
    final db = await _database.database;
    final hasSqliteSnapshot = await _hasSqliteSnapshot(db);

    if (!hasSqliteSnapshot) {
      final migratedSnapshot = await _migrateLegacySnapshotIfNeeded();
      if (migratedSnapshot != null) {
        return migratedSnapshot;
      }

      return AppSnapshot.empty();
    }

    return _readSnapshot(db);
  }

  Future<void> save(AppSnapshot snapshot) async {
    final db = await _database.database;

    await db.transaction((txn) async {
      final batch = txn.batch();

      _queueClearSnapshotTables(batch);

      batch.insert('user_profile', {
        'id': 1,
        'seen_onboarding': _boolToInt(snapshot.seenOnboarding),
        'is_logged_in': _boolToInt(snapshot.isLoggedIn),
        'phone': snapshot.phone,
        'display_name': snapshot.displayName,
        'profile_email': snapshot.profileEmail,
        'profile_birth_date': snapshot.profileBirthDate,
        'profile_age': snapshot.profileAge,
        'auth_passcode': snapshot.authPasscode,
        'wallet_balance': snapshot.walletBalance,
      });

      batch.insert('user_settings', {
        'id': 1,
        'notify_7_days': _boolToInt(snapshot.settings.notify7Days),
        'notify_3_days': _boolToInt(snapshot.settings.notify3Days),
        'notify_1_day': _boolToInt(snapshot.settings.notify1Day),
        'sound_notifications': _boolToInt(snapshot.settings.soundNotifications),
        'face_id_enabled': _boolToInt(snapshot.settings.faceIdEnabled),
        'timezone': snapshot.settings.timezone,
        'auto_top_up_enabled': _boolToInt(snapshot.settings.autoTopUpEnabled),
        'auto_top_up_threshold': snapshot.settings.autoTopUpThreshold,
        'auto_top_up_amount': snapshot.settings.autoTopUpAmount,
        'theme_mode': snapshot.settings.themeMode,
        'accent_color_value': snapshot.settings.accentColorValue,
        'background_color_value': snapshot.settings.backgroundColorValue,
        'profile_subscriptions_visibility':
            snapshot.settings.profileSubscriptionsVisibility,
        'profile_achievements_visibility':
            snapshot.settings.profileAchievementsVisibility,
        'profile_points_visibility': snapshot.settings.profilePointsVisibility,
        'profile_challenge_visibility': snapshot.settings.profileChallengeVisibility,
        'profile_show_points': _boolToInt(snapshot.settings.profileShowPoints),
        'profile_show_challenge':
            _boolToInt(snapshot.settings.profileShowChallenge),
        'biometric_enabled': _boolToInt(snapshot.settings.biometricEnabled),
        'tariff_plan': snapshot.settings.tariffPlan,
      });

      for (var index = 0; index < snapshot.categories.length; index++) {
        final item = snapshot.categories[index];
        batch.insert('subscription_categories', {
          'id': item.id,
          'name': item.name,
          'color_value': item.colorValue,
          'sort_order': index,
        });
      }

      for (var index = 0; index < snapshot.subscriptions.length; index++) {
        final item = snapshot.subscriptions[index];
        batch.insert('subscriptions', {
          'id': item.id,
          'title': item.title,
          'description': item.description,
          'category': item.category,
          'price': item.price,
          'period': item.period,
          'next_payment_date': item.nextPaymentDate.millisecondsSinceEpoch,
          'is_active': _boolToInt(item.isActive),
          'color_value': item.colorValue,
          'sort_order': index,
        });
      }

      final transactions = snapshot.transactions.take(100).toList();
      for (var index = 0; index < transactions.length; index++) {
        final item = transactions[index];
        batch.insert('wallet_transactions', {
          'id': item.id,
          'title': item.title,
          'amount': item.amount,
          'date': item.date.millisecondsSinceEpoch,
          'type': item.type,
          'subscription_id': item.subscriptionId,
          'sort_order': index,
        });
      }

      final appNotifications = snapshot.appNotifications.take(100).toList();
      for (var index = 0; index < appNotifications.length; index++) {
        final item = appNotifications[index];
        batch.insert('app_notifications', {
          'id': item.id,
          'title': item.title,
          'body': item.body,
          'created_at': item.createdAt.millisecondsSinceEpoch,
          'is_read': _boolToInt(item.isRead),
          'type': item.type,
          'source_key': item.sourceKey,
          'sort_order': index,
        });
      }

      for (var index = 0; index < snapshot.purchasedRewards.length; index++) {
        final item = snapshot.purchasedRewards[index];
        batch.insert('purchased_rewards', {
          'id': item.id,
          'reward_id': item.rewardId,
          'title': item.title,
          'points_cost': item.pointsCost,
          'activation_code': item.activationCode,
          'purchased_at': item.purchasedAt.millisecondsSinceEpoch,
          'sort_order': index,
        });
      }

      for (var index = 0; index < snapshot.profileFriendStates.length; index++) {
        final item = snapshot.profileFriendStates[index];
        batch.insert('profile_friend_states', {
          'friend_key': item.friendKey,
          'relation': item.relation,
          'is_hidden': _boolToInt(item.isHidden),
          'updated_at': item.updatedAt.millisecondsSinceEpoch,
          'sort_order': index,
        });
      }

      for (
        var index = 0;
        index < snapshot.merchantSubscriptions.length;
        index++
      ) {
        final item = snapshot.merchantSubscriptions[index];
        batch.insert('merchant_subscriptions', {
          'id': item.id,
          'title': item.title,
          'description': item.description,
          'price': item.price,
          'period': item.period,
          'subscribers': item.subscribers,
          'earned': item.earned,
          'sort_order': index,
        });
      }

      batch.insert(
        'app_meta',
        {
          'key': _snapshotSavedKey,
          'value': 'true',
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      await batch.commit(noResult: true);
    });
  }

  Future<void> updateDisplayName(String? displayName) async {
    final db = await _database.database;

    await db.update(
      'user_profile',
      {'display_name': displayName},
      where: 'id = ?',
      whereArgs: [1],
    );
  }

  Future<void> updateProfileDetails({
    required String? displayName,
    required String? profileEmail,
    required String? profileBirthDate,
    required String? phone,
  }) async {
    final db = await _database.database;

    await db.update(
      'user_profile',
      {
        'display_name': displayName,
        'profile_email': profileEmail,
        'profile_birth_date': profileBirthDate,
        'profile_age': null,
        'phone': phone,
      },
      where: 'id = ?',
      whereArgs: [1],
    );
  }

  Future<void> clear() async {
    final db = await _database.database;

    await db.transaction((txn) async {
      final batch = txn.batch();
      _queueClearSnapshotTables(batch);
      await batch.commit(noResult: true);
    });

    final prefs = await _instance;
    await prefs.remove(_legacySnapshotKey);
  }

  Future<bool> _hasSqliteSnapshot(Database db) async {
    final rows = await db.query(
      'app_meta',
      columns: ['value'],
      where: 'key = ?',
      whereArgs: [_snapshotSavedKey],
      limit: 1,
    );

    return rows.isNotEmpty && rows.first['value'] == 'true';
  }

  Future<AppSnapshot?> _migrateLegacySnapshotIfNeeded() async {
    final prefs = await _instance;

    final raw = prefs.getString(_legacySnapshotKey);
    if (raw == null || raw.isEmpty) {
      return null;
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        return null;
      }

      final snapshot = AppSnapshot.fromJson(decoded);
      await save(snapshot);
      return snapshot;
    } catch (_) {
      return null;
    }
  }

  Future<AppSnapshot> _readSnapshot(Database db) async {
    final profileRows = await db.query('user_profile', limit: 1);
    if (profileRows.isEmpty) {
      return AppSnapshot.empty();
    }

    final profile = profileRows.first;
    final settings = await _readSettings(db);

    final categoryRows = await db.query(
      'subscription_categories',
      orderBy: 'sort_order ASC',
    );

    final subscriptionRows = await db.query(
      'subscriptions',
      orderBy: 'sort_order ASC',
    );

    final transactionRows = await db.query(
      'wallet_transactions',
      orderBy: 'sort_order ASC',
      limit: 100,
    );

    final notificationRows = await db.query(
      'app_notifications',
      orderBy: 'sort_order ASC',
      limit: 100,
    );

    final rewardRows = await db.query(
      'purchased_rewards',
      orderBy: 'sort_order ASC',
    );

    final friendStateRows = await db.query(
      'profile_friend_states',
      orderBy: 'sort_order ASC',
    );

    final merchantRows = await db.query(
      'merchant_subscriptions',
      orderBy: 'sort_order ASC',
    );

    return AppSnapshot(
      seenOnboarding: _intToBool(profile['seen_onboarding']),
      isLoggedIn: _intToBool(profile['is_logged_in']),
      phone: profile['phone'] as String?,
      displayName: profile['display_name'] as String?,
      profileEmail: profile['profile_email'] as String?,
      profileBirthDate: profile['profile_birth_date'] as String?,
      profileAge: profile['profile_age'] as int?,
      authPasscode: _readString(profile, 'auth_passcode', '123456'),
      walletBalance: _toDouble(profile['wallet_balance']),
      subscriptions: subscriptionRows.map(_subscriptionFromRow).toList(),
      transactions: transactionRows.map(_transactionFromRow).toList(),
      appNotifications: notificationRows.map(_notificationFromRow).toList(),
      purchasedRewards: rewardRows.map(_purchasedRewardFromRow).toList(),
      profileFriendStates:
          friendStateRows.map(_profileFriendStateFromRow).toList(),
      merchantSubscriptions: merchantRows.map(_merchantSubscriptionFromRow).toList(),
      categories: AppSnapshot.normalizedCategories(
        categoryRows.map(_categoryFromRow).toList(),
      ),
      settings: settings,
    );
  }

  Future<UserSettings> _readSettings(Database db) async {
    final rows = await db.query('user_settings', limit: 1);
    if (rows.isEmpty) return UserSettings.defaults;

    final row = rows.first;

    return UserSettings(
      notify7Days: _intToBool(row['notify_7_days']),
      notify3Days: _intToBool(row['notify_3_days']),
      notify1Day: _intToBool(row['notify_1_day']),
      soundNotifications: _intToBool(
        row['sound_notifications'] ??
            (UserSettings.defaults.soundNotifications ? 1 : 0),
      ),
      faceIdEnabled: _intToBool(row['face_id_enabled']),
      timezone: row['timezone'] as String? ?? UserSettings.defaults.timezone,
      autoTopUpEnabled: _intToBool(row['auto_top_up_enabled']),
      autoTopUpThreshold: _toDouble(row['auto_top_up_threshold']),
      autoTopUpAmount: _toDouble(row['auto_top_up_amount']),
      themeMode: row['theme_mode'] as String? ?? UserSettings.defaults.themeMode,
      accentColorValue: _toInt(
        row['accent_color_value'],
        fallback: UserSettings.defaults.accentColorValue,
      ),
      backgroundColorValue: _toInt(
        row['background_color_value'],
        fallback: UserSettings.defaults.backgroundColorValue,
      ),
      profileSubscriptionsVisibility: _readString(
        row,
        'profile_subscriptions_visibility',
        UserSettings.defaults.profileSubscriptionsVisibility,
      ),
      profileAchievementsVisibility: _readString(
        row,
        'profile_achievements_visibility',
        UserSettings.defaults.profileAchievementsVisibility,
      ),
      profilePointsVisibility: _readString(
        row,
        'profile_points_visibility',
        UserSettings.defaults.profilePointsVisibility,
      ),
      profileChallengeVisibility: _readString(
        row,
        'profile_challenge_visibility',
        UserSettings.defaults.profileChallengeVisibility,
      ),
      profileShowPoints: _intToBool(
        row['profile_show_points'] ??
            (UserSettings.defaults.profileShowPoints ? 1 : 0),
      ),
      profileShowChallenge: _intToBool(
        row['profile_show_challenge'] ??
            (UserSettings.defaults.profileShowChallenge ? 1 : 0),
      ),
      biometricEnabled: _intToBool(
        row['biometric_enabled'] ??
            (UserSettings.defaults.biometricEnabled ? 1 : 0),
      ),
      tariffPlan: _readString(
        row,
        'tariff_plan',
        UserSettings.defaults.tariffPlan,
      ),
    );
  }


  void _queueClearSnapshotTables(Batch batch) {
    batch.delete('user_profile');
    batch.delete('user_settings');
    batch.delete('subscription_categories');
    batch.delete('subscriptions');
    batch.delete('wallet_transactions');
    batch.delete('app_notifications');
    batch.delete('purchased_rewards');
    batch.delete('profile_friend_states');
    batch.delete('merchant_subscriptions');
    batch.delete('app_meta');
  }

  Subscription _subscriptionFromRow(Map<String, Object?> row) {
    return Subscription(
      id: row['id'] as String,
      title: row['title'] as String,
      description: row['description'] as String,
      category: row['category'] as String,
      price: _toDouble(row['price']),
      period: row['period'] as String,
      nextPaymentDate: _dateFromMilliseconds(row['next_payment_date']),
      isActive: _intToBool(row['is_active']),
      colorValue: row['color_value'] as int,
    );
  }

  WalletTransaction _transactionFromRow(Map<String, Object?> row) {
    return WalletTransaction(
      id: row['id'] as String,
      title: row['title'] as String,
      amount: _toDouble(row['amount']),
      date: _dateFromMilliseconds(row['date']),
      type: row['type'] as String,
      subscriptionId: row['subscription_id'] as String?,
    );
  }

  AppNotification _notificationFromRow(Map<String, Object?> row) {
    return AppNotification(
      id: row['id'] as String,
      title: row['title'] as String,
      body: row['body'] as String,
      createdAt: _dateFromMilliseconds(row['created_at']),
      isRead: _intToBool(row['is_read']),
      type: row['type'] as String,
      sourceKey: row['source_key'] as String?,
    );
  }

  PurchasedReward _purchasedRewardFromRow(Map<String, Object?> row) {
    return PurchasedReward(
      id: row['id'] as String,
      rewardId: row['reward_id'] as String,
      title: row['title'] as String,
      pointsCost: _toInt(row['points_cost'], fallback: 0),
      activationCode: row['activation_code'] as String,
      purchasedAt: _dateFromMilliseconds(row['purchased_at']),
    );
  }


  ProfileFriendState _profileFriendStateFromRow(Map<String, Object?> row) {
    return ProfileFriendState(
      friendKey: row['friend_key'] as String,
      relation: row['relation'] as String? ?? 'friend',
      isHidden: _intToBool(row['is_hidden']),
      updatedAt: _dateFromMilliseconds(row['updated_at']),
    );
  }

  MerchantSubscription _merchantSubscriptionFromRow(
    Map<String, Object?> row,
  ) {
    return MerchantSubscription(
      id: row['id'] as String,
      title: row['title'] as String,
      description: row['description'] as String,
      price: _toDouble(row['price']),
      period: row['period'] as String,
      subscribers: row['subscribers'] as int,
      earned: _toDouble(row['earned']),
    );
  }

  SubscriptionCategory _categoryFromRow(Map<String, Object?> row) {
    return SubscriptionCategory(
      id: row['id'] as String,
      name: row['name'] as String,
      colorValue: row['color_value'] as int,
    );
  }

  int _boolToInt(bool value) => value ? 1 : 0;

  bool _intToBool(Object? value) {
    if (value is bool) return value;
    if (value is int) return value == 1;
    if (value is num) return value.toInt() == 1;
    return false;
  }

  double _toDouble(Object? value) {
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is num) return value.toDouble();
    return 0;
  }

  int _toInt(Object? value, {required int fallback}) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return fallback;
  }

  String _readString(
    Map<String, Object?> row,
    String key,
    String fallback,
  ) {
    if (!row.containsKey(key)) return fallback;

    final value = row[key];
    if (value is! String) return fallback;

    final trimmed = value.trim();
    return trimmed.isEmpty ? fallback : trimmed;
  }

  DateTime _dateFromMilliseconds(Object? value) {
    if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value);
    }

    if (value is num) {
      return DateTime.fromMillisecondsSinceEpoch(value.toInt());
    }

    return DateTime.now();
  }
}

