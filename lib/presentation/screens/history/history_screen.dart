import 'package:flutter/material.dart';

import '../../providers/app_state_scope.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/app_widgets.dart';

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
    final total = app.historyTotal(period);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('История оплат', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        itemCount: 4 + (items.isEmpty ? 1 : items.length),
        itemBuilder: (context, index) {
          if (index == 0) {
            return SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'month', label: Text('Месяц')),
                ButtonSegment(value: 'quarter', label: Text('Квартал')),
                ButtonSegment(value: 'year', label: Text('Год')),
              ],
              selected: {period},
              onSelectionChanged: (value) => setState(() => period = value.first),
            );
          }

          if (index == 1) {
            return const SizedBox(height: 14);
          }

          if (index == 2) {
            return AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Оплачено за период', style: TextStyle(color: AppColors.muted)),
                  const SizedBox(height: 8),
                  Text(rub(total), style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w700)),
                ],
              ),
            );
          }

          if (index == 3) {
            return const SectionHeader(title: 'Операции');
          }

          if (items.isEmpty) {
            return const EmptyState(title: 'История пустая', subtitle: 'Здесь будут только оплаты внутри сервиса');
          }

          final item = items[index - 4];

          return RepaintBoundary(
            child: AppCard(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                        Text('Оплачено ${formatDate(item.date)}', style: const TextStyle(color: AppColors.muted)),
                      ],
                    ),
                  ),
                  Text(
                    rub(item.amount.abs()),
                    style: const TextStyle(
                      color: AppColors.success,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
