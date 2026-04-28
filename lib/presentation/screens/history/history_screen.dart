import 'package:flutter/material.dart';

import 'package:my_subscriptions_app/presentation/providers/app_state_scope.dart';
import 'package:my_subscriptions_app/core/constants/app_colors.dart';
import 'package:my_subscriptions_app/core/utils/dates.dart';
import 'package:my_subscriptions_app/core/utils/money.dart';
import 'package:my_subscriptions_app/core/widgets/app_widgets.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String period = 'month';

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final items = app.historyForPeriod(period);

    return Scaffold(
      appBar: AppBar(
        title: const Text('История', style: TextStyle(fontWeight: FontWeight.w900)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'month', label: Text('Месяц')),
              ButtonSegment(value: 'quarter', label: Text('Квартал')),
              ButtonSegment(value: 'year', label: Text('Год')),
            ],
            selected: {period},
            onSelectionChanged: (value) => setState(() => period = value.first),
          ),
          const SizedBox(height: 14),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Итого списаний за период', style: TextStyle(color: AppColors.muted)),
                const SizedBox(height: 8),
                Text(rub(app.historyTotal(period)), style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900)),
              ],
            ),
          ),
          const SectionHeader(title: 'Операции'),
          if (items.isEmpty)
            const EmptyState(title: 'История пустая', subtitle: 'Здесь будут операции по кошельку')
          else
            ...items.map(
              (item) => AppCard(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.title, style: const TextStyle(fontWeight: FontWeight.w800)),
                          Text(formatDate(item.date), style: const TextStyle(color: AppColors.muted)),
                        ],
                      ),
                    ),
                    Text(
                      '${item.amount >= 0 ? '+' : '-'}${rub(item.amount.abs())}',
                      style: TextStyle(
                        color: item.amount >= 0 ? AppColors.success : AppColors.danger,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
