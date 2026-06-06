import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../data/models/app_models.dart';
import '../../providers/app_state_scope.dart';
import '../subscription_detail/subscription_detail_screen.dart' as subscription_detail;

void openSubscriptionDetail(BuildContext context, Subscription subscription) {
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => subscription_detail.SubscriptionDetailScreen(
        subscriptionId: subscription.id,
      ),
    ),
  );
}

Future<void> showSubscriptionFormSheet(BuildContext context, {Subscription? subscription}) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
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
  late final TextEditingController queryController;

  @override
  void initState() {
    super.initState();
    queryController = TextEditingController();
  }

  @override
  void dispose() {
    queryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final source = showArchive ? app.archivedSubscriptions : app.activeSubscriptions;
    final normalizedQuery = query.trim().toLowerCase();
    final filtered = source
        .where((item) => item.title.toLowerCase().contains(normalizedQuery))
        .toList(growable: false);
    final theme = Theme.of(context);
    final addButtonBorder = theme.colorScheme.onSurface.withValues(
      alpha: theme.brightness == Brightness.dark ? 0.14 : 0.10,
    );

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        centerTitle: false,
        titleSpacing: 20,
        title: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Все под контролем',
              style: TextStyle(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.52),
                fontSize: 15.5,
                height: 1.12,
                fontWeight: FontWeight.w400,
                letterSpacing: -0.12,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Подписки',
              style: TextStyle(
                fontSize: 20,
                height: 1.08,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.35,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: OutlinedButton.icon(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: app.exportCsv()));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('CSV скопирован в буфер обмена')),
                );
              },
              icon: const Icon(Icons.file_upload_outlined, size: 19),
              label: const Text('Экспорт'),
              style: OutlinedButton.styleFrom(
                foregroundColor: theme.colorScheme.onSurface,
                side: BorderSide(color: addButtonBorder),
                padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        itemCount: 4 + (filtered.isEmpty ? 1 : filtered.length),
        itemBuilder: (context, index) {
          if (index == 0) {
            return TextField(
              controller: queryController,
              decoration: const InputDecoration(
                hintText: 'Поиск по названию',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) => setState(() => query = value),
            );
          }

          if (index == 1) {
            return const SizedBox(height: 14);
          }

          if (index == 2) {
            return _SubscriptionSegmentedSwitch(
              showArchive: showArchive,
              onChanged: (value) => setState(() => showArchive = value),
            );
          }

          if (index == 3) {
            return const SizedBox(height: 16);
          }

          if (filtered.isEmpty) {
            return EmptyState(
              title: showArchive ? 'Архив пуст' : 'Подписок нет',
              subtitle: showArchive ? 'Здесь появятся отменённые подписки' : 'Нажми + и добавь первую подписку',
            );
          }

          final item = filtered[index - 4];

          return RepaintBoundary(
            child: SubscriptionTile(
              subscription: item,
              onTap: () => openSubscriptionDetail(context, item),
            ),
          );
        },
      ),
    );
  }
}

class _SubscriptionSegmentedSwitch extends StatelessWidget {
  const _SubscriptionSegmentedSwitch({
    required this.showArchive,
    required this.onChanged,
  });

  final bool showArchive;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final borderColor = theme.colorScheme.onSurface.withValues(
      alpha: isDark ? 0.14 : 0.10,
    );
    final backgroundColor = isDark
        ? theme.colorScheme.surface.withValues(alpha: 0.92)
        : Colors.white;
    final selectedColor = isDark ? Colors.white : const Color(0xFF10100D);
    final inactiveColor = theme.colorScheme.onSurface.withValues(
      alpha: isDark ? 0.70 : 0.66,
    );

    return Container(
      height: 46,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            alignment: showArchive ? Alignment.centerRight : Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: selectedColor,
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: _SegmentedSwitchButton(
                  label: 'Активные',
                  selected: !showArchive,
                  activeTextColor: isDark ? const Color(0xFF10100D) : Colors.white,
                  inactiveTextColor: inactiveColor,
                  onTap: () => onChanged(false),
                ),
              ),
              Expanded(
                child: _SegmentedSwitchButton(
                  label: 'Архив',
                  selected: showArchive,
                  activeTextColor: isDark ? const Color(0xFF10100D) : Colors.white,
                  inactiveTextColor: inactiveColor,
                  onTap: () => onChanged(true),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SegmentedSwitchButton extends StatelessWidget {
  const _SegmentedSwitchButton({
    required this.label,
    required this.selected,
    required this.activeTextColor,
    required this.inactiveTextColor,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color activeTextColor;
  final Color inactiveTextColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedDefaultTextStyle(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        style: TextStyle(
          color: selected ? activeTextColor : inactiveTextColor,
          fontSize: 14.5,
          height: 1,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.1,
        ),
        child: Center(child: Text(label)),
      ),
    );
  }
}

Future<String?> _askCategoryName(BuildContext context) async {
  String draftName = '';

  final result = await showDialog<String>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Новая категория'),
      content: TextField(
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(
          labelText: 'Название',
          hintText: 'Например: спорт, ЖКХ, кредиты',
        ),
        onChanged: (value) => draftName = value,
        onSubmitted: (value) {
          final trimmed = value.trim();
          if (trimmed.isNotEmpty) {
            Navigator.of(dialogContext, rootNavigator: true).pop(trimmed);
          }
        },
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext, rootNavigator: true).pop(),
          child: const Text('Отмена'),
        ),
        FilledButton(
          onPressed: () {
            final trimmed = draftName.trim();
            if (trimmed.isNotEmpty) {
              Navigator.of(dialogContext, rootNavigator: true).pop(trimmed);
            }
          },
          child: const Text('Создать'),
        ),
      ],
    ),
  );

  // Даём Flutter полностью закрыть dialog-route перед обновлением AppStateScope.
  // Иначе при быстром notifyListeners() после Navigator.pop() можно получить
  // assert из framework.dart: _dependents.isEmpty.
  await Future<void>.delayed(const Duration(milliseconds: 180));

  final trimmed = result?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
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
  String? titleError;
  String? priceError;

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
    final title = titleController.text.trim();
    final description = descriptionController.text.trim();
    final priceText = priceController.text.trim();
    final parsedPrice = double.tryParse(priceText.replaceAll(',', '.'));

    final nextTitleError = title.isEmpty ? 'Введите название' : null;
    final nextPriceError = priceText.isEmpty
        ? 'Введите цену'
        : parsedPrice == null || parsedPrice <= 0
            ? 'Введите корректную цену'
            : null;

    if (nextTitleError != null || nextPriceError != null) {
      setState(() {
        titleError = nextTitleError;
        priceError = nextPriceError;
      });
      return;
    }

    final app = AppStateScope.of(context, listen: false);
    final selectedCategory = category.trim().isEmpty ? 'Другое' : category.trim();
    final selectedPeriod = period;
    final selectedNextDate = nextDate;
    final price = parsedPrice!;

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

  Future<void> createCategory() async {
    final name = await _askCategoryName(context);

    if (!mounted || name == null) return;

    final app = AppStateScope.of(context, listen: false);
    final saved = app.saveCategory(
      name: name,
      subscriptionIds: const <String>{},
    );

    if (!saved) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Такая категория уже есть')),
      );
      return;
    }

    if (!mounted) return;
    setState(() => category = name);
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
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      Icons.add_card_rounded,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.subscription == null ? 'Новая подписка' : 'Редактировать подписку',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            TextField(
              controller: titleController,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: 'Название',
                errorText: titleError,
              ),
              onChanged: (_) {
                if (titleError != null) {
                  setState(() => titleError = null);
                }
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descriptionController,
              decoration: const InputDecoration(labelText: 'Описание'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: priceController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                labelText: 'Цена',
                errorText: priceError,
              ),
              onChanged: (_) {
                if (priceError != null) {
                  setState(() => priceError = null);
                }
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: category,
              decoration: const InputDecoration(labelText: 'Категория'),
              items: categories.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
              onChanged: (value) => setState(() => category = value ?? category),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: createCategory,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Создать свою категорию'),
              ),
            ),
            const SizedBox(height: 4),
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
