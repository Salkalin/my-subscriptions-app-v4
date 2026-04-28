import 'package:flutter/material.dart';

import 'package:my_subscriptions_app/core/constants/app_colors.dart';
import 'package:my_subscriptions_app/core/utils/dates.dart';
import 'package:my_subscriptions_app/core/utils/money.dart';
import 'package:my_subscriptions_app/core/widgets/app_widgets.dart';
import 'package:my_subscriptions_app/data/models/app_models.dart';
import 'package:my_subscriptions_app/presentation/providers/app_state_scope.dart';
import 'package:my_subscriptions_app/presentation/screens/subscriptions/subscriptions_screen.dart';

class SubscriptionDetailScreen extends StatelessWidget {
  const SubscriptionDetailScreen({super.key, required this.subscriptionId});

  final String subscriptionId;

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final found = app.subscriptions.where((item) => item.id == subscriptionId).toList();
    final subscription = found.isEmpty ? null : found.first;

    if (subscription == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Подписка не найдена')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Детали', style: TextStyle(fontWeight: FontWeight.w900)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard(
            child: Column(
              children: [
                SubscriptionAvatar(subscription: subscription, size: 86),
                const SizedBox(height: 16),
                Text(subscription.title, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
                const SizedBox(height: 6),
                Text(subscription.category, style: const TextStyle(color: AppColors.muted)),
                if (subscription.description.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(subscription.description, textAlign: TextAlign.center),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            child: Column(
              children: [
                _DetailRow(label: 'Сумма', value: '${rub(subscription.price)} / ${periodLabel(subscription.period)}'),
                _DetailRow(label: 'Следующее списание', value: formatDate(subscription.nextPaymentDate)),
                _DetailRow(label: 'Когда', value: relativeDateLabel(subscription.nextPaymentDate)),
                _DetailRow(label: 'Статус', value: subscription.isActive ? 'Активна' : 'В архиве'),
                _DetailRow(label: 'Годовая сумма', value: rub(monthlyEquivalent(subscription.price, subscription.period) * 12)),
              ],
            ),
          ),
          const SizedBox(height: 18),
          if (subscription.isActive) ...[
            AppButton(
              text: 'Я уже оплатил',
              icon: Icons.check_circle_outline,
              onPressed: () async {
                await app.markAsPaid(subscription.id);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Оплата отмечена, дата сдвинута')),
                  );
                }
              },
            ),
            const SizedBox(height: 10),
            AppButton(
              text: 'Редактировать',
              icon: Icons.edit_outlined,
              isSecondary: true,
              onPressed: () => showSubscriptionFormSheet(context, subscription: subscription),
            ),
            const SizedBox(height: 10),
            AppButton(
              text: 'Отменить в архив',
              icon: Icons.archive_outlined,
              isSecondary: true,
              isDanger: true,
              onPressed: () async {
                await app.archiveSubscription(subscription.id);
                if (context.mounted) Navigator.pop(context);
              },
            ),
          ] else ...[
            AppButton(
              text: 'Вернуть из архива',
              icon: Icons.restore,
              onPressed: () async {
                await app.restoreSubscription(subscription.id);
                if (context.mounted) Navigator.pop(context);
              },
            ),
          ],
          const SizedBox(height: 10),
          AppButton(
            text: 'Удалить полностью',
            icon: Icons.delete_outline,
            isSecondary: true,
            isDanger: true,
            onPressed: () => _confirmDelete(context, app, subscription),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, dynamic app, Subscription subscription) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Удалить подписку?'),
        content: Text('Подписка ${subscription.title} будет удалена полностью.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Отмена')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Удалить')),
        ],
      ),
    );

    if (ok == true) {
      await app.deleteSubscription(subscription.id);
      if (context.mounted) Navigator.pop(context);
    }
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(child: Text(label, style: const TextStyle(color: AppColors.muted))),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}
