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

  Future<void> _showTopUp(BuildContext context) async {
    final app = AppStateScope.of(context, listen: false);

    final amount = await showModalBottomSheet<double>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => const _TopUpSheet(),
    );

    if (amount == null) return;

    await app.topUpWallet(amount);
  }

  Future<void> _showAutoTopUp(BuildContext context) async {
    final app = AppStateScope.of(context, listen: false);

    final result = await showModalBottomSheet<_AutoTopUpFormData>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => _AutoTopUpSheet(
        enabled: app.settings.autoTopUpEnabled,
        threshold: app.settings.autoTopUpThreshold,
        amount: app.settings.autoTopUpAmount,
      ),
    );

    if (result == null) return;

    await app.updateAutoTopUp(
      enabled: result.enabled,
      threshold: result.threshold,
      amount: result.amount,
    );
  }
}

double? _parseMoney(String value) {
  final normalized = value.trim().replaceAll(' ', '').replaceAll(',', '.');
  final number = double.tryParse(normalized);

  if (number == null || number <= 0 || !number.isFinite) {
    return null;
  }

  return number;
}

class _TopUpSheet extends StatefulWidget {
  const _TopUpSheet();

  @override
  State<_TopUpSheet> createState() => _TopUpSheetState();
}

class _TopUpSheetState extends State<_TopUpSheet> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: '3000');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Пополнить кошелёк',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Сумма'),
          ),
          const SizedBox(height: 12),
          const Text(
            'Способ оплаты: демо-заглушка',
            style: TextStyle(color: AppColors.muted),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: AppButton(
              text: 'Пополнить',
              onPressed: () {
                final amount = _parseMoney(_controller.text);

                if (amount == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Введите корректную сумму')),
                  );
                  return;
                }

                FocusScope.of(context).unfocus();
                Navigator.of(context).pop(amount);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _AutoTopUpSheet extends StatefulWidget {
  const _AutoTopUpSheet({
    required this.enabled,
    required this.threshold,
    required this.amount,
  });

  final bool enabled;
  final double threshold;
  final double amount;

  @override
  State<_AutoTopUpSheet> createState() => _AutoTopUpSheetState();
}

class _AutoTopUpSheetState extends State<_AutoTopUpSheet> {
  late bool _enabled;
  late final TextEditingController _thresholdController;
  late final TextEditingController _amountController;

  @override
  void initState() {
    super.initState();
    _enabled = widget.enabled;
    _thresholdController = TextEditingController(text: widget.threshold.toStringAsFixed(0));
    _amountController = TextEditingController(text: widget.amount.toStringAsFixed(0));
  }

  @override
  void dispose() {
    _thresholdController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Автопополнение',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _enabled,
            onChanged: (value) {
              setState(() {
                _enabled = value;
              });
            },
            title: const Text('Включить автопополнение'),
          ),
          TextField(
            controller: _thresholdController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Порог'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _amountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Сумма пополнения'),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: AppButton(
              text: 'Сохранить',
              onPressed: () {
                final threshold = _parseMoney(_thresholdController.text);
                final amount = _parseMoney(_amountController.text);

                if (threshold == null || amount == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Введите корректные суммы')),
                  );
                  return;
                }

                FocusScope.of(context).unfocus();
                Navigator.of(context).pop(
                  _AutoTopUpFormData(
                    enabled: _enabled,
                    threshold: threshold,
                    amount: amount,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _AutoTopUpFormData {
  const _AutoTopUpFormData({
    required this.enabled,
    required this.threshold,
    required this.amount,
  });

  final bool enabled;
  final double threshold;
  final double amount;
}
