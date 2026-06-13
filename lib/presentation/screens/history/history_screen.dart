import 'package:flutter/material.dart';

import '../../providers/app_state_scope.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/money.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String period = 'month';

  String get _emptyPeriodText {
    switch (period) {
      case 'quarter':
        return 'За текущий квартал операций не было';
      case 'year':
        return 'За текущий год операций не было';
      default:
        return 'За текущий месяц операций не было';
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final items = app.historyForPeriod(period);
    final total = app.historyTotal(period);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final background = theme.scaffoldBackgroundColor;

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          children: [
            _HistoryHeader(colorScheme: colorScheme),
            const SizedBox(height: 20),
            _HistoryPeriodSwitcher(
              value: period,
              onChanged: (value) => setState(() => period = value),
            ),
            const SizedBox(height: 18),
            _PaidSummaryCard(
              total: total,
              subtitle: items.isEmpty ? _emptyPeriodText : null,
            ),
            const SizedBox(height: 22),
            const Text(
              'Операции',
              style: TextStyle(
                fontSize: 18,
                height: 1.1,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.45,
              ),
            ),
            const SizedBox(height: 8),
            if (items.isEmpty)
              const _HistoryEmptyCard()
            else
              ...items.map(
                (item) => _HistoryOperationCard(
                  title: item.title,
                  subtitle: 'Оплачено ${formatDate(item.date)}',
                  amount: rub(item.amount.abs()),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _HistoryHeader extends StatelessWidget {
  const _HistoryHeader({required this.colorScheme});

  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 42,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.arrow_back_rounded),
              iconSize: 28,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.tightFor(width: 44, height: 42),
              style: IconButton.styleFrom(
                foregroundColor: colorScheme.onSurface,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ),
          Text(
            'История оплат',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: 22,
              height: 1.05,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.7,
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryPeriodSwitcher extends StatelessWidget {
  const _HistoryPeriodSwitcher({
    required this.value,
    required this.onChanged,
  });

  final String value;
  final ValueChanged<String> onChanged;

  static const _items = [
    {'value': 'month', 'label': 'Месяц'},
    {'value': 'quarter', 'label': 'Квартал'},
    {'value': 'year', 'label': 'Год'},
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final accent = colorScheme.primary;
    final selectedBg = isDark
        ? accent.withValues(alpha: 0.22)
        : const Color(0xFFFFE1D2);
    final muted = colorScheme.onSurface.withValues(alpha: 0.52);

    return Container(
      height: 54,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          if (!isDark)
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
        ],
      ),
      child: Row(
        children: [
          for (final item in _items)
            Expanded(
              child: _HistoryPeriodButton(
                label: item['label']!,
                selected: value == item['value'],
                selectedBg: selectedBg,
                selectedColor: isDark ? accent : const Color(0xFFC85F2A),
                mutedColor: muted,
                onTap: () => onChanged(item['value']!),
              ),
            ),
        ],
      ),
    );
  }
}

class _HistoryPeriodButton extends StatelessWidget {
  const _HistoryPeriodButton({
    required this.label,
    required this.selected,
    required this.selectedBg,
    required this.selectedColor,
    required this.mutedColor,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color selectedBg;
  final Color selectedColor;
  final Color mutedColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? selectedBg : Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selected) ...[
                Icon(Icons.check_rounded, size: 18, color: selectedColor),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: TextStyle(
                  color: selected ? selectedColor : mutedColor,
                  fontSize: 14.5,
                  height: 1,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.25,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PaidSummaryCard extends StatelessWidget {
  const _PaidSummaryCard({required this.total, this.subtitle});

  final num total;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final muted = colorScheme.onSurface.withValues(alpha: 0.46);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(28, 24, 22, 24),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colorScheme.onSurface.withValues(alpha: isDark ? 0.12 : 0.05),
        ),
        boxShadow: [
          if (!isDark)
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Оплачено за период',
            style: TextStyle(
              color: muted,
              fontSize: 14,
              height: 1.1,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 16),
          _RubAmountText(total: total),
          if (subtitle != null) ...[
            const SizedBox(height: 14),
            Text(
              subtitle!,
              style: TextStyle(
                color: muted,
                fontSize: 14,
                height: 1.2,
                fontWeight: FontWeight.w500,
                letterSpacing: -0.25,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _RubAmountText extends StatelessWidget {
  const _RubAmountText({required this.total});

  final num total;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final amount = rub(total).replaceAll('₽', '').trim();

    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: amount,
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: 38,
              height: 0.95,
              fontWeight: FontWeight.w700,
              letterSpacing: -1.2,
            ),
          ),
          const TextSpan(text: ' '),
          TextSpan(
            text: '₽',
            style: TextStyle(
              color: Color.lerp(colorScheme.primary, colorScheme.onSurface, 0.22) ?? colorScheme.primary,
              fontSize: 27,
              height: 1,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.6,
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryEmptyCard extends StatelessWidget {
  const _HistoryEmptyCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final muted = colorScheme.onSurface.withValues(alpha: 0.46);
    final iconColor = isDark ? colorScheme.primary : const Color(0xFFC9A78B);
    final iconBg = isDark
        ? colorScheme.primary.withValues(alpha: 0.14)
        : const Color(0xFFF2ECE7);

    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 216),
      padding: const EdgeInsets.fromLTRB(22, 40, 22, 38),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colorScheme.onSurface.withValues(alpha: isDark ? 0.12 : 0.05),
        ),
        boxShadow: [
          if (!isDark)
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: iconBg,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.inventory_2_outlined,
              color: iconColor,
              size: 30,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'История пустая',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: 19,
              height: 1.12,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.45,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Здесь будут только оплаты\nвнутри сервиса',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: muted,
              fontSize: 14.5,
              height: 1.22,
              fontWeight: FontWeight.w500,
              letterSpacing: -0.25,
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryOperationCard extends StatelessWidget {
  const _HistoryOperationCard({
    required this.title,
    required this.subtitle,
    required this.amount,
  });

  final String title;
  final String subtitle;
  final String amount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colorScheme.onSurface.withValues(alpha: isDark ? 0.12 : 0.06),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: colorScheme.onSurface,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.25,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: colorScheme.onSurface.withValues(alpha: 0.48),
                    fontSize: 12.8,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Text(
            amount,
            style: const TextStyle(
              color: AppColors.success,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
