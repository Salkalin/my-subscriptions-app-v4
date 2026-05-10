import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../data/models/app_models.dart';
import '../../providers/app_state_scope.dart';
import '../calendar/calendar_screen.dart';
import '../subscriptions/subscriptions_screen.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final activeSubscriptions = app.activeSubscriptions;
    final upcoming = app.upcomingSubscriptions.take(5).toList();
    final previousCategoryExpenses = _buildPreviousCategoryExpenses(
      app.transactions,
      activeSubscriptions,
    );
    final categoryExpenses = _buildCategoryExpenses(
      app.categoryStats,
      app.monthlyCost,
      previousCategoryExpenses,
    );
    final monthExpenses = _buildMonthExpenses(app.transactions, app.monthlyCost);
    final expensiveSubscriptions = _buildExpensiveSubscriptions(activeSubscriptions);
    final previousMonthCost = _previousMonthPaymentsTotal(app.transactions);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Аналитика'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _AnalyticsHero(
            monthlyCost: app.monthlyCost,
            yearlyCost: app.yearlyCost,
            activeCount: activeSubscriptions.length,
          ),
          const SizedBox(height: 16),
          _MetricGrid(
            monthlyCost: app.monthlyCost,
            averageCheck: app.averageCheck,
            yearlyCost: app.yearlyCost,
            possibleSavings: 0,
            activeCount: activeSubscriptions.length,
            previousMonthCost: previousMonthCost,
          ),
          const SizedBox(height: 18),
          _AnalyticsSection(
            title: 'Категории трат',
            child: categoryExpenses.isEmpty
                ? const EmptyState(
                    title: 'Категорий пока нет',
                    subtitle: 'Добавь подписки, и здесь появится круг расходов',
                  )
                : _CategoryFocusCard(
                    categories: categoryExpenses,
                    activeSubscriptions: activeSubscriptions,
                    total: app.monthlyCost,
                  ),
          ),
          _AnalyticsSection(
            title: 'Главные инсайты',
            child: _InsightGrid(
              activeSubscriptions: activeSubscriptions,
              categories: categoryExpenses,
              upcoming: upcoming,
            ),
          ),
          _AnalyticsSection(
            title: 'Динамика трат',
            child: _SpendingDynamicsCard(
              months: monthExpenses,
              activeSubscriptions: activeSubscriptions,
            ),
          ),
          _AnalyticsSection(
            title: 'Ближайшие списания',
            action: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const CalendarScreen(),
                ),
              ),
              child: const Text('Все списания'),
            ),
            child: upcoming.isEmpty
                ? const EmptyState(
                    title: 'Списаний нет',
                    subtitle: 'Добавь первую активную подписку',
                  )
                : _UpcomingAnalyticsCard(subscriptions: upcoming),
          ),
          _AnalyticsSection(
            title: 'Самые дорогие подписки',
            child: expensiveSubscriptions.isEmpty
                ? const EmptyState(
                    title: 'Пока нечего сравнивать',
                    subtitle: 'Добавь активные подписки, и здесь появится топ расходов',
                  )
                : _ExpensiveSubscriptionsCard(
                    subscriptions: expensiveSubscriptions,
                  ),
          ),
        ],
      ),
    );
  }
}

class _AnalyticsHero extends StatelessWidget {
  const _AnalyticsHero({
    required this.monthlyCost,
    required this.yearlyCost,
    required this.activeCount,
  });

  final double monthlyCost;
  final double yearlyCost;
  final int activeCount;

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.onSurface;

    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Разбор расходов',
                  style: TextStyle(
                    color: _muted(context),
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  rub(monthlyCost),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.w900,
                    fontSize: 34,
                    letterSpacing: -1.2,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '$activeCount ${_subscriptionWord(activeCount)} • ${rub(yearlyCost)} в год',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: _muted(context),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.analytics_outlined,
              color: Theme.of(context).colorScheme.primary,
              size: 34,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricGrid extends StatelessWidget {
  const _MetricGrid({
    required this.monthlyCost,
    required this.averageCheck,
    required this.yearlyCost,
    required this.possibleSavings,
    required this.activeCount,
    required this.previousMonthCost,
  });

  final double monthlyCost;
  final double averageCheck;
  final double yearlyCost;
  final double possibleSavings;
  final int activeCount;
  final double previousMonthCost;

  @override
  Widget build(BuildContext context) {
    final previousAverage = activeCount == 0 ? 0.0 : previousMonthCost / activeCount;

    return GridView.count(
      crossAxisCount: 2,
      childAspectRatio: 1.04,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _MetricCard(
          icon: Icons.payments_outlined,
          accent: Theme.of(context).colorScheme.primary,
          title: 'Всего за месяц',
          value: rub(monthlyCost),
          subtitle: _trendLabel(monthlyCost, previousMonthCost),
          detailsTitle: 'Всего за месяц',
          detailsText:
              'Считаем сумму всех активных подписок в месячном эквиваленте. Годовые подписки делятся на 12, недельные умножаются на 4.33. Динамика считается относительно платежей прошлого месяца, если они уже есть в истории.',
        ),
        _MetricCard(
          icon: Icons.receipt_long_outlined,
          accent: AppColors.blue,
          title: 'Средний чек',
          value: rub(averageCheck),
          subtitle: activeCount == 0
              ? 'нет подписок'
              : _trendLabel(averageCheck, previousAverage),
          detailsTitle: 'Средний чек',
          detailsText:
              'Берём месячные траты и делим их на количество активных подписок. Если истории прошлого месяца нет, динамика не показывается.',
        ),
        _MetricCard(
          icon: Icons.trending_up_rounded,
          accent: AppColors.purple,
          title: 'Прогноз года',
          value: rub(yearlyCost),
          subtitle: 'текущий месяц × 12',
          detailsTitle: 'Прогноз года',
          detailsText:
              'Текущие траты за месяц умножаются на 12. Это быстрый прогноз без учёта будущих изменений цен.',
        ),
        _MetricCard(
          icon: Icons.savings_outlined,
          accent: AppColors.green,
          title: 'Можно сэкономить',
          value: rub(possibleSavings),
          subtitle: 'рекомендаций пока нет',
          detailsTitle: 'Можно сэкономить',
          detailsText:
              'Здесь будет сумма трёх лучших рекомендаций по экономии. Пока база альтернатив не подключена, значение честно остаётся 0 ₽.',
        ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.accent,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.detailsTitle,
    required this.detailsText,
  });

  final IconData icon;
  final Color accent;
  final String title;
  final String value;
  final String subtitle;
  final String detailsTitle;
  final String detailsText;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _showAnalyticsDetails(
        context,
        title: detailsTitle,
        text: detailsText,
      ),
      borderRadius: BorderRadius.circular(24),
      child: AppCard(
        padding: const EdgeInsets.all(16),
        child: Stack(
          children: [
            Positioned(
              right: -26,
              top: -28,
              child: Container(
                width: 82,
                height: 82,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.10),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: accent, size: 21),
                ),
                const Spacer(),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: _muted(context),
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontWeight: FontWeight.w900,
                    fontSize: 21,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: _muted(context),
                          fontWeight: FontWeight.w700,
                          fontSize: 11.5,
                        ),
                      ),
                    ),
                    Text(
                      'Подробнее',
                      style: TextStyle(
                        color: accent,
                        fontWeight: FontWeight.w900,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AnalyticsSection extends StatelessWidget {
  const _AnalyticsSection({
    required this.title,
    required this.child,
    this.action,
  });

  final String title;
  final Widget child;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 6, 4, 10),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.4,
                  ),
                ),
              ),
              if (action != null) action!,
            ],
          ),
        ),
        child,
        const SizedBox(height: 18),
      ],
    );
  }
}

class _CategoryFocusCard extends StatelessWidget {
  const _CategoryFocusCard({
    required this.categories,
    required this.activeSubscriptions,
    required this.total,
  });

  final List<_CategoryExpense> categories;
  final List<Subscription> activeSubscriptions;
  final double total;

  @override
  Widget build(BuildContext context) {
    final topCategories = categories.take(3).toList();

    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final chart = InkWell(
                onTap: () => _showAnalyticsDetails(
                  context,
                  title: 'Категории трат',
                  text:
                      'Круг показывает долю каждой категории в текущих ежемесячных расходах. Нажми на категорию ниже, чтобы увидеть подписки внутри неё.',
                ),
                borderRadius: BorderRadius.circular(999),
                child: SizedBox(
                  width: 154,
                  height: 154,
                  child: CustomPaint(
                    painter: _CategoryDonutPainter(
                      categories: categories,
                      borderColor: _border(context),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Всего',
                            style: TextStyle(
                              color: _muted(context),
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            rub(total),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.onSurface,
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );

              final legend = Column(
                children: topCategories
                    .map(
                      (item) => _CategoryLegendRow(
                        category: item,
                        subscriptions: activeSubscriptions,
                      ),
                    )
                    .toList(),
              );

              if (constraints.maxWidth < 360) {
                return Column(
                  children: [
                    Center(child: chart),
                    const SizedBox(height: 16),
                    legend,
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  chart,
                  const SizedBox(width: 18),
                  Expanded(child: legend),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          Divider(height: 1, color: _border(context)),
          const SizedBox(height: 8),
          ...categories.map(
            (item) => _CategorySpendRow(
              category: item,
              subscriptions: activeSubscriptions,
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryLegendRow extends StatelessWidget {
  const _CategoryLegendRow({
    required this.category,
    required this.subscriptions,
  });

  final _CategoryExpense category;
  final List<Subscription> subscriptions;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _showCategoryDetails(
        context,
        category: category,
        subscriptions: subscriptions,
      ),
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: category.color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${category.percent.toStringAsFixed(0)}% расходов',
                    style: TextStyle(
                      color: _muted(context),
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              rub(category.amount),
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.w900,
                fontSize: 12.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategorySpendRow extends StatelessWidget {
  const _CategorySpendRow({
    required this.category,
    required this.subscriptions,
  });

  final _CategoryExpense category;
  final List<Subscription> subscriptions;

  @override
  Widget build(BuildContext context) {
    final trend = _categoryTrend(context, category);

    return InkWell(
      onTap: () => _showCategoryDetails(
        context,
        category: category,
        subscriptions: subscriptions,
      ),
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: category.color.withValues(alpha: 0.13),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(
                    Icons.folder_rounded,
                    color: category.color,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '${category.percent.toStringAsFixed(0)}% от месяца',
                        style: TextStyle(
                          color: _muted(context),
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      rub(category.amount),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(trend.icon, size: 15, color: trend.color),
                        const SizedBox(width: 3),
                        Text(
                          trend.label,
                          style: TextStyle(
                            color: trend.color,
                            fontWeight: FontWeight.w900,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(width: 6),
                Icon(Icons.chevron_right, color: _muted(context), size: 18),
              ],
            ),
            const SizedBox(height: 9),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: (category.percent / 100).clamp(0.0, 1.0).toDouble(),
                minHeight: 7,
                backgroundColor: _border(context),
                valueColor: AlwaysStoppedAnimation<Color>(category.color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryDonutPainter extends CustomPainter {
  const _CategoryDonutPainter({
    required this.categories,
    required this.borderColor,
  });

  final List<_CategoryExpense> categories;
  final Color borderColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 12;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final trackPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    if (categories.isEmpty) return;

    var startAngle = -math.pi / 2;

    for (final category in categories) {
      final sweepAngle = math.max(0.03, (category.percent / 100) * math.pi * 2);
      final paint = Paint()
        ..color = category.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 18
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(rect, startAngle, sweepAngle, false, paint);
      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant _CategoryDonutPainter oldDelegate) {
    return oldDelegate.categories != categories ||
        oldDelegate.borderColor != borderColor;
  }
}

class _InsightGrid extends StatelessWidget {
  const _InsightGrid({
    required this.activeSubscriptions,
    required this.categories,
    required this.upcoming,
  });

  final List<Subscription> activeSubscriptions;
  final List<_CategoryExpense> categories;
  final List<Subscription> upcoming;

  @override
  Widget build(BuildContext context) {
    final mostExpensive = _mostExpensiveSubscription(activeSubscriptions);
    final topCategory = categories.isEmpty ? null : categories.first;
    final nextPayment = upcoming.isEmpty ? null : upcoming.first;

    return Column(
      children: [
        _InsightCard(
          icon: Icons.local_fire_department_outlined,
          accent: AppColors.danger,
          title: 'Самая дорогая подписка',
          value: mostExpensive == null ? 'Нет данных' : mostExpensive.title,
          subtitle: mostExpensive == null
              ? 'Добавь подписки, чтобы увидеть главный расход'
              : '${rub(monthlyEquivalent(mostExpensive.price, mostExpensive.period))} в месяц',
          onTap: mostExpensive == null
              ? null
              : () => openSubscriptionDetail(context, mostExpensive),
        ),
        const SizedBox(height: 12),
        _InsightCard(
          icon: Icons.pie_chart_outline_rounded,
          accent: AppColors.orange,
          title: 'Главная категория',
          value: topCategory == null ? 'Нет данных' : topCategory.name,
          subtitle: topCategory == null
              ? 'Категорий пока нет'
              : '${topCategory.percent.toStringAsFixed(0)}% расходов • ${rub(topCategory.amount)}',
          onTap: topCategory == null
              ? null
              : () => _showCategoryDetails(
                    context,
                    category: topCategory,
                    subscriptions: activeSubscriptions,
                  ),
        ),
        const SizedBox(height: 12),
        _InsightCard(
          icon: Icons.event_available_outlined,
          accent: AppColors.blue,
          title: 'Ближайшее списание',
          value: nextPayment == null ? 'Нет списаний' : nextPayment.title,
          subtitle: nextPayment == null
              ? 'Платежей в календаре нет'
              : '${formatShortDate(nextPayment.nextPaymentDate)} • ${rub(nextPayment.price)}',
          onTap: nextPayment == null
              ? null
              : () => openSubscriptionDetail(context, nextPayment),
        ),
      ],
    );
  }
}

class _InsightCard extends StatelessWidget {
  const _InsightCard({
    required this.icon,
    required this.accent,
    required this.title,
    required this.value,
    required this.subtitle,
    this.onTap,
  });

  final IconData icon;
  final Color accent;
  final String title;
  final String value;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _border(context)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: accent, size: 23),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _muted(context),
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _muted(context),
                        fontWeight: FontWeight.w700,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: _muted(context), size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _SpendingDynamicsCard extends StatelessWidget {
  const _SpendingDynamicsCard({
    required this.months,
    required this.activeSubscriptions,
  });

  final List<_MonthExpense> months;
  final List<Subscription> activeSubscriptions;

  @override
  Widget build(BuildContext context) {
    final maxValue = months.fold<double>(
      1,
      (max, item) => item.amount > max ? item.amount : max,
    );

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Последние 7 месяцев',
            style: TextStyle(
              color: _muted(context),
              fontWeight: FontWeight.w800,
              fontSize: 12.5,
            ),
          ),
          const SizedBox(height: 12),
          ...months.map((item) {
            final factor = (item.amount / maxValue).clamp(0.04, 1.0).toDouble();

            return InkWell(
              onTap: () => _showMonthDetails(
                context,
                month: item,
                subscriptions: activeSubscriptions,
              ),
              borderRadius: BorderRadius.circular(14),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    SizedBox(
                      width: 42,
                      child: Text(
                        item.label,
                        style: TextStyle(
                          color: _muted(context),
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: factor,
                          minHeight: 13,
                          backgroundColor: _accentTrackBackground(context),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 74,
                      child: Text(
                        rub(item.amount),
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontWeight: FontWeight.w800,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _UpcomingAnalyticsCard extends StatelessWidget {
  const _UpcomingAnalyticsCard({required this.subscriptions});

  final List<Subscription> subscriptions;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: subscriptions.map((item) {
        final days = daysUntil(item.nextPaymentDate);
        final isSoon = days <= 3;
        final background = isSoon
            ? _accentCardBackground(context)
            : Theme.of(context).colorScheme.surface;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: _border(context)),
          ),
          child: InkWell(
            onTap: () => openSubscriptionDetail(context, item),
            borderRadius: BorderRadius.circular(24),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  SubscriptionAvatar(subscription: item, size: 42),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          formatShortDate(item.nextPaymentDate),
                          style: TextStyle(
                            color: _muted(context),
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        rub(item.price),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        _daysLabel(days),
                        style: TextStyle(
                          color: isSoon ? _accentChipText(context) : _muted(context),
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _ExpensiveSubscriptionsCard extends StatelessWidget {
  const _ExpensiveSubscriptionsCard({required this.subscriptions});

  final List<Subscription> subscriptions;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: subscriptions.map((item) {
        final monthPrice = monthlyEquivalent(item.price, item.period);
        final yearPrice = monthPrice * 12;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: _border(context)),
          ),
          child: InkWell(
            onTap: () => openSubscriptionDetail(context, item),
            borderRadius: BorderRadius.circular(24),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  SubscriptionAvatar(subscription: item, size: 42),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '${item.category} • ${periodLabel(item.period)}',
                          style: TextStyle(
                            color: _muted(context),
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        rub(monthPrice),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '${rub(yearPrice)} в год',
                        style: TextStyle(
                          color: _muted(context),
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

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

Map<String, double> _buildPreviousCategoryExpenses(
  List<WalletTransaction> transactions,
  List<Subscription> subscriptions,
) {
  final now = DateTime.now();
  final previousMonthStart = DateTime(now.year, now.month - 1);
  final currentMonthStart = DateTime(now.year, now.month);
  final subscriptionsById = {
    for (final subscription in subscriptions) subscription.id: subscription,
  };
  final result = <String, double>{};

  for (final transaction in transactions) {
    if (transaction.amount >= 0) continue;
    if (transaction.subscriptionId == null) continue;
    if (transaction.date.isBefore(previousMonthStart) ||
        !transaction.date.isBefore(currentMonthStart)) {
      continue;
    }

    final subscription = subscriptionsById[transaction.subscriptionId];
    if (subscription == null) continue;

    result[subscription.category] =
        (result[subscription.category] ?? 0) + transaction.amount.abs();
  }

  return result;
}

List<_MonthExpense> _buildMonthExpenses(
  List<WalletTransaction> transactions,
  double currentMonthlyCost,
) {
  final now = DateTime.now();
  final months = List<DateTime>.generate(
    7,
    (index) => DateTime(now.year, now.month - 6 + index),
  );

  return months.map((month) {
    final nextMonth = DateTime(month.year, month.month + 1);
    final paidInMonth = transactions
        .where(
          (item) =>
              item.amount < 0 &&
              !item.date.isBefore(month) &&
              item.date.isBefore(nextMonth),
        )
        .fold<double>(0, (sum, item) => sum + item.amount.abs());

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

Subscription? _mostExpensiveSubscription(List<Subscription> subscriptions) {
  if (subscriptions.isEmpty) return null;

  return _buildExpensiveSubscriptions(subscriptions).first;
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
                            fontWeight: FontWeight.w900,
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
                            fontWeight: FontWeight.w900,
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
                  fontWeight: FontWeight.w900,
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

double _previousMonthPaymentsTotal(List<WalletTransaction> transactions) {
  final now = DateTime.now();
  final previousMonthStart = DateTime(now.year, now.month - 1);
  final currentMonthStart = DateTime(now.year, now.month);

  return transactions
      .where(
        (item) =>
            item.amount < 0 &&
            !item.date.isBefore(previousMonthStart) &&
            item.date.isBefore(currentMonthStart),
      )
      .fold<double>(0, (sum, item) => sum + item.amount.abs());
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
