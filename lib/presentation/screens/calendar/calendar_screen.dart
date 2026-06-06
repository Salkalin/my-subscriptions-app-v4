import 'package:flutter/material.dart';

import '../../../data/models/app_models.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../providers/app_state_scope.dart';
import '../subscriptions/subscriptions_screen.dart';

enum _CalendarViewMode { list, month }

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  _CalendarViewMode viewMode = _CalendarViewMode.list;
  late DateTime focusedMonth;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    focusedMonth = DateTime(now.year, now.month);
  }

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final subscriptions = app.activeSubscriptions;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        centerTitle: false,
        title: const Text(
          'Календарь',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _CalendarViewSwitch(
            mode: viewMode,
            onChanged: (mode) => setState(() => viewMode = mode),
          ),
          const SizedBox(height: 16),
          if (subscriptions.isEmpty)
            const EmptyState(
              title: 'Календарь пуст',
              subtitle: 'Добавь активные подписки',
            )
          else if (viewMode == _CalendarViewMode.list)
            _CalendarList(subscriptions: subscriptions)
          else
            _CalendarMonthView(
              focusedMonth: focusedMonth,
              subscriptions: subscriptions,
              onPreviousMonth: () => setState(() {
                focusedMonth = DateTime(focusedMonth.year, focusedMonth.month - 1);
              }),
              onNextMonth: () => setState(() {
                focusedMonth = DateTime(focusedMonth.year, focusedMonth.month + 1);
              }),
            ),
        ],
      ),
    );
  }
}

class _CalendarViewSwitch extends StatelessWidget {
  const _CalendarViewSwitch({
    required this.mode,
    required this.onChanged,
  });

  final _CalendarViewMode mode;
  final ValueChanged<_CalendarViewMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final selectedColor = isDark ? Colors.white : const Color(0xFF10100D);
    final inactiveColor = theme.colorScheme.onSurface.withValues(
      alpha: isDark ? 0.70 : 0.66,
    );

    return Container(
      height: 46,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: theme.colorScheme.onSurface.withValues(alpha: isDark ? 0.14 : 0.10),
        ),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            alignment: mode == _CalendarViewMode.month
                ? Alignment.centerRight
                : Alignment.centerLeft,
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
                child: _CalendarViewButton(
                  label: 'Строкой',
                  selected: mode == _CalendarViewMode.list,
                  activeTextColor: isDark ? const Color(0xFF10100D) : Colors.white,
                  inactiveTextColor: inactiveColor,
                  onTap: () => onChanged(_CalendarViewMode.list),
                ),
              ),
              Expanded(
                child: _CalendarViewButton(
                  label: 'Месяц',
                  selected: mode == _CalendarViewMode.month,
                  activeTextColor: isDark ? const Color(0xFF10100D) : Colors.white,
                  inactiveTextColor: inactiveColor,
                  onTap: () => onChanged(_CalendarViewMode.month),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CalendarViewButton extends StatelessWidget {
  const _CalendarViewButton({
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
          fontSize: 14,
          height: 1,
          fontWeight: FontWeight.w700,
        ),
        child: Center(child: Text(label)),
      ),
    );
  }
}

class _CalendarList extends StatelessWidget {
  const _CalendarList({required this.subscriptions});

  final List<Subscription> subscriptions;

  @override
  Widget build(BuildContext context) {
    final grouped = <String, List<Subscription>>{};

    for (final sub in subscriptions) {
      final key = formatDate(sub.nextPaymentDate);
      grouped.putIfAbsent(key, () => []).add(sub);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: grouped.entries.map((entry) {
        final firstDate = entry.value.first.nextPaymentDate;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: entry.key,
              action: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: _calendarChipBackground(context),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  relativeDateLabel(firstDate),
                  style: _calendarInter(
                    context,
                    color: _calendarChipText(context),
                    fontSize: 12,
                    height: 1,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            ...entry.value.map((item) => _CalendarSubscriptionTile(item: item)),
          ],
        );
      }).toList(),
    );
  }
}

class _CalendarMonthView extends StatelessWidget {
  const _CalendarMonthView({
    required this.focusedMonth,
    required this.subscriptions,
    required this.onPreviousMonth,
    required this.onNextMonth,
  });

  final DateTime focusedMonth;
  final List<Subscription> subscriptions;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;

  @override
  Widget build(BuildContext context) {
    final days = _visibleMonthDays(focusedMonth);
    final byDate = <DateTime, List<Subscription>>{};

    for (final sub in subscriptions) {
      final key = DateTime(
        sub.nextPaymentDate.year,
        sub.nextPaymentDate.month,
        sub.nextPaymentDate.day,
      );
      byDate.putIfAbsent(key, () => []).add(sub);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: onPreviousMonth,
                    icon: const Icon(Icons.chevron_left_rounded),
                  ),
                  Expanded(
                    child: Text(
                      _monthTitle(focusedMonth),
                      textAlign: TextAlign.center,
                      style: _calendarInter(
                        context,
                        color: _calendarText(context),
                        fontSize: 17,
                        height: 1.1,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: onNextMonth,
                    icon: const Icon(Icons.chevron_right_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: const ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс']
                    .map(
                      (day) => Expanded(
                        child: Center(
                          child: Text(
                            day,
                            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 8),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                ),
                itemCount: days.length,
                itemBuilder: (context, index) {
                  final day = days[index];
                  final dateKey = DateTime(day.year, day.month, day.day);
                  final items = byDate[dateKey] ?? const <Subscription>[];
                  final inFocusedMonth = day.month == focusedMonth.month;
                  final isToday = _sameDate(day, DateTime.now());

                  return _CalendarDayCell(
                    day: day,
                    items: items,
                    inFocusedMonth: inFocusedMonth,
                    isToday: isToday,
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SectionHeader(title: 'Списания месяца'),
        ...subscriptions
            .where((item) =>
                item.nextPaymentDate.year == focusedMonth.year &&
                item.nextPaymentDate.month == focusedMonth.month)
            .map((item) => _CalendarSubscriptionTile(item: item))
            .toList(),
      ],
    );
  }
}

class _CalendarDayCell extends StatelessWidget {
  const _CalendarDayCell({
    required this.day,
    required this.items,
    required this.inFocusedMonth,
    required this.isToday,
  });

  final DateTime day;
  final List<Subscription> items;
  final bool inFocusedMonth;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = _calendarMuted(context);
    final primary = theme.colorScheme.primary;

    return Container(
      decoration: BoxDecoration(
        color: isToday ? primary.withValues(alpha: 0.10) : theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isToday
              ? primary.withValues(alpha: 0.35)
              : theme.colorScheme.onSurface.withValues(alpha: 0.08),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '${day.day}',
            style: TextStyle(
              color: inFocusedMonth ? _calendarText(context) : muted.withValues(alpha: 0.42),
              fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 4),
          if (items.isNotEmpty)
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: primary,
                shape: BoxShape.circle,
              ),
            )
          else
            const SizedBox(height: 6),
        ],
      ),
    );
  }
}

class _CalendarSubscriptionTile extends StatelessWidget {
  const _CalendarSubscriptionTile({required this.item});

  final Subscription item;

  @override
  Widget build(BuildContext context) {
    return AppCard.list(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: SubscriptionAvatar(subscription: item),
        title: Text(
          item.title,
          style: _calendarInter(
            context,
            color: _calendarText(context),
            fontSize: 15,
            height: 1.15,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            '${item.category} • ${formatDate(item.nextPaymentDate)}',
            style: _calendarInter(
              context,
              color: _calendarMuted(context),
              fontSize: 13,
              height: 1.2,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        trailing: Text(
          rub(item.price),
          style: _calendarSpace(
            context,
            color: _calendarText(context),
            fontSize: 15,
            height: 1,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
          ),
        ),
        onTap: () => openSubscriptionDetail(context, item),
      ),
    );
  }
}

List<DateTime> _visibleMonthDays(DateTime month) {
  final firstDay = DateTime(month.year, month.month);
  final firstWeekdayOffset = firstDay.weekday - 1;
  final start = firstDay.subtract(Duration(days: firstWeekdayOffset));

  return List<DateTime>.generate(42, (index) => start.add(Duration(days: index)));
}

bool _sameDate(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

String _monthTitle(DateTime date) {
  return '${_fullMonthName(date.month)} ${date.year}';
}

String _fullMonthName(int month) {
  const names = [
    'Январь',
    'Февраль',
    'Март',
    'Апрель',
    'Май',
    'Июнь',
    'Июль',
    'Август',
    'Сентябрь',
    'Октябрь',
    'Ноябрь',
    'Декабрь',
  ];

  return names[((month - 1).clamp(0, 11)).toInt()];
}

Color _calendarChipBackground(BuildContext context) {
  final theme = Theme.of(context);
  final isDark = theme.brightness == Brightness.dark;
  final primary = theme.colorScheme.primary;

  return Color.lerp(
    primary,
    theme.colorScheme.surface,
    isDark ? 0.76 : 0.84,
  )!;
}

Color _calendarChipText(BuildContext context) {
  final theme = Theme.of(context);
  final primary = theme.colorScheme.primary;
  final hsl = HSLColor.fromColor(primary);

  if (theme.brightness == Brightness.dark) {
    return hsl
        .withSaturation((hsl.saturation * 1.12).clamp(0.45, 1.0).toDouble())
        .withLightness((hsl.lightness + 0.18).clamp(0.62, 0.82).toDouble())
        .toColor();
  }

  return hsl
      .withSaturation((hsl.saturation * 1.08).clamp(0.45, 1.0).toDouble())
      .withLightness((hsl.lightness * 0.62).clamp(0.24, 0.42).toDouble())
      .toColor();
}

Color _calendarText(BuildContext context) {
  return Theme.of(context).colorScheme.onSurface;
}

Color _calendarMuted(BuildContext context) {
  final theme = Theme.of(context);
  final isDark = theme.brightness == Brightness.dark;

  return theme.colorScheme.onSurface.withValues(
    alpha: isDark ? 0.78 : 0.72,
  );
}

TextStyle _calendarInter(
  BuildContext context, {
  required double fontSize,
  required FontWeight fontWeight,
  required Color color,
  double? height,
  double? letterSpacing,
}) {
  final baseStyle = Theme.of(context).textTheme.bodyMedium ?? const TextStyle();

  return baseStyle.copyWith(
    fontSize: fontSize,
    height: height,
    fontWeight: fontWeight,
    letterSpacing: letterSpacing,
    color: color,
  );
}

TextStyle _calendarSpace(
  BuildContext context, {
  required double fontSize,
  required FontWeight fontWeight,
  required Color color,
  double? height,
  double? letterSpacing,
}) {
  final baseStyle = Theme.of(context).textTheme.titleLarge ?? const TextStyle();

  return baseStyle.copyWith(
    fontSize: fontSize,
    height: height,
    fontWeight: fontWeight,
    letterSpacing: letterSpacing,
    color: color,
  );
}
