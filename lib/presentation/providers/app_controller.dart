import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/dates.dart';
import '../../core/utils/money.dart';
import '../../data/local/local_storage_service.dart';
import '../../data/local/notification_service.dart';
import '../../data/models/app_models.dart';

class PaidSubscriptionAction {
  const PaidSubscriptionAction({
    required this.subscriptionId,
    required this.previousPaymentDate,
    required this.nextPaymentDate,
    required this.transactionId,
    required this.previousWalletBalance,
  });

  final String subscriptionId;
  final DateTime previousPaymentDate;
  final DateTime nextPaymentDate;
  final String transactionId;
  final double previousWalletBalance;
}

class RewardPurchaseResult {
  const RewardPurchaseResult.success({required this.reward})
      : success = true,
        missingPoints = 0;

  const RewardPurchaseResult.notEnoughPoints({required this.missingPoints})
      : success = false,
        reward = null;

  final bool success;
  final int missingPoints;
  final PurchasedReward? reward;
}

class AppController extends ChangeNotifier {
  AppController(this._storage);

  static const defaultAuthPasscode = '123456';

  final LocalStorageService _storage;
  final ValueNotifier<int> _appShellVersion = ValueNotifier<int>(0);

  Future<void> _saveQueue = Future<void>.value();

  bool _derivedDataDirty = true;
  List<Subscription> _activeSubscriptionsCache = const [];
  List<Subscription> _archivedSubscriptionsCache = const [];
  List<Subscription> _upcomingSubscriptionsCache = const [];
  List<WalletTransaction> _sortedTransactionsCache = const [];
  List<AppNotification> _sortedAppNotificationsCache = const [];
  List<String> _categoryNamesCache = const [];
  Map<String, double> _categoryStatsCache = const {};
  double _monthlyCostCache = 0;
  double _yearlyCostCache = 0;
  double _averageCheckCache = 0;
  double _monthsLeftCache = 0;
  DateTime? _nextPaymentDateCache;
  int _unreadNotificationCountCache = 0;

  Listenable get appShellListenable => _appShellVersion;

  void _notifyAppShell() {
    _appShellVersion.value++;
  }

  void _notifyDataChanged() {
    _markDerivedDataDirty();
    notifyListeners();
  }

  void _notifyAppShellAndListeners() {
    _notifyAppShell();
    _notifyDataChanged();
  }

  void _markDerivedDataDirty() {
    _derivedDataDirty = true;
  }

  void _refreshDerivedDataIfNeeded() {
    if (!_derivedDataDirty) return;

    final active = subscriptions.where((item) => item.isActive).toList()
      ..sort((a, b) => a.nextPaymentDate.compareTo(b.nextPaymentDate));

    final archived = subscriptions.where((item) => !item.isActive).toList()
      ..sort((a, b) => a.title.compareTo(b.title));

    final categoryStats = <String, double>{};
    var monthlyCost = 0.0;

    for (final item in active) {
      final monthlyValue = monthlyEquivalent(item.price, item.period);
      monthlyCost += monthlyValue;
      categoryStats[item.category] =
          (categoryStats[item.category] ?? 0) + monthlyValue;
    }

    final sortedCategoryStats = Map<String, double>.fromEntries(
      categoryStats.entries.toList()..sort((a, b) => b.value.compareTo(a.value)),
    );

    final sortedTransactions = transactions.toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    final sortedNotifications = appNotifications.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    _activeSubscriptionsCache = List<Subscription>.unmodifiable(active);
    _archivedSubscriptionsCache = List<Subscription>.unmodifiable(archived);
    _upcomingSubscriptionsCache =
        List<Subscription>.unmodifiable(active.take(4));
    _sortedTransactionsCache =
        List<WalletTransaction>.unmodifiable(sortedTransactions);
    _sortedAppNotificationsCache =
        List<AppNotification>.unmodifiable(sortedNotifications);
    _categoryNamesCache =
        List<String>.unmodifiable(categories.map((item) => item.name));
    _categoryStatsCache = Map<String, double>.unmodifiable(sortedCategoryStats);
    _monthlyCostCache = monthlyCost;
    _yearlyCostCache = monthlyCost * 12;
    _averageCheckCache = active.isEmpty ? 0 : monthlyCost / active.length;
    _monthsLeftCache = monthlyCost <= 0 ? 0 : walletBalance / monthlyCost;
    _nextPaymentDateCache = active.isEmpty ? null : active.first.nextPaymentDate;
    _unreadNotificationCountCache = appNotifications.fold<int>(
      0,
      (count, item) => item.isRead ? count : count + 1,
    );

    _derivedDataDirty = false;
  }

  @override
  void dispose() {
    _appShellVersion.dispose();
    super.dispose();
  }

  bool isReady = false;
  bool seenOnboarding = false;
  bool isLoggedIn = false;
  String? phone;
  String? displayName;
  String? profileEmail;
  String? profileBirthDate;
  int? _legacyProfileAge;
  String authPasscode = defaultAuthPasscode;
  double walletBalance = 0;

  List<Subscription> subscriptions = [];
  List<WalletTransaction> transactions = [];
  List<AppNotification> appNotifications = [];
  List<PurchasedReward> purchasedRewards = [];
  List<ProfileFriendState> profileFriendStates = [];
  List<MerchantSubscription> merchantSubscriptions = [];
  List<SubscriptionCategory> categories = AppSnapshot.defaultCategories;

  UserSettings settings = UserSettings.defaults;

  String get tariffPlan => settings.tariffPlan;

  bool get canEditProfilePrivacy =>
      settings.tariffPlan == 'pro' ||
      settings.tariffPlan == 'premium' ||
      settings.tariffPlan == 'business';

  Future<void> updateTariffPlan(String plan) async {
    final normalized = plan.trim().toLowerCase();
    final next = settings.copyWith(tariffPlan: normalized);
    if (next.tariffPlan == settings.tariffPlan) return;

    settings = next;
    await addAppNotification(
      title: 'Тариф обновлён',
      body: 'Активный тариф: ${_tariffTitle(settings.tariffPlan)}.',
      type: 'tariff',
      sourceKey: 'tariff_${settings.tariffPlan}_${DateTime.now().millisecondsSinceEpoch}',
    );
    _notifyDataChanged();
    await _save();
  }

  String _tariffTitle(String plan) {
    switch (plan) {
      case 'pro':
        return 'PRO';
      case 'premium':
        return 'Premium';
      case 'business':
        return 'Business';
      case 'basic':
      default:
        return 'Базовый';
    }
  }

  bool _isAutoTopUpRunning = false;

  ThemeMode get themeMode {
    switch (settings.themeMode) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
      default:
        return ThemeMode.system;
    }
  }

  Color get accentColor => Color(settings.accentColorValue);

  Color get backgroundColor => Color(settings.backgroundColorValue);

  int? get profileAge {
    final birthDate = _parseProfileBirthDate(profileBirthDate);
    if (birthDate == null) return _legacyProfileAge;
    return _calculateAge(birthDate);
  }

  DateTime? get profileBirthDateValue => _parseProfileBirthDate(profileBirthDate);

  DateTime? _parseProfileBirthDate(String? value) {
    if (value == null || value.trim().isEmpty) return null;

    return DateTime.tryParse(value);
  }

  int _calculateAge(DateTime birthDate) {
    final now = DateTime.now();
    var age = now.year - birthDate.year;

    final hadBirthdayThisYear = now.month > birthDate.month ||
        (now.month == birthDate.month && now.day >= birthDate.day);

    if (!hadBirthdayThisYear) {
      age--;
    }

    return age;
  }

  Future<void> updateThemeMode(ThemeMode mode) async {
    settings = settings.copyWith(themeMode: mode.name);
    _notifyAppShellAndListeners();
    await _save();
  }

  Future<void> updateAccentColor(Color color) async {
    settings = settings.copyWith(accentColorValue: color.toARGB32());
    _notifyAppShellAndListeners();
    await _save();
  }

  Future<void> resetAccentColor() {
    return updateAccentColor(AppColors.orange);
  }

  Future<void> updateBackgroundColor(Color color) async {
    settings = settings.copyWith(backgroundColorValue: color.toARGB32());
    _notifyAppShellAndListeners();
    await _save();
  }

  Future<void> resetBackgroundColor() {
    return updateBackgroundColor(Color(AppColors.defaultBackgroundColorValue));
  }

  Future<void> updateDisplayName(String value) {
    final normalizedName = value.trim();
    final nextDisplayName = normalizedName.isEmpty ? null : normalizedName;

    if (displayName == nextDisplayName) {
      return Future.value();
    }

    displayName = nextDisplayName;
    _notifyDataChanged();

    unawaited(_persistDisplayName(nextDisplayName));
    return Future.value();
  }

  Future<void> _persistDisplayName(String? nextDisplayName) async {
    try {
      await _storage
          .updateDisplayName(nextDisplayName)
          .timeout(const Duration(seconds: 3));
    } catch (error, stackTrace) {
      debugPrint('Ошибка сохранения имени пользователя: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<void> updateProfileDetails({
    required String displayName,
    required String profileEmail,
    required String? profileBirthDate,
    required String phone,
  }) async {
    final normalizedName = displayName.trim();
    final normalizedEmail = profileEmail.trim();
    final normalizedPhone = phone.trim();

    this.displayName = normalizedName.isEmpty ? null : normalizedName;
    this.profileEmail = normalizedEmail.isEmpty ? null : normalizedEmail;
    this.profileBirthDate = profileBirthDate;
    _legacyProfileAge = null;
    this.phone = normalizedPhone.isEmpty ? null : normalizedPhone;

    _notifyDataChanged();
    await _save();
  }

  Future<bool> changeAuthPasscode({
    required String currentPasscode,
    required String newPasscode,
  }) async {
    final current = _normalizeAuthPasscode(currentPasscode);
    final next = _normalizeAuthPasscode(newPasscode);

    if (current != authPasscode || !_validAuthPasscode(next)) {
      return false;
    }

    if (next == authPasscode) {
      return true;
    }

    authPasscode = next;

    await addAppNotification(
      title: 'Код входа изменён',
      body: 'Новый код входа сохранён для этого устройства.',
      type: 'security',
      sourceKey: 'security_passcode_${DateTime.now().millisecondsSinceEpoch}',
    );

    _notifyDataChanged();
    await _save();

    return true;
  }

  Future<void> updateTwoFactorEnabled(bool enabled) async {
    if (settings.faceIdEnabled == enabled) return;

    settings = settings.copyWith(faceIdEnabled: enabled);

    await addAppNotification(
      title: enabled
          ? 'Двухфакторная защита включена'
          : 'Двухфакторная защита выключена',
      body: enabled
          ? 'Дополнительная защита аккаунта активирована.'
          : 'Дополнительная защита аккаунта отключена.',
      type: 'security',
      sourceKey: 'security_2fa_${DateTime.now().millisecondsSinceEpoch}',
    );

    _notifyDataChanged();
    await _save();
  }

  Future<void> updateBiometricEnabled(bool enabled) async {
    if (settings.biometricEnabled == enabled) return;

    settings = settings.copyWith(biometricEnabled: enabled);

    await addAppNotification(
      title: enabled ? 'Биометрия включена' : 'Биометрия выключена',
      body: enabled
          ? 'Вход по Face ID или отпечатку активирован.'
          : 'Вход по биометрии отключён.',
      type: 'security',
      sourceKey: 'security_biometric_${DateTime.now().millisecondsSinceEpoch}',
    );

    _notifyDataChanged();
    await _save();
  }

  String exportProfileDataJson() {
    final data = <String, Object?>{
      'profile': {
        'displayName': displayName,
        'email': profileEmail,
        'phone': phone,
        'birthDate': profileBirthDate,
        'age': profileAge,
      },
      'privacy': {
        'subscriptionsVisibility': settings.profileSubscriptionsVisibility,
        'achievementsVisibility': settings.profileAchievementsVisibility,
        'pointsVisibility': settings.profilePointsVisibility,
        'challengeVisibility': settings.profileChallengeVisibility,
        'showPoints': settings.profileShowPoints,
        'showChallenge': settings.profileShowChallenge,
      },
      'stats': {
        'activeSubscriptions': activeSubscriptions.length,
        'archivedSubscriptions': archivedSubscriptions.length,
        'transactions': transactions.length,
        'purchasedRewards': purchasedRewards.length,
        'friends': profileFriendStates
            .where((item) => item.relation == 'friend' && !item.isHidden)
            .length,
        'followers': profileFriendStates
            .where((item) => item.relation == 'follower' && !item.isHidden)
            .length,
      },
      'subscriptions': subscriptions.map((item) => item.toJson()).toList(),
      'transactions': transactions.take(100).map((item) => item.toJson()).toList(),
      'purchasedRewards':
          purchasedRewards.map((item) => item.toJson()).toList(),
      'friendStates':
          profileFriendStates.map((item) => item.toJson()).toList(),
      'notifications':
          appNotifications.take(100).map((item) => item.toJson()).toList(),
      'exportedAt': DateTime.now().toIso8601String(),
    };

    const encoder = JsonEncoder.withIndent('  ');
    return encoder.convert(data);
  }

  String _normalizeAuthPasscode(String value) {
    return value.replaceAll(RegExp(r'\D'), '');
  }

  bool _validAuthPasscode(String value) {
    return RegExp(r'^\d{6}$').hasMatch(value);
  }


  Future<void> load() async {
    var loadedSuccessfully = false;

    try {
      final snapshot = await _storage.load();

      seenOnboarding = snapshot.seenOnboarding;
      isLoggedIn = snapshot.isLoggedIn;
      phone = snapshot.phone;
      displayName = snapshot.displayName;
      profileEmail = snapshot.profileEmail;
      profileBirthDate = snapshot.profileBirthDate;
      _legacyProfileAge = snapshot.profileBirthDate == null ? snapshot.profileAge : null;
      authPasscode = _validAuthPasscode(snapshot.authPasscode)
          ? snapshot.authPasscode
          : defaultAuthPasscode;
      walletBalance = snapshot.walletBalance;
      subscriptions = snapshot.subscriptions;
      transactions = snapshot.transactions.take(100).toList();
      appNotifications = snapshot.appNotifications.take(100).toList();
      purchasedRewards = snapshot.purchasedRewards;
      profileFriendStates = snapshot.profileFriendStates;
      merchantSubscriptions = snapshot.merchantSubscriptions;
      categories = AppSnapshot.normalizedCategories(snapshot.categories);
      settings = snapshot.settings;

      _markDerivedDataDirty();

      final autoTopUpApplied = _applyAutoTopUpIfNeeded(addTransaction: true);
      if (autoTopUpApplied) {
        _markDerivedDataDirty();
        unawaited(_save());
      }

      loadedSuccessfully = true;
    } catch (error, stackTrace) {
      debugPrint('Ошибка загрузки приложения: $error');
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      isReady = true;
      _notifyAppShellAndListeners();
    }

    if (loadedSuccessfully) {
      unawaited(_runStartupBackgroundTasks());
    }
  }

  Future<void> _runStartupBackgroundTasks() async {
    try {
      await rescheduleNotifications();
    } catch (error, stackTrace) {
      debugPrint('Ошибка фонового обновления уведомлений: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  AppSnapshot get _snapshot => AppSnapshot(
        seenOnboarding: seenOnboarding,
        isLoggedIn: isLoggedIn,
        phone: phone,
        displayName: displayName,
        profileEmail: profileEmail,
        profileBirthDate: profileBirthDate,
        profileAge: null,
        authPasscode: authPasscode,
        walletBalance: walletBalance,
        subscriptions: List<Subscription>.of(subscriptions),
        transactions: List<WalletTransaction>.of(transactions.take(100)),
        appNotifications: List<AppNotification>.of(appNotifications.take(100)),
        purchasedRewards: List<PurchasedReward>.of(purchasedRewards),
        profileFriendStates: List<ProfileFriendState>.of(profileFriendStates),
        merchantSubscriptions:
            List<MerchantSubscription>.of(merchantSubscriptions),
        categories: List<SubscriptionCategory>.of(categories),
        settings: settings,
      );

  Future<void> _save() {
    transactions = transactions.take(100).toList();
    appNotifications = appNotifications.take(100).toList();
    _markDerivedDataDirty();

    final snapshot = _snapshot;

    _saveQueue = _saveQueue.then((_) => _persistSnapshot(snapshot));
    return _saveQueue;
  }

  Future<void> _persistSnapshot(AppSnapshot snapshot) async {
    try {
      await _storage.save(snapshot);
    } catch (error, stackTrace) {
      debugPrint('Ошибка сохранения данных приложения: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<void> _waitForPendingSave() async {
    await _saveQueue;
  }

  void _prependTransaction(WalletTransaction transaction) {
    transactions = [transaction, ...transactions.take(99)];
  }

  String _id() => DateTime.now().microsecondsSinceEpoch.toString();

  Future<void> completeOnboarding() async {
    seenOnboarding = true;
    _notifyAppShellAndListeners();
    await _save();
  }

  Future<bool> login(
    String enteredPhone,
    String code, {
    String? displayName,
  }) async {
    if (_normalizeAuthPasscode(code) != authPasscode) return false;

    final normalizedName = displayName?.trim();

    phone = enteredPhone.trim();
    this.displayName = normalizedName == null || normalizedName.isEmpty
        ? null
        : normalizedName;
    isLoggedIn = true;
    seenOnboarding = true;

    if (subscriptions.isEmpty) {
      _generateDemoData();
    }

    checkAutoTopUpOnStart();

    _notifyAppShellAndListeners();
    await _save();
    await rescheduleNotifications();

    return true;
  }

  Future<void> loginWithSocial(String provider) async {
    final normalizedProvider = provider.trim().isEmpty ? 'Соцсеть' : provider.trim();

    phone = 'Вход через $normalizedProvider';
    displayName ??= 'Пользователь';
    isLoggedIn = true;
    seenOnboarding = true;

    if (subscriptions.isEmpty) {
      _generateDemoData();
    }

    checkAutoTopUpOnStart();

    _notifyAppShellAndListeners();
    await _save();
    await rescheduleNotifications();
  }

  Future<void> logout() async {
    await _waitForPendingSave();
    await _storage.clear();

    seenOnboarding = true;
    isLoggedIn = false;
    phone = null;
    displayName = null;
    profileEmail = null;
    profileBirthDate = null;
    _legacyProfileAge = null;
    authPasscode = defaultAuthPasscode;
    walletBalance = 0;
    subscriptions = [];
    transactions = [];
    appNotifications = [];
    purchasedRewards = [];
    profileFriendStates = [];
    merchantSubscriptions = [];
    categories = AppSnapshot.defaultCategories;
    settings = UserSettings.defaults;

    await NotificationService.cancelSubscriptionReminders();

    _notifyAppShellAndListeners();
    await _save();
  }

  void _generateDemoData() {
    final now = DateTime.now();

    walletBalance = 7200;
    categories = AppSnapshot.defaultCategories;

    subscriptions = [
      Subscription(
        id: '${_id()}1',
        title: 'Netflix',
        description: 'Семейный аккаунт для фильмов и сериалов',
        category: 'Развлечения',
        price: 799,
        period: 'monthly',
        nextPaymentDate: now.add(const Duration(days: 2)),
        isActive: true,
        colorValue: AppColors.danger.toARGB32(),
      ),
      Subscription(
        id: '${_id()}2',
        title: 'Spotify',
        description: 'Музыка без рекламы',
        category: 'Музыка',
        price: 299,
        period: 'monthly',
        nextPaymentDate: now.add(const Duration(days: 5)),
        isActive: true,
        colorValue: AppColors.green.toARGB32(),
      ),
      Subscription(
        id: '${_id()}3',
        title: 'YouTube Premium',
        description: 'Видео без рекламы и фоновое воспроизведение',
        category: 'Развлечения',
        price: 399,
        period: 'monthly',
        nextPaymentDate: now.add(const Duration(days: 9)),
        isActive: true,
        colorValue: AppColors.orange.toARGB32(),
      ),
      Subscription(
        id: '${_id()}4',
        title: 'iCloud+',
        description: 'Облачное хранилище',
        category: 'Сервисы',
        price: 149,
        period: 'monthly',
        nextPaymentDate: now.add(const Duration(days: 14)),
        isActive: true,
        colorValue: AppColors.blue.toARGB32(),
      ),
      Subscription(
        id: '${_id()}5',
        title: 'ChatGPT Plus',
        description: 'AI-помощник для работы и учёбы',
        category: 'Работа',
        price: 1990,
        period: 'monthly',
        nextPaymentDate: now.add(const Duration(days: 19)),
        isActive: true,
        colorValue: AppColors.purple.toARGB32(),
      ),
      Subscription(
        id: '${_id()}6',
        title: 'Old Fitness',
        description: 'Архивная подписка',
        category: 'Здоровье',
        price: 1200,
        period: 'monthly',
        nextPaymentDate: now.subtract(const Duration(days: 20)),
        isActive: false,
        colorValue: AppColors.pink.toARGB32(),
      ),
    ];

    transactions = [
      WalletTransaction(
        id: '${_id()}t1',
        title: 'Начальный баланс',
        amount: 7200,
        date: now.subtract(const Duration(days: 1)),
        type: 'topup',
      ),
    ];

    merchantSubscriptions = [
      MerchantSubscription(
        id: '${_id()}m1',
        title: 'Мой мини-курс',
        description: 'Демо-подписка автора',
        price: 499,
        period: 'monthly',
        subscribers: 7,
        earned: 3493,
      ),
    ];
  }

  List<Subscription> get activeSubscriptions {
    _refreshDerivedDataIfNeeded();
    return _activeSubscriptionsCache;
  }

  List<Subscription> get archivedSubscriptions {
    _refreshDerivedDataIfNeeded();
    return _archivedSubscriptionsCache;
  }

  double get monthlyCost {
    _refreshDerivedDataIfNeeded();
    return _monthlyCostCache;
  }

  double get yearlyCost {
    _refreshDerivedDataIfNeeded();
    return _yearlyCostCache;
  }

  double get averageCheck {
    _refreshDerivedDataIfNeeded();
    return _averageCheckCache;
  }

  double get monthsLeft {
    _refreshDerivedDataIfNeeded();
    return _monthsLeftCache;
  }

  DateTime? get nextPaymentDate {
    _refreshDerivedDataIfNeeded();
    return _nextPaymentDateCache;
  }

  List<Subscription> get upcomingSubscriptions {
    _refreshDerivedDataIfNeeded();
    return _upcomingSubscriptionsCache;
  }

  Map<String, double> get categoryStats {
    _refreshDerivedDataIfNeeded();
    return _categoryStatsCache;
  }

  List<WalletTransaction> get sortedTransactions {
    _refreshDerivedDataIfNeeded();
    return _sortedTransactionsCache;
  }

  List<AppNotification> get sortedAppNotifications {
    _refreshDerivedDataIfNeeded();
    return _sortedAppNotificationsCache;
  }

  int get unreadNotificationCount {
    _refreshDerivedDataIfNeeded();
    return _unreadNotificationCountCache;
  }

  int get profileRewardSpentPoints {
    return purchasedRewards.fold<int>(
      0,
      (sum, item) => sum + item.pointsCost,
    );
  }

  int purchasedRewardCount(String rewardId) {
    return purchasedRewards.where((item) => item.rewardId == rewardId).length;
  }


  ProfileFriendState? profileFriendStateFor(String friendKey) {
    final normalized = friendKey.trim().toLowerCase();
    if (normalized.isEmpty) return null;

    for (final item in profileFriendStates) {
      if (item.friendKey.trim().toLowerCase() == normalized) return item;
    }

    return null;
  }

  Future<void> updateProfileFriendState({
    required String friendKey,
    required String relation,
    bool? isHidden,
    String? notificationTitle,
    String? notificationBody,
  }) async {
    final normalizedKey = friendKey.trim();
    if (normalizedKey.isEmpty) return;

    final existing = profileFriendStateFor(normalizedKey);
    final nextState = existing == null
        ? ProfileFriendState(
            friendKey: normalizedKey,
            relation: relation,
            isHidden: isHidden ?? false,
            updatedAt: DateTime.now(),
          )
        : existing.copyWith(
            relation: relation,
            isHidden: isHidden ?? existing.isHidden,
            updatedAt: DateTime.now(),
          );

    final nextStates = <ProfileFriendState>[
      nextState,
      ...profileFriendStates.where(
        (item) => item.friendKey.trim().toLowerCase() !=
            normalizedKey.toLowerCase(),
      ),
    ];

    profileFriendStates = nextStates;

    if (notificationTitle != null && notificationBody != null) {
      appNotifications = [
        AppNotification(
          id: _id(),
          title: notificationTitle,
          body: notificationBody,
          createdAt: DateTime.now(),
          isRead: false,
          type: 'friend',
          sourceKey: 'friend_${normalizedKey}_${DateTime.now().millisecondsSinceEpoch}',
        ),
        ...appNotifications.take(99),
      ];
    }

    _notifyDataChanged();
    await _save();
  }

  Future<RewardPurchaseResult> purchaseProfileReward({
    required String rewardId,
    required String title,
    required int pointsCost,
    required int availablePoints,
    required String activationCode,
  }) async {
    if (availablePoints < pointsCost) {
      return RewardPurchaseResult.notEnoughPoints(
        missingPoints: pointsCost - availablePoints,
      );
    }

    final reward = PurchasedReward(
      id: _id(),
      rewardId: rewardId,
      title: title,
      pointsCost: pointsCost,
      activationCode: activationCode,
      purchasedAt: DateTime.now(),
    );

    purchasedRewards = [reward, ...purchasedRewards];
    appNotifications = [
      AppNotification(
        id: _id(),
        title: 'Награда куплена',
        body: '$title за $pointsCost баллов',
        createdAt: DateTime.now(),
        isRead: false,
        type: 'reward',
        sourceKey: 'reward_${reward.id}',
      ),
      ...appNotifications.take(99),
    ];

    _notifyDataChanged();
    await _save();

    return RewardPurchaseResult.success(reward: reward);
  }

  Future<void> addAppNotification({
    required String title,
    required String body,
    String type = 'general',
    String? sourceKey,
  }) async {
    if (sourceKey != null &&
        appNotifications.any((item) => item.sourceKey == sourceKey)) {
      return;
    }

    appNotifications = [
      AppNotification(
        id: _id(),
        title: title,
        body: body,
        createdAt: DateTime.now(),
        isRead: false,
        type: type,
        sourceKey: sourceKey,
      ),
      ...appNotifications.take(99),
    ];

    _notifyDataChanged();
    await _save();
  }

  Future<void> markAllNotificationsRead() async {
    if (appNotifications.isEmpty) return;

    appNotifications = appNotifications
        .map((item) => item.isRead ? item : item.copyWith(isRead: true))
        .toList();

    _notifyDataChanged();
    await _save();
  }

  Future<void> clearAppNotifications() async {
    if (appNotifications.isEmpty) return;

    appNotifications = [];

    _notifyDataChanged();
    await _save();
  }

  Future<void> syncDueAppNotifications() async {
    if (!isLoggedIn) return;

    final enabledDays = <int>[];
    if (settings.notify7Days) enabledDays.add(7);
    if (settings.notify3Days) enabledDays.add(3);
    if (settings.notify1Day) enabledDays.add(1);
    if (enabledDays.isEmpty) return;

    final existingSourceKeys = appNotifications
        .map((item) => item.sourceKey)
        .whereType<String>()
        .toSet();

    final newNotifications = <AppNotification>[];
    final now = DateTime.now();

    for (final sub in activeSubscriptions) {
      final days = daysUntil(sub.nextPaymentDate);
      if (!enabledDays.contains(days)) continue;

      final dateKey = DateTime(
        sub.nextPaymentDate.year,
        sub.nextPaymentDate.month,
        sub.nextPaymentDate.day,
      ).toIso8601String();

      final sourceKey = 'subscription_${sub.id}_${days}_$dateKey';
      if (!existingSourceKeys.add(sourceKey)) continue;

      newNotifications.add(
        AppNotification(
          id: _id(),
          title: _reminderTitle(sub, days),
          body: 'Списание ${formatDate(sub.nextPaymentDate)} на ${rub(sub.price)}',
          createdAt: now,
          isRead: false,
          type: 'subscription',
          sourceKey: sourceKey,
        ),
      );
    }

    if (newNotifications.isEmpty) return;

    appNotifications = [
      ...newNotifications,
      ...appNotifications,
    ].take(100).toList();

    _notifyDataChanged();
    await _save();
  }

  String _reminderTitle(Subscription subscription, int daysBefore) {
    if (daysBefore == 1) {
      return 'Завтра спишется ${subscription.title}';
    }

    return '${subscription.title}: списание через $daysBefore дн.';
  }

  List<WalletTransaction> historyForPeriod(String period) {
    final now = DateTime.now();
    late DateTime from;

    switch (period) {
      case 'quarter':
        from = addMonthsClamped(now, -3);
        break;
      case 'year':
        from = addMonthsClamped(now, -12);
        break;
      case 'month':
      default:
        from = addMonthsClamped(now, -1);
        break;
    }

    return sortedTransactions.where((item) {
      final isSubscriptionPayment =
          item.type == 'subscription_paid' || item.type == 'payment';
      return isSubscriptionPayment && item.date.isAfter(from);
    }).toList();
  }

  double historyTotal(String period) {
    return historyForPeriod(period)
        .fold<double>(0, (sum, item) => sum + item.amount.abs());
  }

  List<String> get categoryNames {
    _refreshDerivedDataIfNeeded();
    return _categoryNamesCache;
  }

  SubscriptionCategory? categoryById(String id) {
    for (final category in categories) {
      if (category.id == id) return category;
    }

    return null;
  }

  bool saveCategory({
    String? categoryId,
    required String name,
    required Set<String> subscriptionIds,
  }) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return false;

    final currentCategory = categoryId == null ? null : categoryById(categoryId);
    final originalName = currentCategory?.name;

    final duplicate = categories.any((category) {
      if (category.id == categoryId) return false;
      return category.name.toLowerCase() == trimmed.toLowerCase();
    });

    if (duplicate) return false;

    final colorValue = _colorForCategory(trimmed);

    if (currentCategory == null) {
      categories = [
        ...categories,
        SubscriptionCategory(
          id: _id(),
          name: trimmed,
          colorValue: colorValue,
        ),
      ];
    } else {
      categories = categories.map((category) {
        if (category.id != currentCategory.id) return category;

        return category.copyWith(
          name: trimmed,
          colorValue: colorValue,
        );
      }).toList();
    }

    final fallbackCategory = _fallbackCategoryName(exceptName: originalName);

    subscriptions = subscriptions.map((subscription) {
      final selected = subscriptionIds.contains(subscription.id);
      final wasInCategory =
          originalName != null && subscription.category == originalName;

      if (selected) {
        return subscription.copyWith(
          category: trimmed,
          colorValue: colorValue,
        );
      }

      if (wasInCategory) {
        return subscription.copyWith(
          category: fallbackCategory,
          colorValue: _colorForCategory(fallbackCategory),
        );
      }

      return subscription;
    }).toList();

    _notifyDataChanged();
    unawaited(_save());

    return true;
  }

  bool deleteCategory(String categoryId) {
    final category = categoryById(categoryId);
    if (category == null || category.name == 'Другое') return false;

    final fallbackCategory = _fallbackCategoryName(exceptName: category.name);

    categories = categories.where((item) => item.id != category.id).toList();
    _ensureCategoryExists(fallbackCategory);

    subscriptions = subscriptions.map((subscription) {
      if (subscription.category != category.name) return subscription;

      return subscription.copyWith(
        category: fallbackCategory,
        colorValue: _colorForCategory(fallbackCategory),
      );
    }).toList();

    _notifyDataChanged();
    unawaited(_save());

    return true;
  }

  void _ensureCategoryExists(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;

    final exists = categories.any(
      (category) => category.name.toLowerCase() == trimmed.toLowerCase(),
    );

    if (exists) return;

    categories = [
      ...categories,
      SubscriptionCategory(
        id: _id(),
        name: trimmed,
        colorValue: _colorForCategory(trimmed),
      ),
    ];
  }

  String _fallbackCategoryName({String? exceptName}) {
    final other = categories.where((item) => item.name != exceptName).toList();

    final hasOther = other.any((item) => item.name == 'Другое');

    if (hasOther) return 'Другое';

    const fallback = 'Другое';

    categories = [
      ...categories,
      SubscriptionCategory(
        id: 'other_${_id()}',
        name: fallback,
        colorValue: _colorForCategory(fallback),
      ),
    ];

    return fallback;
  }

  Future<void> addSubscription({
    required String title,
    required String description,
    required String category,
    required double price,
    required String period,
    required DateTime nextPaymentDate,
  }) async {
    final safeCategory = category.trim().isEmpty ? 'Другое' : category.trim();

    _ensureCategoryExists(safeCategory);

    subscriptions = [
      ...subscriptions,
      Subscription(
        id: _id(),
        title: title,
        description: description,
        category: safeCategory,
        price: price,
        period: period,
        nextPaymentDate: nextPaymentDate,
        isActive: true,
        colorValue: _colorForCategory(safeCategory),
      ),
    ];

    _notifyDataChanged();
    await _save();
    await rescheduleNotifications();
  }

  Future<void> updateSubscription(Subscription updated) async {
    final safeCategory =
        updated.category.trim().isEmpty ? 'Другое' : updated.category.trim();

    _ensureCategoryExists(safeCategory);

    final normalized = updated.copyWith(
      category: safeCategory,
      colorValue: _colorForCategory(safeCategory),
    );

    subscriptions = subscriptions
        .map((item) => item.id == normalized.id ? normalized : item)
        .toList();

    _notifyDataChanged();
    await _save();
    await rescheduleNotifications();
  }

  Future<void> archiveSubscription(String id) async {
    subscriptions = subscriptions
        .map((item) => item.id == id ? item.copyWith(isActive: false) : item)
        .toList();

    _notifyDataChanged();
    await _save();
    await rescheduleNotifications();
  }

  Future<void> restoreSubscription(String id) async {
    subscriptions = subscriptions
        .map((item) => item.id == id ? item.copyWith(isActive: true) : item)
        .toList();

    _notifyDataChanged();
    await _save();
    await rescheduleNotifications();
  }

  Future<void> deleteSubscription(String id) async {
    subscriptions = subscriptions.where((item) => item.id != id).toList();
    transactions = transactions.where((item) => item.subscriptionId != id).toList();

    _notifyDataChanged();
    await _save();
    await rescheduleNotifications();
  }

  Future<PaidSubscriptionAction?> markAsPaid(String id) async {
    final index = subscriptions.indexWhere((item) => item.id == id);
    if (index == -1) return null;

    final item = subscriptions[index];
    final previousPaymentDate = item.nextPaymentDate;
    final nextPaymentDate = addPeriod(item.nextPaymentDate, item.period);
    final transactionId = _id();
    final previousWalletBalance = walletBalance;

    _prependTransaction(
      WalletTransaction(
        id: transactionId,
        title: '${item.title} оплачено',
        amount: -item.price,
        date: DateTime.now(),
        type: 'subscription_paid',
        subscriptionId: item.id,
      ),
    );

    walletBalance -= item.price;

    final updated = List<Subscription>.of(subscriptions);
    updated[index] = item.copyWith(nextPaymentDate: nextPaymentDate);
    subscriptions = updated;

    _notifyDataChanged();
    await _save();
    await rescheduleNotifications();

    return PaidSubscriptionAction(
      subscriptionId: item.id,
      previousPaymentDate: previousPaymentDate,
      nextPaymentDate: nextPaymentDate,
      transactionId: transactionId,
      previousWalletBalance: previousWalletBalance,
    );
  }

  Future<void> undoMarkedPayment(PaidSubscriptionAction action) async {
    subscriptions = subscriptions.map((item) {
      if (item.id != action.subscriptionId) return item;
      return item.copyWith(nextPaymentDate: action.previousPaymentDate);
    }).toList();

    transactions = transactions
        .where((item) => item.id != action.transactionId)
        .toList();

    walletBalance = action.previousWalletBalance;

    _notifyDataChanged();
    await _save();
    await rescheduleNotifications();
  }

  Future<void> topUpWallet(double amount) async {
    if (amount <= 0) return;

    walletBalance += amount;

    _prependTransaction(
      WalletTransaction(
        id: _id(),
        title: 'Пополнение кошелька',
        amount: amount,
        date: DateTime.now(),
        type: 'topup',
      ),
    );

    _notifyDataChanged();
    await _save();
  }

  Future<void> updateAutoTopUp({
    required bool enabled,
    required double threshold,
    required double amount,
  }) async {
    final safeThreshold = threshold.isFinite && threshold > 0 ? threshold : 1000.0;
    final safeAmount = amount.isFinite && amount > 0 ? amount : 3000.0;

    settings = settings.copyWith(
      autoTopUpEnabled: enabled,
      autoTopUpThreshold: safeThreshold,
      autoTopUpAmount: safeAmount,
    );

    _applyAutoTopUpIfNeeded(addTransaction: true);

    _notifyDataChanged();
    await _save();
  }

  void checkAutoTopUpOnStart({bool addTransaction = false}) {
    final applied = _applyAutoTopUpIfNeeded(addTransaction: addTransaction);
    if (applied) {
      _markDerivedDataDirty();
    }
  }

  bool _applyAutoTopUpIfNeeded({required bool addTransaction}) {
    if (_isAutoTopUpRunning) return false;
    if (!settings.autoTopUpEnabled) return false;
    if (!walletBalance.isFinite) return false;

    if (!settings.autoTopUpThreshold.isFinite ||
        settings.autoTopUpThreshold <= 0) {
      return false;
    }

    if (!settings.autoTopUpAmount.isFinite || settings.autoTopUpAmount <= 0) {
      return false;
    }

    if (walletBalance >= settings.autoTopUpThreshold) return false;

    _isAutoTopUpRunning = true;

    try {
      final topUpAmount = settings.autoTopUpAmount;

      walletBalance += topUpAmount;

      if (addTransaction) {
        _prependTransaction(
          WalletTransaction(
            id: _id(),
            title: 'Автопополнение',
            amount: topUpAmount,
            date: DateTime.now(),
            type: 'autotopup',
          ),
        );
      } else {
        transactions = transactions.take(100).toList();
      }

      return true;
    } finally {
      _isAutoTopUpRunning = false;
    }
  }

  Future<void> updateSettings(UserSettings updated) async {
    settings = updated;

    NotificationService.setTimezone(settings.timezone);

    _notifyDataChanged();
    await _save();
    await rescheduleNotifications();
  }

  Future<bool> enableNotificationsAndReschedule() async {
    final granted = await NotificationService.requestPermissions();

    if (granted) {
      await rescheduleNotifications();
    }

    return granted;
  }

  Future<void> showTestNotification() async {
    await NotificationService.showTestNotification();
    await addAppNotification(
      title: 'Уведомления работают',
      body: 'Теперь приложение сможет напоминать о списаниях подписок.',
      type: 'test',
    );
  }

  Future<int> pendingNotificationCount() async {
    return NotificationService.pendingSubscriptionReminderCount();
  }

  Future<int> rescheduleNotifications() async {
    if (!isLoggedIn) {
      await NotificationService.cancelSubscriptionReminders();
      return 0;
    }

    final count = await NotificationService.scheduleSubscriptionReminders(
      subscriptions: subscriptions,
      settings: settings,
    );

    await syncDueAppNotifications();

    return count;
  }

  Future<void> addMerchantSubscription({
    required String title,
    required String description,
    required double price,
    required String period,
  }) async {
    merchantSubscriptions = [
      ...merchantSubscriptions,
      MerchantSubscription(
        id: _id(),
        title: title,
        description: description,
        price: price,
        period: period,
        subscribers: 0,
        earned: 0,
      ),
    ];

    _notifyDataChanged();
    await _save();
  }

  Future<bool> withdrawMerchantMoney(String id) async {
    final index = merchantSubscriptions.indexWhere((item) => item.id == id);
    if (index == -1) return false;

    final item = merchantSubscriptions[index];
    if (item.earned < 100) return false;

    _prependTransaction(
      WalletTransaction(
        id: _id(),
        title: 'Вывод: ${item.title}',
        amount: item.earned,
        date: DateTime.now(),
        type: 'withdraw',
      ),
    );

    walletBalance += item.earned;
    final updatedMerchant = List<MerchantSubscription>.of(merchantSubscriptions);
    updatedMerchant[index] = item.copyWith(earned: 0);
    merchantSubscriptions = updatedMerchant;

    _notifyDataChanged();
    await _save();

    return true;
  }

  String exportCsv() {
    final rows = <String>[
      'id,title,category,price,period,next_payment_date,is_active',
      ...subscriptions.map(
        (item) => [
          item.id,
          _csv(item.title),
          _csv(item.category),
          item.price.toStringAsFixed(2),
          item.period,
          item.nextPaymentDate.toIso8601String(),
          item.isActive.toString(),
        ].join(','),
      ),
    ];

    return rows.join('\n');
  }

  List<String> notificationPreview() {
    final enabledDays = <int>[];

    if (settings.notify7Days) enabledDays.add(7);
    if (settings.notify3Days) enabledDays.add(3);
    if (settings.notify1Day) enabledDays.add(1);

    final result = <String>[];

    for (final sub in activeSubscriptions) {
      final days = daysUntil(sub.nextPaymentDate);

      if (enabledDays.contains(days)) {
        result.add(
          '${sub.title}: списание ${formatDate(sub.nextPaymentDate)} на ${rub(sub.price)}',
        );
      }
    }

    return result;
  }

  String _csv(String value) {
    return '"${value.replaceAll('"', '""')}"';
  }

  int _colorForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'развлечения':
        return AppColors.danger.toARGB32();
      case 'музыка':
        return AppColors.green.toARGB32();
      case 'работа':
        return AppColors.purple.toARGB32();
      case 'здоровье':
        return AppColors.pink.toARGB32();
      case 'сервисы':
        return AppColors.blue.toARGB32();
      default:
        return AppColors.primary.toARGB32();
    }
  }
}