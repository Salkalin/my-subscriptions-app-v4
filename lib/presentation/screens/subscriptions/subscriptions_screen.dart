import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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


String _periodLabel(String value) {
  switch (value) {
    case 'weekly':
      return 'Неделя';
    case 'quarterly':
      return '3 месяца';
    case 'halfYear':
      return '6 месяцев';
    case 'yearly':
      return 'Год';
    case 'monthly':
    default:
      return 'Месяц';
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


  Future<void> pickCategory(List<String> categories) async {
    FocusScope.of(context).unfocus();

    final selected = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _CategoryPickerSheet(
        categories: categories,
        selectedCategory: category,
      ),
    );

    if (!mounted || selected == null) return;
    setState(() => category = selected);
  }

  Future<void> pickPeriod() async {
    FocusScope.of(context).unfocus();

    final selected = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _PeriodPickerSheet(selectedPeriod: period),
    );

    if (!mounted || selected == null) return;
    setState(() => period = selected);
  }

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final categories = app.categoryNames.isEmpty
        ? <String>['Другое']
        : app.categoryNames;

    if (!categories.contains(category)) {
      category = categories.first;
    }

    final bottom = MediaQuery.of(context).viewInsets.bottom;
    final fieldFill = theme.brightness == Brightness.dark
        ? colorScheme.surfaceContainerHighest.withValues(alpha: 0.28)
        : const Color(0xFFEFEFEE);
    final muted = colorScheme.onSurface.withValues(alpha: 0.48);
    final divider = colorScheme.onSurface.withValues(alpha: 0.08);
    final accent = colorScheme.primary;

    InputDecoration fieldDecoration(String hint, {String? errorText}) {
      return InputDecoration(
        hintText: hint,
        errorText: errorText,
        filled: true,
        fillColor: fieldFill,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        hintStyle: TextStyle(
          color: muted,
          fontSize: 15.5,
          fontWeight: FontWeight.w500,
          letterSpacing: -0.12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: accent, width: 1.35),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: colorScheme.error.withValues(alpha: 0.55)),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colorScheme.error.withValues(alpha: 0.75), width: 1.35),
        ),
      );
    }

    InputDecoration selectDecoration() {
      return InputDecoration(
        filled: true,
        fillColor: fieldFill,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: accent, width: 1.35),
        ),
      );
    }

    final safeBottom = MediaQuery.of(context).padding.bottom;

    return Container(
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 12, 16, bottom + safeBottom + 16),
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
                    color: colorScheme.onSurface.withValues(alpha: 0.12),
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
                      color: accent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      Icons.add_box_rounded,
                      color: accent,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.subscription == null ? 'Новая подписка' : 'Редактировать подписку',
                      style: TextStyle(
                        color: colorScheme.onSurface,
                        fontSize: 20,
                        height: 1.08,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.35,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: titleController,
                textInputAction: TextInputAction.next,
                decoration: fieldDecoration('Название', errorText: titleError),
                onChanged: (_) {
                  if (titleError != null) {
                    setState(() => titleError = null);
                  }
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descriptionController,
                decoration: fieldDecoration('Описание'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: priceController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                textInputAction: TextInputAction.done,
                decoration: fieldDecoration('Цена', errorText: priceError),
                onChanged: (_) {
                  if (priceError != null) {
                    setState(() => priceError = null);
                  }
                },
              ),
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.only(left: 6, bottom: 8),
                child: Text(
                  'Категория',
                  style: TextStyle(
                    color: muted,
                    fontSize: 12.5,
                    height: 1,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.08,
                  ),
                ),
              ),
              InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => pickCategory(categories),
                child: InputDecorator(
                  decoration: selectDecoration(),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          category,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: colorScheme.onSurface,
                            fontSize: 16,
                            height: 1.1,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.18,
                          ),
                        ),
                      ),
                      Icon(Icons.keyboard_arrow_down_rounded, color: muted),
                    ],
                  ),
                ),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: createCategory,
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Создать свою категорию'),
                  style: TextButton.styleFrom(
                    foregroundColor: accent,
                    textStyle: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.14,
                    ),
                    padding: const EdgeInsets.fromLTRB(2, 8, 8, 8),
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Padding(
                padding: const EdgeInsets.only(left: 6, bottom: 8),
                child: Text(
                  'Период',
                  style: TextStyle(
                    color: muted,
                    fontSize: 12.5,
                    height: 1,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.08,
                  ),
                ),
              ),
              InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: pickPeriod,
                child: InputDecorator(
                  decoration: selectDecoration(),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _periodLabel(period),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: colorScheme.onSurface,
                            fontSize: 16,
                            height: 1.1,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.18,
                          ),
                        ),
                      ),
                      Icon(Icons.keyboard_arrow_down_rounded, color: muted),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Divider(height: 1, thickness: 1, color: divider),
              const SizedBox(height: 14),
              InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () async {
                  FocusScope.of(context).unfocus();
                  final picked = await showModalBottomSheet<DateTime>(
                    context: context,
                    isScrollControlled: true,
                    useSafeArea: true,
                    backgroundColor: Colors.transparent,
                    builder: (_) => _NextPaymentDatePickerSheet(initialDate: nextDate),
                  );
                  if (!mounted || picked == null) return;
                  setState(() => nextDate = picked);
                },
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Следующее списание',
                            style: TextStyle(
                              color: colorScheme.onSurface,
                              fontSize: 16,
                              height: 1.12,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.22,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            '${nextDate.day}.${nextDate.month}.${nextDate.year}',
                            style: TextStyle(
                              color: muted,
                              fontSize: 14.5,
                              height: 1.08,
                              fontWeight: FontWeight.w500,
                              letterSpacing: -0.10,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        Icons.calendar_month_rounded,
                        color: accent,
                        size: 22,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: save,
                  style: FilledButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    textStyle: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.12,
                    ),
                  ),
                  child: const Text('Сохранить'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


class _NextPaymentDatePickerSheet extends StatefulWidget {
  const _NextPaymentDatePickerSheet({required this.initialDate});

  final DateTime initialDate;

  @override
  State<_NextPaymentDatePickerSheet> createState() => _NextPaymentDatePickerSheetState();
}

class _NextPaymentDatePickerSheetState extends State<_NextPaymentDatePickerSheet> {
  late DateTime selectedDate;
  late DateTime visibleMonth;

  static const List<String> _monthNames = [
    'январь',
    'февраль',
    'март',
    'апрель',
    'май',
    'июнь',
    'июль',
    'август',
    'сентябрь',
    'октябрь',
    'ноябрь',
    'декабрь',
  ];

  static const List<String> _shortWeekdays = ['п', 'в', 'с', 'ч', 'п', 'с', 'в'];

  @override
  void initState() {
    super.initState();
    selectedDate = DateTime(
      widget.initialDate.year,
      widget.initialDate.month,
      widget.initialDate.day,
    );
    visibleMonth = DateTime(selectedDate.year, selectedDate.month);
  }

  String get _headerDateText {
    final weekdays = ['пн', 'вт', 'ср', 'чт', 'пт', 'сб', 'вс'];
    final month = _monthNames[selectedDate.month - 1].substring(0, 3);
    return '${weekdays[selectedDate.weekday - 1]}, ${selectedDate.day} $month.';
  }

  void _changeMonth(int offset) {
    setState(() {
      visibleMonth = DateTime(visibleMonth.year, visibleMonth.month + offset);
    });
  }

  List<Widget> _buildCalendarDays(ColorScheme colorScheme, Color accent) {
    final firstDay = DateTime(visibleMonth.year, visibleMonth.month, 1);
    final daysInMonth = DateTime(visibleMonth.year, visibleMonth.month + 1, 0).day;
    final leadingEmptyCells = firstDay.weekday - 1;
    final totalCells = leadingEmptyCells + daysInMonth;
    final rowCount = (totalCells / 7).ceil();
    final cellCount = rowCount * 7;

    return List<Widget>.generate(cellCount, (index) {
      final dayNumber = index - leadingEmptyCells + 1;
      if (dayNumber < 1 || dayNumber > daysInMonth) {
        return const SizedBox(height: 38);
      }

      final date = DateTime(visibleMonth.year, visibleMonth.month, dayNumber);
      final isSelected = date.year == selectedDate.year &&
          date.month == selectedDate.month &&
          date.day == selectedDate.day;
      final today = DateTime.now();
      final isToday = date.year == today.year && date.month == today.month && date.day == today.day;

      final textColor = isSelected
          ? Colors.white
          : isToday
              ? accent
              : colorScheme.onSurface;

      return Center(
        child: InkWell(
          borderRadius: BorderRadius.circular(99),
          onTap: () => setState(() => selectedDate = date),
          child: Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isSelected ? accent : Colors.transparent,
              shape: BoxShape.circle,
              border: isToday && !isSelected ? Border.all(color: accent, width: 1.2) : null,
            ),
            child: Text(
              '$dayNumber',
              style: TextStyle(
                color: textColor,
                fontSize: 14.5,
                height: 1,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.12,
              ),
            ),
          ),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final accent = colorScheme.primary;
    final muted = colorScheme.onSurface.withValues(alpha: 0.48);
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    final safeBottom = MediaQuery.of(context).padding.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(0, 10, 0, bottom + safeBottom + 12),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: colorScheme.onSurface.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.10),
              border: Border(
                bottom: BorderSide(color: colorScheme.onSurface.withValues(alpha: 0.06)),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Выберите дату списания',
                  style: TextStyle(
                    color: accent,
                    fontSize: 14,
                    height: 1.1,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.12,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _headerDateText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: colorScheme.onSurface,
                          fontSize: 25.5,
                          height: 1,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.65,
                        ),
                      ),
                    ),
                    Icon(Icons.edit_rounded, color: accent, size: 21),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${_monthNames[visibleMonth.month - 1]} ${visibleMonth.year} г.',
                    style: TextStyle(
                      color: colorScheme.onSurface,
                      fontSize: 16,
                      height: 1.1,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.22,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => _changeMonth(-1),
                  icon: Icon(Icons.chevron_left_rounded, color: muted, size: 28),
                  visualDensity: VisualDensity.compact,
                ),
                IconButton(
                  onPressed: () => _changeMonth(1),
                  icon: Icon(Icons.chevron_right_rounded, color: muted, size: 28),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: GridView.count(
              crossAxisCount: 7,
              childAspectRatio: 1.35,
              mainAxisSpacing: 2,
              crossAxisSpacing: 4,
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: _shortWeekdays
                  .map(
                    (item) => Center(
                      child: Text(
                        item,
                        style: TextStyle(
                          color: muted,
                          fontSize: 13.5,
                          height: 1,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.08,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 2, 20, 0),
            child: GridView.count(
              crossAxisCount: 7,
              childAspectRatio: 1.08,
              mainAxisSpacing: 2,
              crossAxisSpacing: 4,
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: _buildCalendarDays(colorScheme, accent),
            ),
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: TextButton.styleFrom(
                    foregroundColor: accent,
                    textStyle: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.12,
                    ),
                  ),
                  child: const Text('Отмена'),
                ),
                const SizedBox(width: 18),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(selectedDate),
                  style: TextButton.styleFrom(
                    foregroundColor: accent,
                    textStyle: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.12,
                    ),
                  ),
                  child: const Text('Готово'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


class _PeriodPickerSheet extends StatelessWidget {
  const _PeriodPickerSheet({required this.selectedPeriod});

  final String selectedPeriod;

  static const List<String> _periods = [
    'weekly',
    'monthly',
    'quarterly',
    'halfYear',
    'yearly',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    final safeBottom = MediaQuery.of(context).padding.bottom;
    final accent = theme.colorScheme.primary;

    return Container(
      padding: EdgeInsets.fromLTRB(20, 12, 20, bottom + safeBottom + 18),
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: colorScheme.onSurface.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 22),
            Text(
              'Период списания',
              style: TextStyle(
                color: colorScheme.onSurface,
                fontSize: 20,
                height: 1.08,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.35,
              ),
            ),
            const SizedBox(height: 18),
            ..._periods.map(
              (value) => _PeriodOptionRow(
                title: _periodLabel(value),
                selected: value == selectedPeriod,
                onTap: () => Navigator.of(context).pop(value),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
    );
  }
}

class _PeriodOptionRow extends StatelessWidget {
  const _PeriodOptionRow({
    required this.title,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = theme.colorScheme.primary;

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: selected ? accent : theme.colorScheme.onSurface,
                  fontSize: 16,
                  height: 1.08,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.18,
                ),
              ),
            ),
            if (selected)
              Icon(
                Icons.check_rounded,
                color: accent,
                size: 24,
              ),
          ],
        ),
      ),
    );
  }
}

class _CategoryPickerSheet extends StatefulWidget {
  const _CategoryPickerSheet({
    required this.categories,
    required this.selectedCategory,
  });

  final List<String> categories;
  final String selectedCategory;

  @override
  State<_CategoryPickerSheet> createState() => _CategoryPickerSheetState();
}

class _CategoryPickerSheetState extends State<_CategoryPickerSheet> {
  late final TextEditingController searchController;
  String query = '';

  @override
  void initState() {
    super.initState();
    searchController = TextEditingController();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  IconData iconForCategory(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('работ') || lower.contains('офис') || lower.contains('business')) {
      return Icons.work_rounded;
    }
    if (lower.contains('музык') || lower.contains('spotify')) {
      return Icons.music_note_rounded;
    }
    if (lower.contains('сервис') || lower.contains('софт') || lower.contains('ai')) {
      return Icons.settings_rounded;
    }
    if (lower.contains('здоров') || lower.contains('фитнес') || lower.contains('спорт')) {
      return Icons.favorite_rounded;
    }
    if (lower.contains('развлеч') || lower.contains('кино') || lower.contains('netflix')) {
      return Icons.theater_comedy_rounded;
    }
    if (lower.contains('другое') || lower.contains('прочее')) {
      return Icons.widgets_rounded;
    }
    return Icons.apps_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    final safeBottom = MediaQuery.of(context).padding.bottom;
    final accent = colorScheme.primary;
    final muted = colorScheme.onSurface.withValues(alpha: 0.48);
    final fieldFill = theme.brightness == Brightness.dark
        ? colorScheme.surfaceContainerHighest.withValues(alpha: 0.28)
        : const Color(0xFFEFEFEE);
    final normalizedQuery = query.trim().toLowerCase();
    final filteredCategories = widget.categories
        .where((item) => item.toLowerCase().contains(normalizedQuery))
        .toList(growable: false);

    return Container(
      padding: EdgeInsets.fromLTRB(20, 12, 20, bottom + safeBottom + 18),
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: colorScheme.onSurface.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 22),
            Text(
              'Категория',
              style: TextStyle(
                color: colorScheme.onSurface,
                fontSize: 20,
                height: 1.08,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.35,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: searchController,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Найти сервис...',
                prefixIcon: Icon(Icons.search_rounded, color: muted, size: 23),
                filled: true,
                fillColor: fieldFill,
                contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
                hintStyle: TextStyle(
                  color: muted,
                  fontSize: 15.5,
                  fontWeight: FontWeight.w500,
                  letterSpacing: -0.12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: accent, width: 1.35),
                ),
              ),
              onChanged: (value) => setState(() => query = value),
            ),
            const SizedBox(height: 18),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 410),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: filteredCategories.isEmpty
                      ? [
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 22),
                            child: Center(
                              child: Text(
                                'Категория не найдена',
                                style: TextStyle(
                                  color: muted,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: -0.12,
                                ),
                              ),
                            ),
                          ),
                        ]
                      : filteredCategories
                          .map(
                            (item) => _CategoryOptionRow(
                              title: item,
                              icon: iconForCategory(item),
                              selected: item == widget.selectedCategory,
                              onTap: () => Navigator.of(context).pop(item),
                            ),
                          )
                          .toList(),
                ),
              ),
            ),
          ],
        ),
    );
  }
}

class _CategoryOptionRow extends StatelessWidget {
  const _CategoryOptionRow({
    required this.title,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = theme.colorScheme.primary;

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, color: accent, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: selected ? accent : theme.colorScheme.onSurface,
                  fontSize: 16,
                  height: 1.08,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.18,
                ),
              ),
            ),
            if (selected)
              Icon(
                Icons.check_rounded,
                color: accent,
                size: 24,
              ),
          ],
        ),
      ),
    );
  }
}
