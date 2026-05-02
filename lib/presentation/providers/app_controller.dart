import 'package:flutter/material.dart';

import 'package:my_subscriptions_app/core/constants/app_colors.dart';
import 'package:my_subscriptions_app/core/utils/dates.dart';
import 'package:my_subscriptions_app/core/utils/money.dart';
import 'package:my_subscriptions_app/data/local/local_storage_service.dart';
import 'package:my_subscriptions_app/data/models/app_models.dart';

class AppController extends ChangeNotifier {
  AppController(this._storage);

  final LocalStorageService _storage;

  bool isReady = false;
  bool seenOnboarding = false;
  bool isLoggedIn = false;
  String? phone;
  double walletBalance = 0;
  List<Subscription> subscriptions = [];
  List<WalletTransaction> transactions = [];
  List<MerchantSubscription> merchantSubscriptions = [];
  UserSettings settings = UserSettings.defaults;
  bool _isAutoTopUpRunning = false;

  Future<void> load() async {
    final snapshot = await _storage.load();
    seenOnboarding = snapshot.seenOnboarding;
    isLoggedIn = snapshot.isLoggedIn;
    phone = snapshot.phone;
    walletBalance = snapshot.walletBalance;
    subscriptions = snapshot.subscriptions;
    transactions = snapshot.transactions.take(100).toList();
    merchantSubscriptions = snapshot.merchantSubscriptions;
    settings = snapshot.settings;
    final balanceBeforeAutoTopUp = walletBalance;
    checkAutoTopUpOnStart(addTransaction: true);
    if (walletBalance != balanceBeforeAutoTopUp) {
      await _save();
    }
    isReady = true;
    notifyListeners();
  }

  AppSnapshot get _snapshot => AppSnapshot(
        seenOnboarding: seenOnboarding,
        isLoggedIn: isLoggedIn,
        phone: phone,
        walletBalance: walletBalance,
        subscriptions: subscriptions,
        transactions: transactions.take(100).toList(),
        merchantSubscriptions: merchantSubscriptions,
        settings: settings,
      );

  Future<void> _save() async {
    transactions = transactions.take(100).toList();
    await _storage.save(_snapshot);
  }

  void _prependTransaction(WalletTransaction transaction) {
    transactions = [transaction, ...transactions.take(99)];
  }

  String _id() => DateTime.now().microsecondsSinceEpoch.toString();

  Future<void> completeOnboarding() async {
    seenOnboarding = true;
    notifyListeners();
    await _save();
  }

  Future<bool> login(String enteredPhone, String code) async {
    if (code.trim() != '123456') return false;

    phone = enteredPhone.trim();
    isLoggedIn = true;
    seenOnboarding = true;

    if (subscriptions.isEmpty) {
      _generateDemoData();
    }

    checkAutoTopUpOnStart();
    notifyListeners();
    await _save();
    return true;
  }

  Future<void> logout() async {
    await _storage.clear();
    seenOnboarding = true;
    isLoggedIn = false;
    phone = null;
    walletBalance = 0;
    subscriptions = [];
    transactions = [];
    merchantSubscriptions = [];
    settings = UserSettings.defaults;
    await _save();
  }

  void _generateDemoData() {
    final now = DateTime.now();
    walletBalance = 7200;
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
        colorValue: AppColors.danger.value,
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
        colorValue: AppColors.green.value,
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
        colorValue: AppColors.orange.value,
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
        colorValue: AppColors.blue.value,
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
        colorValue: AppColors.purple.value,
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
        colorValue: AppColors.pink.value,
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

  List<Subscription> get upcomingSubscriptions => activeSubscriptions.take(4).toList();

  Map<String, double> get categoryStats {
    final result = <String, double>{};
    for (final item in activeSubscriptions) {
      result[item.category] = (result[item.category] ?? 0) + monthlyEquivalent(item.price, item.period);
    }
    return Map.fromEntries(
      result.entries.toList()..sort((a, b) => b.value.compareTo(a.value)),
    );
  }

  List<WalletTransaction> get sortedTransactions => transactions.toList()
    ..sort((a, b) => b.date.compareTo(a.date));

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

  Future<void> addSubscription({
    required String title,
    required String description,
    required String category,
    required double price,
    required String period,
    required DateTime nextPaymentDate,
  }) async {
    subscriptions = [
      ...subscriptions,
      Subscription(
        id: _id(),
        title: title,
        description: description,
        category: category,
        price: price,
        period: period,
        nextPaymentDate: nextPaymentDate,
        isActive: true,
        colorValue: _colorForCategory(category),
      ),
    ];
    notifyListeners();
    await _save();
  }

  Future<void> updateSubscription(Subscription updated) async {
    subscriptions = subscriptions.map((item) => item.id == updated.id ? updated : item).toList();
    notifyListeners();
    await _save();
  }

  Future<void> archiveSubscription(String id) async {
    subscriptions = subscriptions
        .map((item) => item.id == id ? item.copyWith(isActive: false) : item)
        .toList();
    notifyListeners();
    await _save();
  }

  Future<void> restoreSubscription(String id) async {
    subscriptions = subscriptions
        .map((item) => item.id == id ? item.copyWith(isActive: true) : item)
        .toList();
    notifyListeners();
    await _save();
  }

  Future<void> deleteSubscription(String id) async {
    subscriptions = subscriptions.where((item) => item.id != id).toList();
    transactions = transactions.where((item) => item.subscriptionId != id).toList();
    notifyListeners();
    await _save();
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

    subscriptions[index] = item.copyWith(nextPaymentDate: addPeriod(item.nextPaymentDate, item.period));
    checkAutoTopUpOnStart(addTransaction: true);
    notifyListeners();
    await _save();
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

    try {
      await _save();
    } catch (error, stackTrace) {
      debugPrint('Ошибка при сохранении автопополнения: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  void checkAutoTopUpOnStart({bool addTransaction = false}) {
    _applyAutoTopUpIfNeeded(addTransaction: addTransaction);
  }

  bool _applyAutoTopUpIfNeeded({required bool addTransaction}) {
    if (_isAutoTopUpRunning) return false;
    if (!settings.autoTopUpEnabled) return false;
    if (!walletBalance.isFinite) return false;
    if (!settings.autoTopUpThreshold.isFinite || settings.autoTopUpThreshold <= 0) return false;
    if (!settings.autoTopUpAmount.isFinite || settings.autoTopUpAmount <= 0) return false;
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
    notifyListeners();
    await _save();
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
        result.add('${sub.title}: списание ${formatDate(sub.nextPaymentDate)} на ${rub(sub.price)}');
      }
    }
    return result;
  }

  String _csv(String value) => '"${value.replaceAll('"', '""')}"';

  int _colorForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'развлечения':
        return AppColors.danger.value;
      case 'музыка':
        return AppColors.green.value;
      case 'работа':
        return AppColors.purple.value;
      case 'здоровье':
        return AppColors.pink.value;
      case 'сервисы':
        return AppColors.blue.value;
      default:
        return AppColors.primary.value;
    }
  }
}
