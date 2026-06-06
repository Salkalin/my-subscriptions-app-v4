part of 'analytics_screen.dart';

class _MonthExpense {
  const _MonthExpense({
    required this.month,
    required this.label,
    required this.amount,
  });

  final DateTime month;
  final String label;
  final double amount;
}

class _CategoryExpense {
  const _CategoryExpense({
    required this.name,
    required this.amount,
    required this.percent,
    required this.previousAmount,
    required this.color,
  });

  final String name;
  final double amount;
  final double percent;
  final double previousAmount;
  final Color color;
}

class _TrendInfo {
  const _TrendInfo({
    required this.icon,
    required this.color,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String label;
}

class _AnalyticsData {
  const _AnalyticsData({
    required this.categoryExpenses,
    required this.monthExpenses,
    required this.expensiveSubscriptions,
    required this.previousMonthCost,
  });

  final List<_CategoryExpense> categoryExpenses;
  final List<_MonthExpense> monthExpenses;
  final List<Subscription> expensiveSubscriptions;
  final double previousMonthCost;

  Subscription? get mostExpensiveSubscription {
    return expensiveSubscriptions.isEmpty ? null : expensiveSubscriptions.first;
  }

  static _AnalyticsData build({
    required List<WalletTransaction> transactions,
    required List<Subscription> activeSubscriptions,
    required Map<String, double> categoryStats,
    required double monthlyCost,
  }) {
    final now = DateTime.now();
    final previousMonthStart = DateTime(now.year, now.month - 1);
    final currentMonthStart = DateTime(now.year, now.month);
    final firstChartMonth = DateTime(now.year, now.month - 6);
    final afterCurrentMonth = DateTime(now.year, now.month + 1);
    final chartMonthAmounts = <DateTime, double>{};
    final previousCategoryExpenses = <String, double>{};
    final subscriptionsById = <String, Subscription>{
      for (final subscription in activeSubscriptions) subscription.id: subscription,
    };
    var previousMonthCost = 0.0;

    for (final transaction in transactions) {
      if (transaction.amount >= 0) continue;
      if (transaction.date.isBefore(firstChartMonth)) continue;
      if (!transaction.date.isBefore(afterCurrentMonth)) continue;

      final amount = transaction.amount.abs();
      final monthKey = DateTime(transaction.date.year, transaction.date.month);
      chartMonthAmounts[monthKey] = (chartMonthAmounts[monthKey] ?? 0) + amount;

      if (!transaction.date.isBefore(previousMonthStart) &&
          transaction.date.isBefore(currentMonthStart)) {
        previousMonthCost += amount;

        final subscriptionId = transaction.subscriptionId;
        if (subscriptionId == null) continue;

        final subscription = subscriptionsById[subscriptionId];
        if (subscription == null) continue;

        previousCategoryExpenses[subscription.category] =
            (previousCategoryExpenses[subscription.category] ?? 0) + amount;
      }
    }

    return _AnalyticsData(
      categoryExpenses: _buildCategoryExpenses(
        categoryStats,
        monthlyCost,
        previousCategoryExpenses,
      ),
      monthExpenses: _buildMonthExpensesFromTotals(
        now: now,
        monthTotals: chartMonthAmounts,
        currentMonthlyCost: monthlyCost,
      ),
      expensiveSubscriptions: _buildExpensiveSubscriptions(activeSubscriptions),
      previousMonthCost: previousMonthCost,
    );
  }
}

List<_CategoryExpense> _buildCategoryExpenses(
  Map<String, double> categoryStats,
  double monthlyCost,
  Map<String, double> previousCategoryExpenses,
) {
  if (monthlyCost <= 0) return const [];

  return categoryStats.entries.map((entry) {
    return _CategoryExpense(
      name: entry.key,
      amount: entry.value,
      percent: (entry.value / monthlyCost) * 100,
      previousAmount: previousCategoryExpenses[entry.key] ?? 0,
      color: _colorForCategoryName(entry.key),
    );
  }).toList();
}

List<_MonthExpense> _buildMonthExpensesFromTotals({
  required DateTime now,
  required Map<DateTime, double> monthTotals,
  required double currentMonthlyCost,
}) {
  final months = List<DateTime>.generate(
    7,
    (index) => DateTime(now.year, now.month - 6 + index),
  );

  return months.map((month) {
    final paidInMonth = monthTotals[month] ?? 0.0;
    final isCurrentMonth = month.year == now.year && month.month == now.month;
    final amount = paidInMonth > 0
        ? paidInMonth
        : isCurrentMonth
            ? currentMonthlyCost
            : 0.0;

    return _MonthExpense(
      month: month,
      label: _shortMonthName(month.month),
      amount: amount,
    );
  }).toList();
}

List<Subscription> _buildExpensiveSubscriptions(List<Subscription> subscriptions) {
  final sorted = subscriptions.toList()
    ..sort(
      (a, b) => monthlyEquivalent(b.price, b.period)
          .compareTo(monthlyEquivalent(a.price, a.period)),
    );

  return sorted.take(3).toList();
}

void _showCategoryDetails(
  BuildContext context, {
  required _CategoryExpense category,
  required List<Subscription> subscriptions,
}) {
  final categorySubscriptions = subscriptions
      .where((item) => item.category == category.name)
      .toList()
    ..sort(
      (a, b) => monthlyEquivalent(b.price, b.period)
          .compareTo(monthlyEquivalent(a.price, a.period)),
    );

  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: category.color.withValues(alpha: 0.13),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Icon(
                      Icons.folder_rounded,
                      color: category.color,
                      size: 23,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          category.name,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface,
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '${rub(category.amount)} в месяц • ${category.percent.toStringAsFixed(0)}% расходов',
                          style: TextStyle(
                            color: _muted(context),
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (categorySubscriptions.isEmpty)
                Text(
                  'В этой категории пока нет активных подписок.',
                  style: TextStyle(
                    color: _muted(context),
                    fontWeight: FontWeight.w600,
                  ),
                )
              else
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.55,
                  ),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: categorySubscriptions.length,
                    itemBuilder: (context, index) {
                      final item = categorySubscriptions[index];

                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: SubscriptionAvatar(subscription: item, size: 40),
                        title: Text(
                          item.title,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        subtitle: Text(
                          '${rub(monthlyEquivalent(item.price, item.period))} в месяц',
                          style: TextStyle(
                            color: _muted(context),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        trailing: Icon(
                          Icons.chevron_right,
                          color: _muted(context),
                        ),
                        onTap: () {
                          Navigator.of(context).pop();
                          openSubscriptionDetail(context, item);
                        },
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}

void _showAnalyticsDetails(
  BuildContext context, {
  required String title,
  required String text,
}) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                text,
                style: TextStyle(
                  color: _muted(context),
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

void _showMonthDetails(
  BuildContext context, {
  required _MonthExpense month,
  required List<Subscription> subscriptions,
}) {
  final names = subscriptions.isEmpty
      ? 'нет активных подписок'
      : subscriptions.map((item) => item.title).join(', ');

  _showAnalyticsDetails(
    context,
    title: monthNames[month.month.month - 1],
    text: 'В этот месяц потрачено ${rub(month.amount)}. Активные подписки: $names.',
  );
}

_TrendInfo _categoryTrend(BuildContext context, _CategoryExpense category) {
  if (category.previousAmount <= 0) {
    return _TrendInfo(
      icon: Icons.remove_rounded,
      color: _muted(context),
      label: 'без истории',
    );
  }

  final delta = category.amount - category.previousAmount;
  final percent = (delta / category.previousAmount * 100).abs();

  if (percent < 1) {
    return _TrendInfo(
      icon: Icons.remove_rounded,
      color: _muted(context),
      label: '0%',
    );
  }

  if (delta > 0) {
    return _TrendInfo(
      icon: Icons.arrow_upward_rounded,
      color: AppColors.danger,
      label: '+${percent.toStringAsFixed(0)}%',
    );
  }

  return _TrendInfo(
    icon: Icons.arrow_downward_rounded,
    color: AppColors.success,
    label: '-${percent.toStringAsFixed(0)}%',
  );
}

String _trendLabel(double current, double previous) {
  if (previous <= 0) return 'без истории';

  final delta = current - previous;
  final percent = (delta / previous * 100).abs();

  if (percent < 1) return 'как в прошлом месяце';
  if (delta > 0) return '+${percent.toStringAsFixed(0)}% к прошлому';
  return '-${percent.toStringAsFixed(0)}% к прошлому';
}

Color _colorForCategoryName(String name) {
  switch (name.toLowerCase()) {
    case 'развлечения':
      return AppColors.danger;
    case 'музыка':
      return AppColors.green;
    case 'работа':
      return AppColors.purple;
    case 'здоровье':
      return AppColors.pink;
    case 'сервисы':
      return AppColors.blue;
    case 'обучение':
      return AppColors.orange;
    default:
      return AppColors.primary;
  }
}


Color _accentCardBackground(BuildContext context) {
  final theme = Theme.of(context);
  final primary = theme.colorScheme.primary;

  return Color.lerp(
    primary,
    theme.colorScheme.surface,
    theme.brightness == Brightness.dark ? 0.82 : 0.88,
  )!;
}

Color _accentTrackBackground(BuildContext context) {
  final theme = Theme.of(context);
  return Color.lerp(
    theme.colorScheme.primary,
    theme.colorScheme.surface,
    theme.brightness == Brightness.dark ? 0.84 : 0.90,
  )!;
}

Color _accentChipText(BuildContext context) {
  final theme = Theme.of(context);
  final primary = theme.colorScheme.primary;
  final hsl = HSLColor.fromColor(primary);

  if (theme.brightness == Brightness.dark) {
    return hsl
        .withSaturation((hsl.saturation * 1.12).clamp(0.45, 1.0).toDouble())
        .withLightness((hsl.lightness + 0.18).clamp(0.62, 0.82).toDouble())
        .toColor();
  }

  return hsl
      .withSaturation((hsl.saturation * 1.08).clamp(0.45, 1.0).toDouble())
      .withLightness((hsl.lightness * 0.62).clamp(0.24, 0.42).toDouble())
      .toColor();
}

Color _muted(BuildContext context) {
  final theme = Theme.of(context);
  final isDark = theme.brightness == Brightness.dark;

  return theme.colorScheme.onSurface.withValues(alpha: isDark ? 0.76 : 0.66);
}

Color _border(BuildContext context) {
  final theme = Theme.of(context);
  final isDark = theme.brightness == Brightness.dark;

  return theme.colorScheme.onSurface.withValues(alpha: isDark ? 0.13 : 0.09);
}

String _shortMonthName(int month) {
  const names = [
    'янв',
    'фев',
    'мар',
    'апр',
    'май',
    'июн',
    'июл',
    'авг',
    'сен',
    'окт',
    'ноя',
    'дек',
  ];

  return names[month - 1];
}

String _daysLabel(int days) {
  if (days <= 0) return 'сегодня';
  if (days == 1) return '1 день';
  if (days >= 2 && days <= 4) return '$days дня';
  return '$days дней';
}

String _subscriptionWord(int count) {
  final mod10 = count % 10;
  final mod100 = count % 100;

  if (mod10 == 1 && mod100 != 11) return 'подписка';
  if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) {
    return 'подписки';
  }
  return 'подписок';
}
