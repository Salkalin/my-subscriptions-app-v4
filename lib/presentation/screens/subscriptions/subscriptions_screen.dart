import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../data/models/app_models.dart';
import '../../providers/app_state_scope.dart';
import '../subscription_detail/subscription_detail_screen.dart';

void openSubscriptionDetail(BuildContext context, Subscription subscription) {
  Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => SubscriptionDetailScreen(subscriptionId: subscription.id)),
  );
}

Future<void> showSubscriptionFormSheet(BuildContext context, {Subscription? subscription}) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _SubscriptionFormSheet(subscription: subscription),
  );
}

class SubscriptionsScreen extends StatefulWidget {
  const SubscriptionsScreen({super.key});

  @override
  State<SubscriptionsScreen> createState() => _SubscriptionsScreenState();
}

class _SubscriptionsScreenState extends State<SubscriptionsScreen> {
  String query = '';
  bool showArchive = false;

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final source = showArchive ? app.archivedSubscriptions : app.activeSubscriptions;
    final filtered = source
        .where((item) => item.title.toLowerCase().contains(query.toLowerCase().trim()))
        .toList();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Подписки', style: TextStyle(fontWeight: FontWeight.w900)),
        actions: [
          IconButton(
            onPressed: () => showSubscriptionFormSheet(context),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            decoration: const InputDecoration(
              hintText: 'Поиск по названию',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (value) => setState(() => query = value),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  selected: !showArchive,
                  label: const Center(child: Text('Активные')),
                  onSelected: (_) => setState(() => showArchive = false),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ChoiceChip(
                  selected: showArchive,
                  label: const Center(child: Text('Архив')),
                  onSelected: (_) => setState(() => showArchive = true),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (filtered.isEmpty)
            EmptyState(
              title: showArchive ? 'Архив пуст' : 'Подписок нет',
              subtitle: showArchive ? 'Здесь появятся отменённые подписки' : 'Нажми + и добавь первую подписку',
            )
          else
            ...filtered.map(
              (item) => SubscriptionTile(
                subscription: item,
                onTap: () => openSubscriptionDetail(context, item),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showSubscriptionFormSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('Добавить'),
      ),
    );
  }
}

class _SubscriptionFormSheet extends StatefulWidget {
  const _SubscriptionFormSheet({this.subscription});

  final Subscription? subscription;

  @override
  State<_SubscriptionFormSheet> createState() => _SubscriptionFormSheetState();
}

class _SubscriptionFormSheetState extends State<_SubscriptionFormSheet> {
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
    titleController = TextEditingController(text: sub?.title ?? '');
    descriptionController = TextEditingController(text: sub?.description ?? '');
    priceController = TextEditingController(text: sub == null ? '' : sub.price.toStringAsFixed(0));
    category = sub?.category ?? 'Другое';
    period = sub?.period ?? 'monthly';
    nextDate = sub?.nextPaymentDate ?? DateTime.now().add(const Duration(days: 7));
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

    if (widget.subscription == null) {
      await app.addSubscription(
        title: title,
        description: description,
        category: selectedCategory,
        price: price,
        period: selectedPeriod,
        nextPaymentDate: selectedNextDate,
      );
    } else {
      await app.updateSubscription(
        widget.subscription!.copyWith(
          title: title,
          description: description,
          category: selectedCategory,
          price: price,
          period: selectedPeriod,
          nextPaymentDate: selectedNextDate,
        ),
      );
    }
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

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, bottom + 16),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.subscription == null ? 'Новая подписка' : 'Редактировать подписку',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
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
              items: categories.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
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
                  initialDate: nextDate,
                  firstDate: DateTime.now().subtract(const Duration(days: 365)),
                  lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
                );
                if (picked != null) setState(() => nextDate = picked);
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
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text(
                  'Сохранить',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
