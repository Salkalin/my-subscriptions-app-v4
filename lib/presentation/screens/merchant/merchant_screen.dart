import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:my_subscriptions_app/presentation/providers/app_state_scope.dart';
import 'package:my_subscriptions_app/core/constants/app_colors.dart';
import 'package:my_subscriptions_app/core/utils/dates.dart';
import 'package:my_subscriptions_app/core/utils/money.dart';
import 'package:my_subscriptions_app/core/widgets/app_widgets.dart';

class MerchantScreen extends StatelessWidget {
  const MerchantScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final totalEarned = app.merchantSubscriptions.fold<double>(0, (sum, item) => sum + item.earned);
    final subscribers = app.merchantSubscriptions.fold<int>(0, (sum, item) => sum + item.subscribers);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Свои подписки', style: TextStyle(fontWeight: FontWeight.w900)),
        actions: [
          IconButton(onPressed: () => _showCreate(context), icon: const Icon(Icons.add)),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Подписчиков', style: TextStyle(color: AppColors.muted)),
                      const SizedBox(height: 8),
                      Text('$subscribers', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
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
                      const Text('Заработано', style: TextStyle(color: AppColors.muted)),
                      const SizedBox(height: 8),
                      Text(rub(totalEarned), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SectionHeader(title: 'Мои продукты'),
          if (app.merchantSubscriptions.isEmpty)
            const EmptyState(title: 'Пока пусто', subtitle: 'Создай свою первую подписку')
          else
            ...app.merchantSubscriptions.map(
              (item) => AppCard(
                margin: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 4),
                    Text(item.description, style: const TextStyle(color: AppColors.muted)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: Text('${rub(item.price)} / ${periodLabel(item.period)}')),
                        Text('${item.subscribers} подписч.', style: const TextStyle(color: AppColors.muted)),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: AppButton(
                            text: 'Ссылка',
                            isSecondary: true,
                            icon: Icons.link,
                            onPressed: () {
                              final link = 'https://demo.local/subscribe/${item.id}';
                              Clipboard.setData(ClipboardData(text: link));
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Ссылка-заглушка скопирована')),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: AppButton(
                            text: 'Вывод',
                            icon: Icons.payments_outlined,
                            onPressed: () async {
                              final ok = await app.withdrawMerchantMoney(item.id);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(ok ? 'Деньги выведены на кошелёк' : 'Минимальная сумма вывода 100 ₽'),
                                  ),
                                );
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreate(context),
        icon: const Icon(Icons.add),
        label: const Text('Создать'),
      ),
    );
  }

  void _showCreate(BuildContext context) {
    final title = TextEditingController();
    final description = TextEditingController();
    final price = TextEditingController();
    String period = 'monthly';

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(context).viewInsets.bottom + 16),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Создать подписку', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
                const SizedBox(height: 16),
                TextField(controller: title, decoration: const InputDecoration(labelText: 'Название')),
                const SizedBox(height: 12),
                TextField(controller: description, decoration: const InputDecoration(labelText: 'Описание')),
                const SizedBox(height: 12),
                TextField(
                  controller: price,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Цена'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: period,
                  decoration: const InputDecoration(labelText: 'Период'),
                  items: const [
                    DropdownMenuItem(value: 'monthly', child: Text('Месяц')),
                    DropdownMenuItem(value: 'yearly', child: Text('Год')),
                    DropdownMenuItem(value: 'weekly', child: Text('Неделя')),
                  ],
                  onChanged: (value) => setSheetState(() => period = value ?? period),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: AppButton(
                    text: 'Создать',
                    onPressed: () async {
                      final amount = double.tryParse(price.text.replaceAll(',', '.')) ?? 0;
                      if (title.text.trim().isEmpty || amount <= 0) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Введите название и цену')),
                        );
                        return;
                      }

                      await AppStateScope.of(context).addMerchantSubscription(
                        title: title.text.trim(),
                        description: description.text.trim(),
                        price: amount,
                        period: period,
                      );

                      if (context.mounted) Navigator.pop(context);
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ).whenComplete(() {
      title.dispose();
      description.dispose();
      price.dispose();
    });
  }
}
