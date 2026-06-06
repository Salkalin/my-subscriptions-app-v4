import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../data/models/app_models.dart';
import '../../providers/app_state_scope.dart';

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
            fontSize: 20,
            fontWeight: FontWeight.w700,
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
                    fontWeight: FontWeight.w700,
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
              onPressed: () => _confirmMarkAsPaid(context, app, subscription),
            ),
            const SizedBox(height: 10),
            AppButton(
              text: 'Редактировать',
              icon: Icons.edit_outlined,
              isSecondary: true,
              onPressed: () => _showSubscriptionEditSheet(context, subscription),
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

  Future<void> _confirmMarkAsPaid(
    BuildContext context,
    dynamic app,
    Subscription subscription,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Отметить оплату?'),
        content: Text(
          'Мы сохраним отметку «${subscription.title} оплачено» в истории и перенесём следующую дату списания. Баланс кошелька не изменится.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Подтвердить'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final action = await app.markAsPaid(subscription.id);
    if (!context.mounted || action == null) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Оплата сохранена, дата сдвинута'),
        action: SnackBarAction(
          label: 'Отменить',
          onPressed: () {
            app.undoMarkedPayment(action);
          },
        ),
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


Future<void> _showSubscriptionEditSheet(
  BuildContext context,
  Subscription subscription,
) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _SubscriptionDetailEditSheet(subscription: subscription),
  );
}

class _SubscriptionDetailEditSheet extends StatefulWidget {
  const _SubscriptionDetailEditSheet({required this.subscription});

  final Subscription subscription;

  @override
  State<_SubscriptionDetailEditSheet> createState() =>
      _SubscriptionDetailEditSheetState();
}

class _SubscriptionDetailEditSheetState
    extends State<_SubscriptionDetailEditSheet> {
  late final TextEditingController titleController;
  late final TextEditingController descriptionController;
  late final TextEditingController priceController;
  late String category;
  late String period;
  late DateTime nextDate;

  @override
  void initState() {
    super.initState();
    final sub = widget.subscription;
    titleController = TextEditingController(text: sub.title);
    descriptionController = TextEditingController(text: sub.description);
    priceController = TextEditingController(text: sub.price.toStringAsFixed(0));
    category = sub.category;
    period = sub.period;
    nextDate = sub.nextPaymentDate;
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    priceController.dispose();
    super.dispose();
  }

  Future<void> save() async {
    final app = AppStateScope.of(context, listen: false);

    final title = titleController.text.trim();
    final description = descriptionController.text.trim();
    final price =
        double.tryParse(priceController.text.trim().replaceAll(',', '.')) ?? 0;
    final selectedCategory = category.trim().isEmpty ? 'Другое' : category.trim();
    final selectedPeriod = period;
    final selectedNextDate = nextDate;

    if (title.isEmpty || price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Введите название и корректную цену')),
      );
      return;
    }

    FocusScope.of(context).unfocus();

    if (mounted) {
      Navigator.pop(context);
    }

    await app.updateSubscription(
      widget.subscription.copyWith(
        title: title,
        description: description,
        category: selectedCategory,
        price: price,
        period: selectedPeriod,
        nextPaymentDate: selectedNextDate,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final categories = app.categoryNames.isEmpty
        ? <String>['Другое']
        : app.categoryNames;

    if (!categories.contains(category)) {
      category = categories.first;
    }

    final bottom = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      child: Container(
        padding: EdgeInsets.fromLTRB(16, 12, 16, bottom + 16),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Редактировать подписку',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 16),
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: 'Название'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descriptionController,
              decoration: const InputDecoration(labelText: 'Описание'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Цена'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: category,
              decoration: const InputDecoration(labelText: 'Категория'),
              items: categories
                  .map((item) => DropdownMenuItem(value: item, child: Text(item)))
                  .toList(),
              onChanged: (value) => setState(() => category = value ?? category),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: period,
              decoration: const InputDecoration(labelText: 'Период'),
              items: const [
                DropdownMenuItem(value: 'monthly', child: Text('Месяц')),
                DropdownMenuItem(value: 'yearly', child: Text('Год')),
                DropdownMenuItem(value: 'weekly', child: Text('Неделя')),
              ],
              onChanged: (value) => setState(() => period = value ?? period),
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Следующее списание'),
              subtitle: Text('${nextDate.day}.${nextDate.month}.${nextDate.year}'),
              trailing: const Icon(Icons.calendar_month_outlined),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  locale: const Locale('ru', 'RU'),
                  helpText: 'Выберите дату списания',
                  cancelText: 'Отмена',
                  confirmText: 'Готово',
                  initialDate: nextDate,
                  firstDate: DateTime.now().subtract(const Duration(days: 365)),
                  lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
                );
                if (picked != null) {
                  setState(() => nextDate = picked);
                }
              },
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: save,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.orange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'Сохранить',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
            ],
          ),
        ),
      ),
    );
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
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
