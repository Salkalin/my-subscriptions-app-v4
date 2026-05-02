import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_subscriptions_app/core/constants/app_colors.dart';
import 'package:my_subscriptions_app/core/utils/dates.dart';
import 'package:my_subscriptions_app/core/utils/money.dart';
import 'package:my_subscriptions_app/core/widgets/app_widgets.dart';
import 'package:my_subscriptions_app/data/models/app_models.dart';
import 'package:my_subscriptions_app/presentation/providers/app_state_scope.dart';
import 'package:my_subscriptions_app/presentation/screens/calendar/calendar_screen.dart';
import 'package:my_subscriptions_app/presentation/screens/history/history_screen.dart';
import 'package:my_subscriptions_app/presentation/screens/subscriptions/subscriptions_screen.dart';

const _backgroundColor = Color(0xFFF7F5F2);
const _textColor = Color(0xFF141414);
const _mutedColor = Color(0xFF9A9892);
const _borderColor = Color(0xFFE6E0D8);

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final categories = app.categoryStats;

    final maxCategoryValue = categories.isEmpty
        ? 1.0
        : categories.values
            .map((value) => (value as num).toDouble())
            .reduce((a, b) => a > b ? a : b);

    final nextDate = app.nextPaymentDate;
    final upcoming = app.upcomingSubscriptions.take(4).toList();

    return Scaffold(
      backgroundColor: _backgroundColor,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
          children: [
            const _DashboardHeader(),
            const SizedBox(height: 22),

            _BudgetCard(
              monthlyCost: app.monthlyCost,
              activeCount: app.activeSubscriptions.length,
              yearlyCost: app.yearlyCost,
              averageCheck: app.averageCheck,
              nextDate: nextDate,
            ),

            const SizedBox(height: 14),

            Row(
              children: [
                Expanded(
                  child: _InfoCard(
                    icon: Icons.account_balance_wallet,
                    title: 'Кошелёк',
                    value: rub(app.walletBalance),
                    subtitle:
                        'Хватит на ${app.monthsLeft.toStringAsFixed(1)} мес.',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MarketCard(monthlyCost: app.monthlyCost),
                ),
              ],
            ),

            const SizedBox(height: 22),

            Row(
              children: [
                Expanded(
                  child: _QuickActionCard(
                    icon: Icons.add,
                    label: 'Добавить',
                    isPrimary: true,
                    onTap: () => showSubscriptionFormSheet(context),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _QuickActionCard(
                    icon: Icons.calendar_month,
                    label: 'Календарь',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const CalendarScreen(),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _QuickActionCard(
                    icon: Icons.history,
                    label: 'История',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const HistoryScreen(),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _QuickActionCard(
                    icon: Icons.file_upload_outlined,
                    label: 'Экспорт',
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: app.exportCsv()));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('CSV скопирован в буфер обмена'),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 26),

            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Text(
                    'Ближайшие списания',
                    style: _space(
                      fontSize: 15,
                      height: 1,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.2,
                      color: _textColor,
                    ),
                  ),
                ),
                TextButton(
                  style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 0),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const SubscriptionsScreen(),
                    ),
                  ),
                  child: Text(
                    'Все',
                    style: _inter(
                      color: AppColors.orange,
                      fontSize: 14,
                      height: 1,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            if (upcoming.isEmpty)
              const EmptyState(
                title: 'Нет списаний',
                subtitle: 'Добавь первую подписку',
              )
            else
              ...upcoming.map(
                (item) => _UpcomingPaymentCard(
                  subscription: item,
                  onTap: () => openSubscriptionDetail(context, item),
                ),
              ),

            const SizedBox(height: 16),

            if (categories.isNotEmpty) ...[
              Text(
                'По категориям',
                style: _space(
                  fontSize: 22,
                  height: 1,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                  color: _textColor,
                ),
              ),
              const SizedBox(height: 12),
              _CategoryCard(
                categories: categories,
                maxCategoryValue: maxCategoryValue,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Добрый день 👋',
                style: _inter(
                  fontSize: 13,
                  height: 1.1,
                  fontWeight: FontWeight.w500,
                  color: _mutedColor,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Ваш бюджет',
                style: _space(
                  fontSize: 22,
                  height: 0.95,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.44,
                  color: _textColor,
                ),
              ),
            ],
          ),
        ),
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: _borderColor),
          ),
          child: const Icon(
            Icons.notifications,
            color: _textColor,
            size: 20,
          ),
        ),
      ],
    );
  }
}

class _BudgetCard extends StatelessWidget {
  const _BudgetCard({
    required this.monthlyCost,
    required this.activeCount,
    required this.yearlyCost,
    required this.averageCheck,
    required this.nextDate,
  });

  final double monthlyCost;
  final int activeCount;
  final double yearlyCost;
  final double averageCheck;
  final DateTime? nextDate;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Color(0xFF0B0D09),
            Color(0xFF11110C),
            Color(0xFF5D2719),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ТРАТЫ В МЕСЯЦ',
            style: _inter(
              color: const Color(0xFFC0BAAE),
              fontSize: 12,
              height: 1,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            rub(monthlyCost),
            style: _space(
              color: Colors.white,
              fontSize: 36,
              height: 1,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.72,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Активных подписок: $activeCount',
            style: _inter(
              color: const Color(0xFFD1CCC2),
              fontSize: 13,
              height: 1.1,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            height: 1,
            color: Colors.white.withValues(alpha: 0.12),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _BudgetMetric(
                  label: 'В год',
                  value: rub(yearlyCost),
                ),
              ),
              Expanded(
                child: _BudgetMetric(
                  label: 'Средний чек',
                  value: rub(averageCheck),
                ),
              ),
              Expanded(
                child: _BudgetMetric(
                  label: 'Следующее',
                  value: nextDate == null
                      ? '—'
                      : _shortDaysLabel(daysUntil(nextDate!)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BudgetMetric extends StatelessWidget {
  const _BudgetMetric({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: _inter(
            color: const Color(0xFFC0BAAE),
            fontSize: 11.5,
            height: 1.1,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: _space(
            color: Colors.white,
            fontSize: 14.5,
            height: 1,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.14,
          ),
        ),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String value;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 108,
      padding: const EdgeInsets.all(14),
      decoration: _lightCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: _mutedColor),
              const SizedBox(width: 7),
              Text(
                title,
                style: _inter(
                  color: _mutedColor,
                  fontSize: 11.5,
                  height: 1,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(
            value,
            style: _space(
              color: _textColor,
              fontSize: 20,
              height: 1,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _inter(
              color: _mutedColor,
              fontSize: 11.5,
              height: 1,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _MarketCard extends StatelessWidget {
  const _MarketCard({required this.monthlyCost});

  final double monthlyCost;

  @override
  Widget build(BuildContext context) {
    const marketAverage = 2500.0;
    final percent = marketAverage == 0
        ? 0
        : (((monthlyCost - marketAverage) / marketAverage) * 100).round();

    final isHigher = percent >= 0;

    return Container(
      height: 108,
      padding: const EdgeInsets.all(14),
      decoration: _lightCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.show_chart,
                size: 16,
                color: _mutedColor,
              ),
              const SizedBox(width: 7),
              Text(
                'vs. рынок',
                style: _inter(
                  color: _mutedColor,
                  fontSize: 11.5,
                  height: 1,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(
            '${isHigher ? '+' : ''}$percent%',
            style: _space(
              color: _textColor,
              fontSize: 20,
              height: 1,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            isHigher ? '↑ выше среднего' : '↓ ниже среднего',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _inter(
              color: isHigher ? const Color(0xFFD93025) : AppColors.success,
              fontSize: 11.5,
              height: 1,
              fontWeight: FontWeight.w600,
          ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isPrimary = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    final iconColor = isPrimary ? AppColors.orange : _textColor;
    final iconBackground =
        isPrimary ? const Color(0xFFFFE5DC) : const Color(0xFFF0EEE9);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        height: 92,
        decoration: _lightCardDecoration(radius: 18),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconBackground,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: _inter(
                  color: const Color(0xFF4F4E49),
                  fontSize: 11.5,
                  height: 1,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UpcomingPaymentCard extends StatelessWidget {
  const _UpcomingPaymentCard({
    required this.subscription,
    required this.onTap,
  });

  final Subscription subscription;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final days = daysUntil(subscription.nextPaymentDate);

    final chipColor = days <= 1
        ? const Color(0xFFFFE3DD)
        : days <= 5
            ? const Color(0xFFFFF1D2)
            : const Color(0xFFEAF2FF);

    final chipTextColor = days <= 1
        ? const Color(0xFFD93025)
        : days <= 5
            ? const Color(0xFFB36B00)
            : AppColors.blue;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: _lightCardDecoration(radius: 22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              SubscriptionAvatar(subscription: subscription, size: 44),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      subscription.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _inter(
                        color: _textColor,
                        fontSize: 14.5,
                        height: 1,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: chipColor,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        _shortDaysLabel(days),
                        style: _inter(
                          color: chipTextColor,
                          fontSize: 11.5,
                          height: 1,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    rub(subscription.price),
                    style: _space(
                      color: _textColor,
                      fontSize: 15,
                      height: 1,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    '/${_periodShortLabel(subscription.period)}',
                    style: _inter(
                      color: _mutedColor,
                      fontSize: 11.5,
                      height: 1,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.categories,
    required this.maxCategoryValue,
  });

  final Map categories;
  final double maxCategoryValue;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _lightCardDecoration(radius: 22),
      child: Column(
        children: categories.entries.map((entry) {
          final value = (entry.value as num).toDouble();
          final factor = (value / maxCategoryValue).clamp(0.0, 1.0).toDouble();

          return Padding(
            padding: const EdgeInsets.only(bottom: 13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        entry.key.toString(),
                        style: _inter(
                          color: _textColor,
                          fontSize: 14,
                          height: 1.1,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      rub(value),
                      style: _space(
                        color: _mutedColor,
                        fontSize: 13,
                        height: 1.1,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: factor,
                    minHeight: 8,
                    backgroundColor: _borderColor,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppColors.orange,
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

BoxDecoration _lightCardDecoration({double radius = 22}) {
  return BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: _borderColor),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.02),
        blurRadius: 10,
        offset: const Offset(0, 4),
      ),
    ],
  );
}

TextStyle _inter({
  required double fontSize,
  required FontWeight fontWeight,
  required Color color,
  double? height,
  double? letterSpacing,
}) {
  return GoogleFonts.inter(
    fontSize: fontSize,
    height: height,
    fontWeight: fontWeight,
    letterSpacing: letterSpacing,
    color: color,
  );
}

TextStyle _space({
  required double fontSize,
  required FontWeight fontWeight,
  required Color color,
  double? height,
  double? letterSpacing,
}) {
  return GoogleFonts.spaceGrotesk(
    fontSize: fontSize,
    height: height,
    fontWeight: fontWeight,
    letterSpacing: letterSpacing,
    color: color,
  );
}

String _shortDaysLabel(int days) {
  if (days <= 0) return 'сегодня';
  if (days == 1) return 'через 1д';
  return 'через ${days}д';
}

String _periodShortLabel(String period) {
  switch (period) {
    case 'weekly':
      return 'нед';
    case 'yearly':
      return 'год';
    case 'monthly':
    default:
      return 'мес';
  }
}