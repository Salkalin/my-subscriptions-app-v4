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


part 'analytics_components.dart';
part 'analytics_data.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

enum _AnalyticsPeriod { month, year }

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  _AnalyticsPeriod period = _AnalyticsPeriod.month;

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final activeSubscriptions = app.activeSubscriptions;
    final monthlyCost = app.monthlyCost;
    final yearlyCost = app.yearlyCost;
    final isYear = period == _AnalyticsPeriod.year;
    final periodCost = isYear ? yearlyCost : monthlyCost;
    final periodCategoryStats = <String, double>{
      for (final entry in app.categoryStats.entries)
        entry.key: isYear ? entry.value * 12 : entry.value,
    };
    final upcoming = app.upcomingSubscriptions.take(5).toList();
    final analytics = _AnalyticsData.build(
      transactions: app.transactions,
      activeSubscriptions: activeSubscriptions,
      categoryStats: periodCategoryStats,
      monthlyCost: periodCost,
    );
    final previousCost = isYear
        ? analytics.previousMonthCost * 12
        : analytics.previousMonthCost;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        centerTitle: false,
        titleSpacing: 0,
        title: Text(
          'Аналитика',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontSize: 22,
            height: 1.05,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.35,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _AnalyticsPeriodSwitch(
            period: period,
            onChanged: (value) => setState(() => period = value),
          ),
          const SizedBox(height: 14),
          _AnalyticsHero(
            amount: periodCost,
            label: isYear ? 'Разбор расходов за год' : 'Разбор расходов за месяц',
            subtitle: isYear
                ? '${rub(monthlyCost)} в месяц • ${activeSubscriptions.length} ${_subscriptionWord(activeSubscriptions.length)}'
                : '${activeSubscriptions.length} ${_subscriptionWord(activeSubscriptions.length)} • ${rub(yearlyCost)} в год',
          ),
          const SizedBox(height: 16),
          _MetricGrid(
            totalCost: periodCost,
            averageCheck: isYear ? app.averageCheck * 12 : app.averageCheck,
            yearlyCost: yearlyCost,
            possibleSavings: 0,
            activeCount: activeSubscriptions.length,
            previousCost: previousCost,
            isYear: isYear,
          ),
          const SizedBox(height: 18),
          _AnalyticsSection(
            title: 'Категории трат',
            child: analytics.categoryExpenses.isEmpty
                ? const EmptyState(
                    title: 'Категорий пока нет',
                    subtitle: 'Добавь подписки, и здесь появится круг расходов',
                  )
                : _CategoryFocusCard(
                    categories: analytics.categoryExpenses,
                    activeSubscriptions: activeSubscriptions,
                    total: periodCost,
                  ),
          ),
          _AnalyticsSection(
            title: 'Главные инсайты',
            child: _InsightGrid(
              activeSubscriptions: activeSubscriptions,
              categories: analytics.categoryExpenses,
              upcoming: upcoming,
              mostExpensive: analytics.mostExpensiveSubscription,
            ),
          ),
          _AnalyticsSection(
            title: 'Динамика трат',
            child: _SpendingDynamicsCard(
              months: analytics.monthExpenses,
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
            child: analytics.expensiveSubscriptions.isEmpty
                ? const EmptyState(
                    title: 'Пока нечего сравнивать',
                    subtitle: 'Добавь активные подписки, и здесь появится топ расходов',
                  )
                : _ExpensiveSubscriptionsCard(
                    subscriptions: analytics.expensiveSubscriptions,
                  ),
          ),
        ],
      ),
    );
  }
}

