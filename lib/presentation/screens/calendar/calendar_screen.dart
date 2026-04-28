import 'package:flutter/material.dart';

import 'package:my_subscriptions_app/data/models/app_models.dart';
import 'package:my_subscriptions_app/core/constants/app_colors.dart';
import 'package:my_subscriptions_app/core/utils/dates.dart';
import 'package:my_subscriptions_app/core/utils/money.dart';
import 'package:my_subscriptions_app/core/widgets/app_widgets.dart';
import 'package:my_subscriptions_app/presentation/providers/app_state_scope.dart';
import 'package:my_subscriptions_app/presentation/screens/subscriptions/subscriptions_screen.dart';

class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final grouped = <String, List<Subscription>>{};

    for (final sub in app.activeSubscriptions) {
      final key = formatDate(sub.nextPaymentDate);
      grouped.putIfAbsent(key, () => []).add(sub);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Календарь', style: TextStyle(fontWeight: FontWeight.w900)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (grouped.isEmpty)
            const EmptyState(title: 'Календарь пуст', subtitle: 'Добавь активные подписки')
          else
            ...grouped.entries.map((entry) {
              final firstDate = entry.value.first.nextPaymentDate;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionHeader(
                    title: entry.key,
                    action: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        relativeDateLabel(firstDate),
                        style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                  ...entry.value.map(
                    (item) => AppCard(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: SubscriptionAvatar(subscription: item),
                        title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.w800)),
                        subtitle: Text(item.category),
                        trailing: Text(rub(item.price), style: const TextStyle(fontWeight: FontWeight.w900)),
                        onTap: () => openSubscriptionDetail(context, item),
                      ),
                    ),
                  ),
                ],
              );
            }),
        ],
      ),
    );
  }
}
