import 'package:flutter/material.dart';

import 'package:my_subscriptions_app/presentation/providers/app_state_scope.dart';
import 'package:my_subscriptions_app/core/constants/app_colors.dart';
import 'package:my_subscriptions_app/core/utils/dates.dart';
import 'package:my_subscriptions_app/core/utils/money.dart';
import 'package:my_subscriptions_app/core/widgets/app_widgets.dart';

class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Кошелёк', style: TextStyle(fontWeight: FontWeight.w900)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Баланс', style: TextStyle(color: AppColors.muted)),
                const SizedBox(height: 8),
                Text(rub(app.walletBalance), style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w900)),
                const SizedBox(height: 8),
                Text(
                  app.settings.autoTopUpEnabled
                      ? 'Автопополнение включено при балансе ниже ${rub(app.settings.autoTopUpThreshold)}'
                      : 'Автопополнение выключено',
                  style: const TextStyle(color: AppColors.muted),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(child: AppButton(text: 'Пополнить', icon: Icons.add, onPressed: () => _showTopUp(context))),
                    const SizedBox(width: 10),
                    Expanded(
                      child: AppButton(
                        text: 'Авто',
                        icon: Icons.autorenew,
                        isSecondary: true,
                        onPressed: () => _showAutoTopUp(context),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SectionHeader(title: 'Последние транзакции'),
          if (app.sortedTransactions.isEmpty)
            const EmptyState(title: 'Нет транзакций', subtitle: 'Операции появятся после пополнения или оплаты')
          else
            ...app.sortedTransactions.take(20).map(
                  (item) => AppCard(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: item.amount >= 0
                              ? AppColors.success.withOpacity(0.1)
                              : AppColors.danger.withOpacity(0.1),
                          child: Icon(
                            item.amount >= 0 ? Icons.arrow_downward : Icons.arrow_upward,
                            color: item.amount >= 0 ? AppColors.success : AppColors.danger,
                          ),
                        ),
                        const SizedBox(width: 12),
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

  void _showTopUp(BuildContext context) {
    final controller = TextEditingController(text: '3000');
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(context).viewInsets.bottom + 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Пополнить кошелёк', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Сумма'),
            ),
            const SizedBox(height: 12),
            const Text('Способ оплаты: демо-заглушка', style: TextStyle(color: AppColors.muted)),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: AppButton(
                text: 'Пополнить',
                onPressed: () async {
                  final amount = double.tryParse(controller.text.replaceAll(',', '.')) ?? 0;
                  await AppStateScope.of(context).topUpWallet(amount);
                  if (context.mounted) Navigator.pop(context);
                },
              ),
            ),
          ],
        ),
      ),
    ).whenComplete(controller.dispose);
  }

  void _showAutoTopUp(BuildContext context) {
    final app = AppStateScope.of(context);
    final thresholdController = TextEditingController(text: app.settings.autoTopUpThreshold.toStringAsFixed(0));
    final amountController = TextEditingController(text: app.settings.autoTopUpAmount.toStringAsFixed(0));
    bool enabled = app.settings.autoTopUpEnabled;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(context).viewInsets.bottom + 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Автопополнение', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
              const SizedBox(height: 12),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: enabled,
                onChanged: (value) => setSheetState(() => enabled = value),
                title: const Text('Включить автопополнение'),
              ),
              TextField(
                controller: thresholdController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Порог'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Сумма пополнения'),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: AppButton(
                  text: 'Сохранить',
                  onPressed: () async {
                    await AppStateScope.of(context).updateAutoTopUp(
                      enabled: enabled,
                      threshold: double.tryParse(thresholdController.text.replaceAll(',', '.')) ?? 1000,
                      amount: double.tryParse(amountController.text.replaceAll(',', '.')) ?? 3000,
                    );
                    if (context.mounted) Navigator.pop(context);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    ).whenComplete(() {
      thresholdController.dispose();
      amountController.dispose();
    });
  }
}
