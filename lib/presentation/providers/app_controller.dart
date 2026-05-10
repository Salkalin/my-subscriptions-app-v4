import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/dates.dart';
import '../../core/utils/money.dart';
import '../../data/local/local_storage_service.dart';
import '../../data/local/notification_service.dart';
import '../../data/models/app_models.dart';

class AppController extends ChangeNotifier {
  AppController(this._storage);

  final LocalStorageService _storage;
  final ValueNotifier<int> _appShellVersion = ValueNotifier<int>(0);

  Listenable get appShellListenable => _appShellVersion;

  void _notifyAppShell() {
    _appShellVersion.value++;
  }

  void _notifyAppShellAndListeners() {
    _notifyAppShell();
    notifyListeners();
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
  double walletBalance = 0;

  List<Subscription> subscriptions = [];
  List<WalletTransaction> transactions = [];
  List<AppNotification> appNotifications = [];
  List<MerchantSubscription> merchantSubscriptions = [];
  List<SubscriptionCategory> categories = AppSnapshot.defaultCategories;

  UserSettings settings = UserSettings.defaults;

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
    notifyListeners();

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

  Future<void> load() async {
    final snapshot = await _storage.load();

    seenOnboarding = snapshot.seenOnboarding;
    isLoggedIn = snapshot.isLoggedIn;
    phone = snapshot.phone;
    displayName = snapshot.displayName;
    walletBalance = snapshot.walletBalance;
    subscriptions = snapshot.subscriptions;
    transactions = snapshot.transactions.take(100).toList();
    appNotifications = snapshot.appNotifications.take(100).toList();
    merchantSubscriptions = snapshot.merchantSubscriptions;
    categories = AppSnapshot.normalizedCategories(snapshot.categories);
    settings = snapshot.settings;

    final balanceBeforeAutoTopUp = walletBalance;
    checkAutoTopUpOnStart(addTransaction: true);

    if (walletBalance != balanceBeforeAutoTopUp) {
      await _save();
    }

    await rescheduleNotifications();
    await syncDueAppNotifications();

    isReady = true;
    _notifyAppShellAndListeners();
  }

  AppSnapshot get _snapshot => AppSnapshot(
        seenOnboarding: seenOnboarding,
        isLoggedIn: isLoggedIn,
        phone: phone,
        displayName: displayName,
        walletBalance: walletBalance,
        subscriptions: subscriptions,
        transactions: transactions.take(100).toList(),
        appNotifications: appNotifications.take(100).toList(),
        merchantSubscriptions: merchantSubscriptions,
        categories: categories,
        settings: settings,
      );

  Future<void> _save() async {
    try {
      transactions = transactions.take(100).toList();
      appNotifications = appNotifications.take(100).toList();
      await _storage.save(_snapshot);
    } catch (error, stackTrace) {
      debugPrint('Ошибка сохранения данных приложения: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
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
    if (code.trim() != '123456') return false;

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

  Future<void> logout() async {
    await _storage.clear();

    seenOnboarding = true;
    isLoggedIn = false;
    phone = null;
    displayName = null;
    walletBalance = 0;
    subscriptions = [];
    transactions = [];
    appNotifications = [];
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

  List<Subscription> get activeSubscriptions => subscriptions
      .where((item) => item.isActive)
      .toList()
    ..sort((a, b) => a.nextPaymentDate.compareTo(b.nextPaymentDate));

  List<Subscription> get archivedSubscriptions => subscriptions
      .where((item) => !item.isActive)
      .toList()
    ..sort((a, b) => a.title.compareTo(b.title));

  double get monthlyCost => activeSubscriptions.fold<double>(
        0,
        (sum, item) => sum + monthlyEquivalent(item.price, item.period),
      );

  double get yearlyCost => monthlyCost * 12;

  double get averageCheck {
    final active = activeSubscriptions;
    if (active.isEmpty) return 0;
    return monthlyCost / active.length;
  }

  double get monthsLeft {
    if (monthlyCost <= 0) return 0;
    return walletBalance / monthlyCost;
  }

  DateTime? get nextPaymentDate {
    if (activeSubscriptions.isEmpty) return null;
    return activeSubscriptions.first.nextPaymentDate;
  }

  List<Subscription> get upcomingSubscriptions {
    return activeSubscriptions.take(4).toList();
  }

  Map<String, double> get categoryStats {
    final result = <String, double>{};

    for (final item in activeSubscriptions) {
      result[item.category] =
          (result[item.category] ?? 0) + monthlyEquivalent(item.price, item.period);
    }

    return Map.fromEntries(
      result.entries.toList()..sort((a, b) => b.value.compareTo(a.value)),
    );
  }

  List<WalletTransaction> get sortedTransactions => transactions.toList()
    ..sort((a, b) => b.date.compareTo(a.date));

  List<AppNotification> get sortedAppNotifications => appNotifications.toList()
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  int get unreadNotificationCount {
    return appNotifications.where((item) => !item.isRead).length;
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

    notifyListeners();
    await _save();
  }

  Future<void> markAllNotificationsRead() async {
    if (appNotifications.isEmpty) return;

    appNotifications = appNotifications
        .map((item) => item.isRead ? item : item.copyWith(isRead: true))
        .toList();

    notifyListeners();
    await _save();
  }

  Future<void> clearAppNotifications() async {
    if (appNotifications.isEmpty) return;

    appNotifications = [];

    notifyListeners();
    await _save();
  }

  Future<void> syncDueAppNotifications() async {
    if (!isLoggedIn) return;

    final enabledDays = <int>[];
    if (settings.notify7Days) enabledDays.add(7);
    if (settings.notify3Days) enabledDays.add(3);
    if (settings.notify1Day) enabledDays.add(1);

    for (final sub in activeSubscriptions) {
      final days = daysUntil(sub.nextPaymentDate);
      if (!enabledDays.contains(days)) continue;

      final dateKey = DateTime(
        sub.nextPaymentDate.year,
        sub.nextPaymentDate.month,
        sub.nextPaymentDate.day,
      ).toIso8601String();

      await addAppNotification(
        title: _reminderTitle(sub, days),
        body: 'Списание ${formatDate(sub.nextPaymentDate)} на ${rub(sub.price)}',
        type: 'subscription',
        sourceKey: 'subscription_${sub.id}_${days}_$dateKey',
      );
    }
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
        from = DateTime(now.year, now.month - 3, now.day);
        break;
      case 'year':
        from = DateTime(now.year - 1, now.month, now.day);
        break;
      case 'month':
      default:
        from = DateTime(now.year, now.month - 1, now.day);
        break;
    }

    return sortedTransactions.where((item) => item.date.isAfter(from)).toList();
  }

  double historyTotal(String period) {
    return historyForPeriod(period)
        .where((item) => item.amount < 0)
        .fold<double>(0, (sum, item) => sum + item.amount.abs());
  }

  List<String> get categoryNames {
    return categories.map((item) => item.name).toList();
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

    notifyListeners();
    _save();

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

    notifyListeners();
    _save();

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

    notifyListeners();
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

    notifyListeners();
    await _save();
    await rescheduleNotifications();
  }

  Future<void> archiveSubscription(String id) async {
    subscriptions = subscriptions
        .map((item) => item.id == id ? item.copyWith(isActive: false) : item)
        .toList();

    notifyListeners();
    await _save();
    await rescheduleNotifications();
  }

  Future<void> restoreSubscription(String id) async {
    subscriptions = subscriptions
        .map((item) => item.id == id ? item.copyWith(isActive: true) : item)
        .toList();

    notifyListeners();
    await _save();
    await rescheduleNotifications();
  }

  Future<void> deleteSubscription(String id) async {
    subscriptions = subscriptions.where((item) => item.id != id).toList();
    transactions = transactions.where((item) => item.subscriptionId != id).toList();

    notifyListeners();
    await _save();
    await rescheduleNotifications();
  }

  Future<void> markAsPaid(String id) async {
    final index = subscriptions.indexWhere((item) => item.id == id);
    if (index == -1) return;

    final item = subscriptions[index];

    walletBalance -= item.price;

    _prependTransaction(
      WalletTransaction(
        id: _id(),
        title: 'Оплата ${item.title}',
        amount: -item.price,
        date: DateTime.now(),
        type: 'payment',
        subscriptionId: item.id,
      ),
    );

    subscriptions[index] = item.copyWith(
      nextPaymentDate: addPeriod(item.nextPaymentDate, item.period),
    );

    checkAutoTopUpOnStart(addTransaction: true);

    notifyListeners();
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

    notifyListeners();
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

    notifyListeners();
    await _save();
  }

  void checkAutoTopUpOnStart({bool addTransaction = false}) {
    _applyAutoTopUpIfNeeded(addTransaction: addTransaction);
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

    notifyListeners();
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

    notifyListeners();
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
    merchantSubscriptions[index] = item.copyWith(earned: 0);

    notifyListeners();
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