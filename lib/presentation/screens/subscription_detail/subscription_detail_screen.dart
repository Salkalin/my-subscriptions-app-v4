import 'package:flutter/material.dart';

import '../../../core/utils/dates.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../data/models/app_models.dart';
import '../../providers/app_state_scope.dart';
import '../subscriptions/subscriptions_screen.dart';

class SubscriptionDetailScreen extends StatelessWidget {
  const SubscriptionDetailScreen({super.key, required this.subscriptionId});

  final String subscriptionId;

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final found = app.subscriptions.where((item) => item.id == subscriptionId).toList();
    final subscription = found.isEmpty ? null : found.first;

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final primaryTextColor = colorScheme.onSurface;
    final secondaryTextColor = colorScheme.onSurface.withValues(
      alpha: isDark ? 0.78 : 0.68,
    );

    if (subscription == null) {
      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(),
        body: Center(
          child: Text(
            'Подписка не найдена',
            style: TextStyle(color: primaryTextColor, fontWeight: FontWeight.w700),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Детали',
          style: TextStyle(
            color: primaryTextColor,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard(
            child: Column(
              children: [
                SubscriptionAvatar(subscription: subscription, size: 86),
                const SizedBox(height: 16),
                Text(
                  subscription.title,
                  style: TextStyle(
                    color: primaryTextColor,
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  subscription.category,
                  style: TextStyle(
                    color: secondaryTextColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (subscription.description.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    subscription.description,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: secondaryTextColor,
                      fontWeight: FontWeight.w500,
                      height: 1.35,
                    ),
                  ),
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
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final primaryTextColor = colorScheme.onSurface;
    final secondaryTextColor = colorScheme.onSurface.withValues(
      alpha: isDark ? 0.76 : 0.64,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: secondaryTextColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              color: primaryTextColor,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}
