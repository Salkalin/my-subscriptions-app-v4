import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:my_subscriptions_app/core/constants/app_colors.dart';
import 'package:my_subscriptions_app/core/utils/dates.dart';
import 'package:my_subscriptions_app/core/utils/money.dart';
import 'package:my_subscriptions_app/core/widgets/app_widgets.dart';
import 'package:my_subscriptions_app/presentation/providers/app_state_scope.dart';
import 'package:my_subscriptions_app/presentation/screens/calendar/calendar_screen.dart';
import 'package:my_subscriptions_app/presentation/screens/history/history_screen.dart';
import 'package:my_subscriptions_app/presentation/screens/subscriptions/subscriptions_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final categories = app.categoryStats;
    final maxCategoryValue = categories.isEmpty
        ? 1.0
        : categories.values.reduce((a, b) => a > b ? a : b);
    final nextDate = app.nextPaymentDate;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Мои Подписки', style: TextStyle(fontWeight: FontWeight.w900)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Траты в месяц', style: TextStyle(color: AppColors.muted)),
                const SizedBox(height: 8),
                Text(
                  rub(app.monthlyCost),
                  style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _MiniStat(label: 'Подписок', value: '${app.activeSubscriptions.length}'),
                    _MiniStat(label: 'В год', value: rub(app.yearlyCost)),
                    _MiniStat(label: 'Средний чек', value: rub(app.averageCheck)),
                    _MiniStat(
                      label: 'Следующее',
                      value: nextDate == null ? 'нет' : formatShortDate(nextDate),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.account_balance_wallet_outlined, color: AppColors.primary),
                      const SizedBox(height: 10),
                      const Text('Кошелёк', style: TextStyle(color: AppColors.muted)),
                      const SizedBox(height: 4),
                      Text(rub(app.walletBalance), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                      Text('хватит на ${app.monthsLeft.toStringAsFixed(1)} мес.', style: const TextStyle(color: AppColors.muted)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.compare_arrows_outlined, color: AppColors.orange),
                      const SizedBox(height: 10),
                      const Text('vs рынок', style: TextStyle(color: AppColors.muted)),
                      const SizedBox(height: 4),
                      Text(
                        app.monthlyCost > 2500 ? '+${rub(app.monthlyCost - 2500)}' : '-${rub(2500 - app.monthlyCost)}',
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
                      ),
                      const Text('среднее 2 500 ₽', style: TextStyle(color: AppColors.muted)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SectionHeader(title: 'Быстрые действия'),
          Row(
            children: [
              Expanded(
                child: _QuickAction(
                  icon: Icons.add,
                  label: 'Добавить',
                  onTap: () => showSubscriptionFormSheet(context),
                ),
              ),
              Expanded(
                child: _QuickAction(
                  icon: Icons.calendar_month_outlined,
                  label: 'Календарь',
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CalendarScreen())),
                ),
              ),
              Expanded(
                child: _QuickAction(
                  icon: Icons.history,
                  label: 'История',
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const HistoryScreen())),
                ),
              ),
              Expanded(
                child: _QuickAction(
                  icon: Icons.ios_share,
                  label: 'Экспорт',
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: app.exportCsv()));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('CSV скопирован в буфер обмена')),
                    );
                  },
                ),
              ),
            ],
          ),
          const SectionHeader(title: 'Ближайшие списания'),
          if (app.upcomingSubscriptions.isEmpty)
            const EmptyState(title: 'Нет списаний', subtitle: 'Добавь первую подписку')
          else
            ...app.upcomingSubscriptions.map(
              (item) => SubscriptionTile(
                subscription: item,
                onTap: () => openSubscriptionDetail(context, item),
              ),
            ),
          const SectionHeader(title: 'По категориям'),
          AppCard(
            child: categories.isEmpty
                ? const Text('Категорий пока нет')
                : Column(
                    children: categories.entries.map((entry) {
                      final factor = entry.value / maxCategoryValue;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(child: Text(entry.key, style: const TextStyle(fontWeight: FontWeight.w700))),
                                Text(rub(entry.value), style: const TextStyle(color: AppColors.muted)),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(99),
                              child: LinearProgressIndicator(
                                value: factor,
                                minHeight: 9,
                                backgroundColor: AppColors.border,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(icon, color: AppColors.primary),
            ),
            const SizedBox(height: 8),
            Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}
