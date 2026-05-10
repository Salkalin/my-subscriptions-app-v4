import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../data/models/app_models.dart';
import '../../providers/app_state_scope.dart';
import '../calendar/calendar_screen.dart';
import '../history/history_screen.dart';
import '../analytics/analytics_screen.dart';
import '../subscriptions/subscriptions_screen.dart';
import 'category_manager_screen.dart';


class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, this.onOpenWallet});

  final VoidCallback? onOpenWallet;

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final categoryStats = app.categoryStats;

    final maxCategoryValue = categoryStats.isEmpty
        ? 1.0
        : categoryStats.values
            .map((value) => (value as num).toDouble())
            .reduce((a, b) => a > b ? a : b);

    final nextDate = app.nextPaymentDate;
    final upcoming = app.upcomingSubscriptions.take(4).toList();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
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
                    onTap: onOpenWallet,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MarketCard(
                    monthlyCost: app.monthlyCost,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const AnalyticsScreen(),
                      ),
                    ),
                  ),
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

            _SubscriptionCategoriesStrip(
              categories: app.categories,
              subscriptions: app.subscriptions,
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
                      color: _dashboardText(context),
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
                      color: Theme.of(context).colorScheme.primary,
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

            if (categoryStats.isNotEmpty) ...[
              Text(
                'По категориям',
                style: _space(
                  fontSize: 22,
                  height: 1,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                  color: _dashboardText(context),
                ),
              ),
              const SizedBox(height: 12),
              _CategoryCard(
                categories: categoryStats,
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
    final app = AppStateScope.of(context);
    final displayName = app.displayName?.trim();
    final headerTitle = displayName == null || displayName.isEmpty
        ? 'Ваш бюджет'
        : displayName;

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
                  color: _dashboardMuted(context),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                headerTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _space(
                  fontSize: 22,
                  height: 0.95,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.44,
                  color: _dashboardText(context),
                ),
              ),
            ],
          ),
        ),
        _NotificationBellButton(
          unreadCount: app.unreadNotificationCount,
          onTap: () => _showNotificationCenter(context),
        ),
      ],
    );
  }
}

class _NotificationBellButton extends StatelessWidget {
  const _NotificationBellButton({
    required this.unreadCount,
    required this.onTap,
  });

  final int unreadCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Ink(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            shape: BoxShape.circle,
            border: Border.all(color: _dashboardBorder(context)),
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Center(
                child: Icon(
                  Icons.notifications,
                  color: _dashboardText(context),
                  size: 20,
                ),
              ),
              if (unreadCount > 0)
                Positioned(
                  right: -2,
                  top: -2,
                  child: Container(
                    constraints: const BoxConstraints(
                      minWidth: 18,
                      minHeight: 18,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: Theme.of(context).scaffoldBackgroundColor,
                        width: 2,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      unreadCount > 9 ? '9+' : '$unreadCount',
                      style: _inter(
                        color: Colors.white,
                        fontSize: 10,
                        height: 1,
                        fontWeight: FontWeight.w800,
                      ),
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

void _showNotificationCenter(BuildContext context) {
  final app = AppStateScope.of(context, listen: false);

  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      return AnimatedBuilder(
        animation: app,
        builder: (context, _) {
          return _NotificationCenterSheet(
            notifications: app.sortedAppNotifications,
            onReadAll: app.markAllNotificationsRead,
            onClear: app.clearAppNotifications,
          );
        },
      );
    },
  );
}

class _NotificationCenterSheet extends StatelessWidget {
  const _NotificationCenterSheet({
    required this.notifications,
    required this.onReadAll,
    required this.onClear,
  });

  final List<AppNotification> notifications;
  final Future<void> Function() onReadAll;
  final Future<void> Function() onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasNotifications = notifications.isNotEmpty;

    return SafeArea(
      child: Container(
        height: MediaQuery.of(context).size.height * 0.72,
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: _dashboardBorder(context),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Уведомления',
                    style: _space(
                      color: _dashboardText(context),
                      fontSize: 24,
                      height: 1,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.5,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Закрыть',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(
                    Icons.close,
                    color: _dashboardText(context),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _NotificationActionButton(
                    text: 'Прочитать все',
                    icon: Icons.done_all,
                    enabled: hasNotifications,
                    onPressed: onReadAll,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _NotificationActionButton(
                    text: 'Очистить',
                    icon: Icons.delete_outline,
                    enabled: hasNotifications,
                    onPressed: onClear,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (!hasNotifications)
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.notifications_none_rounded,
                        size: 44,
                        color: _dashboardMuted(context),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Пока уведомлений нет',
                        style: _space(
                          color: _dashboardText(context),
                          fontSize: 18,
                          height: 1,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Здесь появятся напоминания о списаниях и системные уведомления.',
                        textAlign: TextAlign.center,
                        style: _inter(
                          color: _dashboardMuted(context),
                          fontSize: 13,
                          height: 1.35,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              Expanded(
                child: ListView.separated(
                  itemCount: notifications.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    return _NotificationListTile(
                      notification: notifications[index],
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}


class _NotificationActionButton extends StatelessWidget {
  const _NotificationActionButton({
    required this.text,
    required this.icon,
    required this.enabled,
    required this.onPressed,
  });

  final String text;
  final IconData icon;
  final bool enabled;
  final Future<void> Function() onPressed;

  @override
  Widget build(BuildContext context) {
    final color = enabled
        ? Theme.of(context).colorScheme.primary
        : _dashboardMuted(context).withValues(alpha: 0.45);

    return OutlinedButton.icon(
      onPressed: enabled
          ? () {
              onPressed();
            }
          : null,
      style: OutlinedButton.styleFrom(
        foregroundColor: color,
        disabledForegroundColor: color,
        side: BorderSide(color: color.withValues(alpha: enabled ? 0.38 : 0.22)),
        backgroundColor: enabled
            ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.08)
            : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      icon: Icon(icon, size: 18, color: color),
      label: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: _inter(
          color: color,
          fontSize: 13,
          height: 1,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _NotificationListTile extends StatelessWidget {
  const _NotificationListTile({required this.notification});

  final AppNotification notification;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _dashboardCardDecoration(context, radius: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              notification.type == 'test'
                  ? Icons.notifications_active_outlined
                  : Icons.payments_outlined,
              color: Theme.of(context).colorScheme.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        notification.title,
                        style: _inter(
                          color: _dashboardText(context),
                          fontSize: 14,
                          height: 1.2,
                          fontWeight: notification.isRead
                              ? FontWeight.w600
                              : FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _notificationDateLabel(notification.createdAt),
                      style: _inter(
                        color: _dashboardMuted(context),
                        fontSize: 11,
                        height: 1.2,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  notification.body,
                  style: _inter(
                    color: _dashboardMuted(context),
                    fontSize: 12.5,
                    height: 1.35,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          if (!notification.isRead) ...[
            const SizedBox(width: 8),
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ],
      ),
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
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            const Color(0xFF0B0D09),
            const Color(0xFF11110C),
            _accentGradientEnd(context),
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
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String value;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        height: 108,
        padding: const EdgeInsets.all(14),
        decoration: _dashboardCardDecoration(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 16, color: _dashboardMuted(context)),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _inter(
                      color: _dashboardMuted(context),
                      fontSize: 11.5,
                      height: 1,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                if (onTap != null)
                  Icon(
                    Icons.chevron_right,
                    size: 17,
                    color: _dashboardMuted(context),
                  ),
              ],
            ),
            const Spacer(),
            Text(
              value,
              style: _space(
                color: _dashboardText(context),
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
                color: _dashboardMuted(context),
                fontSize: 11.5,
                height: 1,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MarketCard extends StatelessWidget {
  const _MarketCard({
    required this.monthlyCost,
    required this.onTap,
  });

  final double monthlyCost;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const marketAverage = 2500.0;
    final percent = marketAverage == 0
        ? 0
        : (((monthlyCost - marketAverage) / marketAverage) * 100).round();

    final isHigher = percent >= 0;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        height: 108,
        padding: const EdgeInsets.all(14),
        decoration: _dashboardCardDecoration(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.show_chart,
                  size: 16,
                  color: _dashboardMuted(context),
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    'Аналитика',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _inter(
                      color: _dashboardMuted(context),
                      fontSize: 11.5,
                      height: 1,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  size: 17,
                  color: _dashboardMuted(context),
                ),
              ],
            ),
            const Spacer(),
            Text(
              '${isHigher ? '+' : ''}$percent%',
              style: _space(
                color: _dashboardText(context),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final iconColor = isPrimary
        ? Theme.of(context).colorScheme.primary
        : _dashboardText(context);
    final iconBackground = isPrimary
        ? Theme.of(context).colorScheme.primary.withValues(
            alpha: isDark ? 0.20 : 0.16,
          )
        : _dashboardText(context).withValues(alpha: isDark ? 0.14 : 0.07);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        height: 92,
        decoration: _dashboardCardDecoration(context, radius: 18),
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
                  color: _dashboardText(context),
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

class _SubscriptionCategoriesStrip extends StatelessWidget {
  const _SubscriptionCategoriesStrip({
    required this.categories,
    required this.subscriptions,
  });

  final List<SubscriptionCategory> categories;
  final List<Subscription> subscriptions;

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Text(
                'Категории подписок',
                style: _space(
                  fontSize: 22,
                  height: 1,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                  color: _dashboardText(context),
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
                  builder: (_) => const CategoryManagerScreen(),
                ),
              ),
              child: Text(
                'Настроить',
                style: _inter(
                  color: Theme.of(context).colorScheme.primary,
                  fontSize: 14,
                  height: 1,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 126,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            itemCount: categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final category = categories[index];
              final categoryColor = Color(category.colorValue);

              final count = subscriptions
                  .where((subscription) => subscription.category == category.name)
                  .length;

              return SizedBox(
                width: 150,
                child: InkWell(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => CategoryEditorScreen(
                        categoryId: category.id,
                      ),
                    ),
                  ),
                  borderRadius: BorderRadius.circular(22),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: _dashboardCardDecoration(context, radius: 22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: categoryColor.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.folder_rounded,
                            color: categoryColor,
                            size: 21,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          category.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: _inter(
                            color: _dashboardText(context),
                            fontSize: 15,
                            height: 1,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.2,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _subscriptionCountLabel(count),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: _inter(
                            color: _dashboardMuted(context),
                            fontSize: 12,
                            height: 1,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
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

    final chipColor = _accentChipBackground(context);
    final chipTextColor = _accentChipText(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: _dashboardCardDecoration(context, radius: 22),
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
                        color: _dashboardText(context),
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
                      color: _dashboardText(context),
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
                      color: _dashboardMuted(context),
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
      decoration: _dashboardCardDecoration(context, radius: 22),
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
                          color: _dashboardText(context),
                          fontSize: 14,
                          height: 1.1,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      rub(value),
                      style: _space(
                        color: _dashboardMuted(context),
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
                    backgroundColor: _dashboardBorder(context),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Theme.of(context).colorScheme.primary,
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

BoxDecoration _dashboardCardDecoration(BuildContext context, {double radius = 22}) {
  final theme = Theme.of(context);
  final isDark = theme.brightness == Brightness.dark;

  return BoxDecoration(
    color: theme.colorScheme.surface,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: _dashboardBorder(context)),
    boxShadow: [
      if (!isDark)
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.03),
          blurRadius: 14,
          offset: const Offset(0, 6),
        ),
    ],
  );
}


Color _accentGradientEnd(BuildContext context) {
  final primary = Theme.of(context).colorScheme.primary;
  final hsl = HSLColor.fromColor(primary);
  return hsl
      .withSaturation((hsl.saturation * 0.92).clamp(0.35, 1.0).toDouble())
      .withLightness((hsl.lightness * 0.46).clamp(0.18, 0.32).toDouble())
      .toColor();
}

Color _accentChipBackground(BuildContext context) {
  final theme = Theme.of(context);
  final isDark = theme.brightness == Brightness.dark;
  final primary = theme.colorScheme.primary;

  return Color.lerp(
    primary,
    theme.colorScheme.surface,
    isDark ? 0.76 : 0.84,
  )!;
}

Color _accentChipText(BuildContext context) {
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

Color _dashboardText(BuildContext context) {
  return Theme.of(context).colorScheme.onSurface;
}

Color _dashboardMuted(BuildContext context) {
  final theme = Theme.of(context);
  final isDark = theme.brightness == Brightness.dark;

  return theme.colorScheme.onSurface.withValues(
    alpha: isDark ? 0.78 : 0.72,
  );
}

Color _dashboardBorder(BuildContext context) {
  final theme = Theme.of(context);
  final isDark = theme.brightness == Brightness.dark;

  return theme.colorScheme.onSurface.withValues(
    alpha: isDark ? 0.14 : 0.10,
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


String _notificationDateLabel(DateTime date) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final target = DateTime(date.year, date.month, date.day);
  final diff = today.difference(target).inDays;

  if (diff == 0) {
    return '${_twoDigits(date.hour)}:${_twoDigits(date.minute)}';
  }

  if (diff == 1) return 'вчера';

  return formatShortDate(date);
}

String _twoDigits(int value) => value.toString().padLeft(2, '0');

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

String _subscriptionCountLabel(int count) {
  final mod10 = count % 10;
  final mod100 = count % 100;

  if (mod10 == 1 && mod100 != 11) {
    return '$count подписка';
  }

  if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) {
    return '$count подписки';
  }

  return '$count подписок';
}