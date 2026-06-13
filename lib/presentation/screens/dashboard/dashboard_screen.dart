import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../data/models/app_models.dart';
import '../../providers/app_state_scope.dart';
import '../calendar/calendar_screen.dart';
import '../history/history_screen.dart';
import '../subscriptions/subscriptions_screen.dart';
import 'category_manager_screen.dart';


class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    this.onOpenWallet,
    this.onOpenHomeTab,
    this.onAddSubscription,
  });

  final VoidCallback? onOpenWallet;
  final ValueChanged<int>? onOpenHomeTab;
  final VoidCallback? onAddSubscription;

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final nextDate = app.nextPaymentDate;
    final upcoming = app.upcomingSubscriptions.take(4).toList();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
          children: [
            const _DashboardHeader(),
            const SizedBox(height: 10),

            _BudgetCard(
              monthlyCost: app.monthlyCost,
              activeCount: app.activeSubscriptions.length,
              yearlyCost: app.yearlyCost,
              averageCheck: app.averageCheck,
              nextDate: nextDate,
            ),

            const SizedBox(height: 14),

            _DashboardFeatureGrid(
              onOpenHomeTab: onOpenHomeTab,
              onAddSubscription: onAddSubscription,
            ),

            const SizedBox(height: 15),

            Row(
              children: [
                Expanded(
                  child: _QuickActionCard(
                    icon: Icons.folder_rounded,
                    label: 'Категории',
                    isPrimary: true,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const CategoryManagerScreen(),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _QuickActionCard(
                    icon: Icons.account_balance_wallet_rounded,
                    label: 'Кошелёк',
                    onTap: onOpenWallet ?? () {},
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
                    icon: Icons.subscriptions_outlined,
                    label: 'Подписки',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const SubscriptionsScreen(),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 26),

            // Раздел категорий временно скрыт с главного экрана по ТЗ:
            // суммы и распределение теперь смотрим в разделе «Аналитика».

            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Text(
                    'Ближайшие списания',
                    style: _inter(
                      fontSize: 16.5,
                      height: 1.1,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.1,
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

            const SizedBox(height: 10),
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
              _GreetingText(timezone: app.settings.timezone),
              const SizedBox(height: 6),
              Text(
                headerTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _inter(
                  fontSize: 22,
                  height: 1.05,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.25,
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


class _GreetingText extends StatefulWidget {
  const _GreetingText({required this.timezone});

  final String timezone;

  @override
  State<_GreetingText> createState() => _GreetingTextState();
}

class _GreetingTextState extends State<_GreetingText>
    with WidgetsBindingObserver {
  Timer? _timer;
  late String _label;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _label = _greetingForTimezone(widget.timezone);
    _scheduleNextUpdate();
  }

  @override
  void didUpdateWidget(covariant _GreetingText oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.timezone != widget.timezone) {
      _refreshGreeting();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshGreeting();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      _label,
      style: _inter(
        fontSize: 13,
        height: 1.1,
        fontWeight: FontWeight.w500,
        color: _dashboardMuted(context),
      ),
    );
  }

  void _refreshGreeting() {
    if (!mounted) return;

    final nextLabel = _greetingForTimezone(widget.timezone);

    if (_label != nextLabel) {
      setState(() => _label = nextLabel);
    }

    _scheduleNextUpdate();
  }

  void _scheduleNextUpdate() {
    _timer?.cancel();

    final now = _nowInTimezone(widget.timezone);
    final nextBoundary = _nextGreetingBoundary(now);
    final delay = nextBoundary.difference(now);

    _timer = Timer(
      delay <= Duration.zero
          ? const Duration(minutes: 1)
          : delay + const Duration(seconds: 1),
      _refreshGreeting,
    );
  }
}

String _greetingForTimezone(String timezone) {
  final hour = _nowInTimezone(timezone).hour;

  if (hour >= 5 && hour < 12) return 'Доброе утро 👋';
  if (hour >= 12 && hour < 18) return 'Добрый день 👋';
  if (hour >= 18 && hour < 22) return 'Добрый вечер 👋';
  return 'Доброй ночи 👋';
}

tz.TZDateTime _nowInTimezone(String timezone) {
  try {
    return tz.TZDateTime.now(tz.getLocation(timezone));
  } catch (_) {
    try {
      return tz.TZDateTime.now(tz.getLocation(UserSettings.defaults.timezone));
    } catch (_) {
      return tz.TZDateTime.from(DateTime.now(), tz.local);
    }
  }
}

tz.TZDateTime _nextGreetingBoundary(tz.TZDateTime now) {
  tz.TZDateTime todayAt(int hour) {
    return tz.TZDateTime(
      now.location,
      now.year,
      now.month,
      now.day,
      hour,
    );
  }

  if (now.hour < 5) return todayAt(5);
  if (now.hour < 12) return todayAt(12);
  if (now.hour < 18) return todayAt(18);
  if (now.hour < 22) return todayAt(22);

  return tz.TZDateTime(
    now.location,
    now.year,
    now.month,
    now.day + 1,
    5,
  );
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
                        fontWeight: FontWeight.w600,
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
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Уведомления',
                    style: _inter(
                      color: _dashboardText(context),
                      fontSize: 22,
                      height: 1.08,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.25,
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
            const SizedBox(height: 10),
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
                        style: _inter(
                          color: _dashboardText(context),
                          fontSize: 15,
                          height: 1.1,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 7),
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
                child: ListView.builder(
                  itemCount: notifications.length * 2 - 1,
                  itemBuilder: (context, index) {
                    if (index.isOdd) {
                      return const SizedBox(height: 10);
                    }

                    final notification = notifications[index ~/ 2];

                    return RepaintBoundary(
                      child: _NotificationListTile(
                        notification: notification,
                      ),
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
          fontWeight: FontWeight.w600,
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
      decoration: _dashboardCardDecoration(context, radius: 16),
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
                              : FontWeight.w600,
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
        borderRadius: BorderRadius.circular(22),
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
            'Траты в месяц',
            style: _inter(
              color: const Color(0xFFC0BAAE),
              fontSize: 12,
              height: 1,
              letterSpacing: 0,
              fontWeight: FontWeight.w500,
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
          const SizedBox(height: 10),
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
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 92,
        decoration: _dashboardCardDecoration(context, radius: 16),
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


class _DashboardFeatureGrid extends StatelessWidget {
  const _DashboardFeatureGrid({
    required this.onOpenHomeTab,
    required this.onAddSubscription,
  });

  final ValueChanged<int>? onOpenHomeTab;
  final VoidCallback? onAddSubscription;

  static const List<_DashboardFeatureItem> _items = [
    _DashboardFeatureItem(
      icon: Icons.pie_chart_rounded,
      iconColor: Color(0xFF6D2DE2),
      title: 'Аналитика',
      subtitle: 'Динамика, категории,\nKPI',
      detailTitle: 'Аналитика',
      detailSubtitle: 'Динамика, категории и ключевые показатели по подпискам.',
      detailValue: '12 480 ₽',
      detailMeta: '+12% к апрелю · 20 подписок',
    ),
    _DashboardFeatureItem(
      icon: Icons.calendar_month_rounded,
      iconColor: Color(0xFFFF6A1A),
      title: 'Календарь',
      subtitle: '5 списаний на неделе',
      detailTitle: 'Календарь',
      detailSubtitle: 'Ближайшие списания и активные триальные периоды.',
      detailValue: '5 списаний',
      detailMeta: 'на этой неделе',
    ),
    _DashboardFeatureItem(
      icon: Icons.auto_fix_high_rounded,
      iconColor: Color(0xFF8B5CF6),
      badge: 'AI',
      title: 'AI-Оптимизация',
      subtitle: 'Найдено 47 280 ₽/год',
      detailTitle: 'AI-оптимизация',
      detailSubtitle: 'Подбор оптимального набора подписок и тарифов.',
      detailValue: '47 280 ₽/год',
      detailMeta: 'потенциальная экономия',
    ),
    _DashboardFeatureItem(
      icon: Icons.psychology_rounded,
      iconColor: Color(0xFFC65BDC),
      badge: 'Бета',
      title: 'AI-инсайды',
      subtitle: 'Корреляции и\nпсихопрофиль',
      detailTitle: 'AI-инсайды',
      detailSubtitle: 'Корреляции, привычки и скрытые паттерны в подписках.',
      detailValue: 'Бета',
      detailMeta: 'раздел в разработке',
    ),
  ];
  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        childAspectRatio: 1.18,
      ),
      itemBuilder: (context, index) {
        final item = _items[index];
        return _DashboardFeatureCard(
          item: item,
          onTap: () {
            final normalizedTitle = item.title.toLowerCase();
            final normalizedDetailTitle = item.detailTitle.toLowerCase();
            final isAiInsights = normalizedTitle.contains('инсайд') ||
                normalizedTitle.contains('инсайт') ||
                normalizedDetailTitle.contains('инсайд') ||
                normalizedDetailTitle.contains('инсайт') ||
                normalizedTitle.contains('insight') ||
                normalizedDetailTitle.contains('insight');

            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => isAiInsights
                    ? _DashboardAiInsightsFullScreen(
                        onOpenHomeTab: onOpenHomeTab,
                        onAddSubscription: onAddSubscription,
                      )
                    : _DashboardFeatureDetailScreen(
                        item: item,
                        onOpenHomeTab: onOpenHomeTab,
                        onAddSubscription: onAddSubscription,
                      ),
              ),
            );
          },
        );
      },
    );
  }
}

class _DashboardFeatureCard extends StatelessWidget {
  const _DashboardFeatureCard({required this.item, required this.onTap});

  final _DashboardFeatureItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final iconColor = item.iconColor;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final iconBackground = Color.lerp(
      iconColor,
      Theme.of(context).colorScheme.surface,
      isDark ? 0.18 : 0.10,
    )!;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 13),
        decoration: _dashboardCardDecoration(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconBackground,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(
                item.icon,
                size: 21,
                color: Colors.white,
              ),
            ),
            const Spacer(),
            if (item.badge != null) ...[
              _FeatureBadge(
                label: item.badge!,
                color: item.badgeColor ?? Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 7),
            ],
            Text(
              item.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: _inter(
                color: _dashboardText(context),
                fontSize: 15.5,
                height: 1.05,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.12,
              ),
            ),
            const SizedBox(height: 9),
            Text(
              item.subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: _inter(
                color: _dashboardMuted(context),
                fontSize: 13.2,
                height: 1.15,
                fontWeight: FontWeight.w500,
                letterSpacing: -0.05,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatureBadge extends StatelessWidget {
  const _FeatureBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.18 : 0.10),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: _inter(
          color: color,
          fontSize: 11.5,
          height: 1,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.05,
        ),
      ),
    );
  }
}


void _openDashboardDetailTab(
  BuildContext context,
  int value,
  ValueChanged<int>? onOpenHomeTab,
) {
  final navigator = Navigator.of(context);

  if (value == 0) {
    if (navigator.canPop()) {
      navigator.pop();
    }
    return;
  }

  onOpenHomeTab?.call(value);
  if (navigator.canPop()) {
    navigator.pop();
  }
}

class _DashboardDetailBottomBar extends StatelessWidget {
  const _DashboardDetailBottomBar({
    required this.currentIndex,
    required this.onTabSelected,
    required this.onAddPressed,
  });

  final int currentIndex;
  final ValueChanged<int> onTabSelected;
  final VoidCallback? onAddPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border(
          top: BorderSide(
            color: colorScheme.onSurface.withValues(alpha: isDark ? 0.12 : 0.08),
          ),
        ),
        boxShadow: [
          if (!isDark)
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 18,
              offset: const Offset(0, -6),
            ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 72,
          child: Row(
            children: [
              Expanded(
                child: _DashboardDetailBottomTab(
                  icon: Icons.dashboard_outlined,
                  label: 'Главная',
                  selected: currentIndex == 0,
                  onTap: () => onTabSelected(0),
                ),
              ),
              Expanded(
                child: _DashboardDetailBottomTab(
                  icon: Icons.storefront_rounded,
                  label: 'Маркет',
                  selected: currentIndex == 1,
                  onTap: () => onTabSelected(1),
                ),
              ),
              SizedBox(
                width: 62,
                child: Center(
                  child: _DashboardDetailAddButton(onTap: onAddPressed),
                ),
              ),
              Expanded(
                child: _DashboardDetailBottomTab(
                  icon: Icons.dynamic_feed_outlined,
                  label: 'Лента',
                  selected: currentIndex == 2,
                  onTap: () => onTabSelected(2),
                ),
              ),
              Expanded(
                child: _DashboardDetailBottomTab(
                  icon: Icons.person_outline,
                  label: 'Профиль',
                  selected: currentIndex == 3,
                  onTap: () => onTabSelected(3),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashboardDetailBottomTab extends StatelessWidget {
  const _DashboardDetailBottomTab({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final activeColor = theme.colorScheme.primary;
    final inactiveColor = theme.colorScheme.onSurface.withValues(
      alpha: theme.brightness == Brightness.dark ? 0.66 : 0.56,
    );
    final color = selected ? activeColor : inactiveColor;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.only(top: 7, bottom: 6),
        child: AnimatedScale(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          scale: selected ? 1.0 : 0.96,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutCubic,
                width: 34,
                height: 28,
                decoration: BoxDecoration(
                  color: selected
                      ? activeColor.withValues(alpha: 0.12)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: selected ? 21 : 20, color: color),
              ),
              const SizedBox(height: 4),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutCubic,
                style: TextStyle(
                  color: color,
                  fontSize: selected ? 10.8 : 10.5,
                  height: 1,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  letterSpacing: -0.08,
                ),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashboardDetailAddButton extends StatelessWidget {
  const _DashboardDetailAddButton({required this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final accentColor = Theme.of(context).colorScheme.primary;

    return Material(
      color: accentColor.withValues(alpha: 0.86),
      borderRadius: BorderRadius.circular(16),
      elevation: 0,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: const SizedBox(
          width: 44,
          height: 44,
          child: Icon(
            Icons.add,
            color: Colors.white,
            size: 24,
          ),
        ),
      ),
    );
  }
}

class _DashboardFeatureDetailScreen extends StatelessWidget {
  const _DashboardFeatureDetailScreen({
    required this.item,
    required this.onOpenHomeTab,
    required this.onAddSubscription,
  });

  final _DashboardFeatureItem item;
  final ValueChanged<int>? onOpenHomeTab;
  final VoidCallback? onAddSubscription;

  @override
  Widget build(BuildContext context) {
    final normalizedTitle = item.title.toLowerCase();
    final normalizedDetailTitle = item.detailTitle.toLowerCase();
    final isAiInsights = normalizedTitle.contains('инсайд') ||
        normalizedTitle.contains('инсайт') ||
        normalizedDetailTitle.contains('инсайд') ||
        normalizedDetailTitle.contains('инсайт') ||
        normalizedTitle.contains('insight') ||
        normalizedDetailTitle.contains('insight');

    if (isAiInsights) {
      return _DashboardAiInsightsFullScreen(
        onOpenHomeTab: onOpenHomeTab,
        onAddSubscription: onAddSubscription,
      );
    }
    if (item.detailTitle == 'Аналитика') {
      return _AnalyticsDashboardDetailScreen(
        onOpenHomeTab: onOpenHomeTab,
        onAddSubscription: onAddSubscription,
      );
    }
    if (item.detailTitle == 'Рекомендации') {
      return _RecommendationsDashboardDetailScreen(
        onOpenHomeTab: onOpenHomeTab,
        onAddSubscription: onAddSubscription,
      );
    }
    if (item.detailTitle == 'AI-оптимизация') {
      return _AiOptimizationDashboardDetailScreen(
        onOpenHomeTab: onOpenHomeTab,
        onAddSubscription: onAddSubscription,
      );
    }
    if (item.detailTitle == 'Сценарии') {
      return _ScenariosDashboardDetailScreen(
        title: 'Сценарии',
        onOpenHomeTab: onOpenHomeTab,
        onAddSubscription: onAddSubscription,
      );
    }
    if (item.detailTitle == 'Юр. ассистент') {
      return _LegalAssistantDashboardDetailScreen(
        onOpenHomeTab: onOpenHomeTab,
        onAddSubscription: onAddSubscription,
      );
    }
    if (item.detailTitle == 'Календарь') {
      return const CalendarScreen();
    }
    if (item.detailTitle == 'Индекс нагрузки') {
      return _LoadIndexDashboardDetailScreen(
        onOpenHomeTab: onOpenHomeTab,
        onAddSubscription: onAddSubscription,
      );
    }
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      bottomNavigationBar: _DashboardDetailBottomBar(
        currentIndex: 0,
        onTabSelected: (value) => _openDashboardDetailTab(context, value, onOpenHomeTab),
        onAddPressed: onAddSubscription,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 22),
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                ),
                Expanded(
                  child: Text(
                    item.detailTitle,
                    textAlign: TextAlign.center,
                    style: _inter(
                      color: _dashboardText(context),
                      fontSize: 19,
                      height: 1,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.25,
                    ),
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: _dashboardCardDecoration(context, radius: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: item.iconColor,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(item.icon, color: Colors.white, size: 27),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    item.detailTitle,
                    style: _inter(
                      color: _dashboardText(context),
                      fontSize: 24,
                      height: 1.05,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.35,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    item.detailSubtitle,
                    style: _inter(
                      color: _dashboardMuted(context),
                      fontSize: 13.2,
                      height: 1.35,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: item.iconColor.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.detailValue,
                          style: _inter(
                            color: item.iconColor,
                            fontSize: 26,
                            height: 1,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.4,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          item.detailMeta,
                          style: _inter(
                            color: _dashboardMuted(context),
                            fontSize: 13,
                            height: 1.2,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}







class _DashboardAiInsightsFullScreen extends StatelessWidget {
  const _DashboardAiInsightsFullScreen({
    required this.onOpenHomeTab,
    required this.onAddSubscription,
  });

  final ValueChanged<int>? onOpenHomeTab;
  final VoidCallback? onAddSubscription;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      bottomNavigationBar: _DashboardDetailBottomBar(
        currentIndex: 0,
        onTabSelected: (value) => _openDashboardDetailTab(context, value, onOpenHomeTab),
        onAddPressed: onAddSubscription,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              _AiInsightsHeader(),
              SizedBox(height: 22),
              _AiInsightsPsychotypeCard(),
              SizedBox(height: 18),
              _LoadIndexCompareCard(),
              SizedBox(height: 18),
              _AiInsightsMetricGrid(),
              SizedBox(height: 14),
              _AiInsightsImpulsivityCard(),
              SizedBox(height: 18),
              _AiInsightsHiddenCorrelationsSection(),
              SizedBox(height: 18),
              _LoadIndexInsightCards(),
            ],
          ),
        ),
      ),
    );
  }
}

class _AiInsightsHeader extends StatelessWidget {
  const _AiInsightsHeader();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.of(context).pop(),
              child: Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 21,
                  color: _dashboardText(context),
                ),
              ),
            ),
            Text(
              'AI-инсайды',
              style: _inter(
                color: _dashboardText(context),
                fontSize: 25,
                height: 1,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.35,
              ),
            ),
          ],
        ),
        const SizedBox(height: 9),
        Text(
          'Корреляции, психопрофиль · Бета',
          style: _inter(
            color: _dashboardMuted(context),
            fontSize: 14.5,
            height: 1.15,
            fontWeight: FontWeight.w500,
            letterSpacing: -0.08,
          ),
        ),
      ],
    );
  }
}

class _AiInsightsLoadIndexSection extends StatelessWidget {
  const _AiInsightsLoadIndexSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _LoadIndexHeroCard(),
        const SizedBox(height: 24),
        const _LoadIndexCompareCard(),
        const SizedBox(height: 18),
        const _LoadIndexInsightCards(),
      ],
    );
  }
}

class _AiInsightsPsychotypeCard extends StatelessWidget {
  const _AiInsightsPsychotypeCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFF151821),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.11),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -36,
            top: -42,
            child: Container(
              width: 154,
              height: 154,
              decoration: BoxDecoration(
                color: const Color(0xFF8B5CF6).withValues(alpha: 0.13),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF8B5CF6),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'ПСИХОТИП',
                    style: _inter(
                      color: Colors.white,
                      fontSize: 11.2,
                      height: 1,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.35,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 58,
                      height: 58,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: const Color(0xFF8B5CF6),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        'IE',
                        style: _inter(
                          color: Colors.white,
                          fontSize: 22,
                          height: 1,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Импульсивный\nэксплорер',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: _inter(
                              color: Colors.white,
                              fontSize: 23,
                              height: 0.96,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.45,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              const Icon(
                                Icons.flash_on_rounded,
                                color: Color(0xFFFF8A00),
                                size: 14,
                              ),
                              const SizedBox(width: 5),
                              Expanded(
                                child: Text(
                                  '287 событий проанализировано',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: _inter(
                                    color: Colors.white.withValues(alpha: 0.62),
                                    fontSize: 12.4,
                                    height: 1,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: -0.04,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                Container(
                  height: 1,
                  color: Colors.white.withValues(alpha: 0.08),
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.flash_on_rounded,
                                color: Color(0xFFFF8A00),
                                size: 18,
                              ),
                              const SizedBox(width: 7),
                              Text(
                                'Индекс нагрузки',
                                style: _inter(
                                  color: Colors.white,
                                  fontSize: 15.5,
                                  height: 1,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.10,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 7),
                          Text(
                            'Москва · М · 30–35 лет\nот среднего по вашему сегменту',
                            style: _inter(
                              color: Colors.white.withValues(alpha: 0.54),
                              fontSize: 11.8,
                              height: 1.18,
                              fontWeight: FontWeight.w500,
                              letterSpacing: -0.02,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '127%',
                          style: _inter(
                            color: const Color(0xFFFF8A1C),
                            fontSize: 41,
                            height: 0.92,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -1.5,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'нагрузка',
                          style: _inter(
                            color: const Color(0xFFFF8A1C),
                            fontSize: 12.6,
                            height: 1,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.05,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AiInsightsMetricGrid extends StatelessWidget {
  const _AiInsightsMetricGrid();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: const [
        Expanded(
          child: _AiInsightsMetricCard(
            icon: Icons.nightlight_round,
            label: 'НОЧНЫЕ',
            labelColor: Color(0xFFE53935),
            value: '68%',
            description: 'оформлены после\n23:00',
            switchOn: false,
          ),
        ),
        SizedBox(width: 14),
        Expanded(
          child: _AiInsightsMetricCard(
            icon: Icons.hourglass_top_rounded,
            label: 'ТРИАЛЫ',
            labelColor: Color(0xFFF4A000),
            value: '38%',
            description: 'переходят в платные',
            switchOn: true,
          ),
        ),
      ],
    );
  }
}

class _AiInsightsMetricCard extends StatelessWidget {
  const _AiInsightsMetricCard({
    required this.icon,
    required this.label,
    required this.labelColor,
    required this.value,
    required this.description,
    required this.switchOn,
  });

  final IconData icon;
  final String label;
  final Color labelColor;
  final String value;
  final String description;
  final bool switchOn;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 132),
      padding: const EdgeInsets.fromLTRB(14, 13, 13, 13),
      decoration: _dashboardCardDecoration(context, radius: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: labelColor, size: 15),
              const SizedBox(width: 7),
              Text(
                label,
                style: _inter(
                  color: labelColor,
                  fontSize: 11.4,
                  height: 1,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.45,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: _inter(
              color: _dashboardText(context),
              fontSize: 25,
              height: 1,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.8,
            ),
          ),
          const SizedBox(height: 9),
          Text(
            description,
            style: _inter(
              color: _dashboardMuted(context),
              fontSize: 13.2,
              height: 1.2,
              fontWeight: FontWeight.w500,
              letterSpacing: -0.05,
            ),
          ),
          const SizedBox(height: 10),
          _AiInsightSwitchVisual(isOn: switchOn),
        ],
      ),
    );
  }
}

class _AiInsightsImpulsivityCard extends StatelessWidget {
  const _AiInsightsImpulsivityCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(17, 14, 17, 14),
      decoration: _dashboardCardDecoration(context, radius: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.flash_on_rounded,
                color: Color(0xFF8B5CF6),
                size: 16,
              ),
              const SizedBox(width: 8),
              Text(
                'ИМПУЛЬСИВНОСТЬ',
                style: _inter(
                  color: const Color(0xFF8B5CF6),
                  fontSize: 12.2,
                  height: 1,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.35,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '8.4',
                style: _inter(
                  color: _dashboardText(context),
                  fontSize: 27,
                  height: 1,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.8,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 3, bottom: 4),
                child: Text(
                  '/10',
                  style: _inter(
                    color: _dashboardMuted(context),
                    fontSize: 15,
                    height: 1,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    'Кулдаун 24 часа на новые подписки',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: _inter(
                      color: _dashboardMuted(context),
                      fontSize: 13.2,
                      height: 1.2,
                      fontWeight: FontWeight.w500,
                      letterSpacing: -0.05,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const _AiInsightSwitchVisual(isOn: true),
        ],
      ),
    );
  }
}


class _AiInsightsHiddenCorrelationsSection extends StatelessWidget {
  const _AiInsightsHiddenCorrelationsSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        Text(
          'Скрытые корреляции',
          style: TextStyle(
            fontSize: 19,
            height: 1.08,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.28,
            color: Color(0xFF111111),
          ),
        ),
        SizedBox(height: 14),
        _AiInsightsCorrelationCard(
          icons: [
            Icons.restaurant_rounded,
            Icons.fitness_center_rounded,
            Icons.desktop_mac_rounded,
          ],
          accentColor: Color(0xFF9A6BFF),
          badgeText: 'r = 0.74',
          text: 'Доставка еды +30% в вечера с Netflix после\n23:00',
        ),
        SizedBox(height: 12),
        _AiInsightsCorrelationCard(
          icons: [
            Icons.fitness_center_rounded,
            Icons.compare_arrows_rounded,
            Icons.music_note_rounded,
          ],
          accentColor: Color(0xFF16A34A),
          badgeText: 'r = 0.81',
          text: 'Spotify ×2.3 в дни тренировок — обоснованная\nподписка',
        ),
      ],
    );
  }
}

class _AiInsightsCorrelationCard extends StatelessWidget {
  const _AiInsightsCorrelationCard({
    required this.icons,
    required this.accentColor,
    required this.badgeText,
    required this.text,
  });

  final List<IconData> icons;
  final Color accentColor;
  final String badgeText;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF111113),
            Color(0xFF171719),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.07),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ...List.generate(icons.length, (index) {
                return Padding(
                  padding: EdgeInsets.only(right: index == icons.length - 1 ? 0 : 9),
                  child: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      icons[index],
                      color: accentColor,
                      size: 22,
                    ),
                  ),
                );
              }),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  badgeText,
                  style: _inter(
                    color: accentColor,
                    fontSize: 13.5,
                    height: 1,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            text,
            style: _inter(
              color: Colors.white,
              fontSize: 15.8,
              height: 1.25,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.18,
            ),
          ),
        ],
      ),
    );
  }
}

class _AiInsightSwitchVisual extends StatelessWidget {
  const _AiInsightSwitchVisual({required this.isOn});

  final bool isOn;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 26,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: isOn ? const Color(0xFF16A34A) : const Color(0xFFDADCE0),
        borderRadius: BorderRadius.circular(999),
      ),
      child: AnimatedAlign(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        alignment: isOn ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.10),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoadIndexDashboardDetailScreen extends StatelessWidget {
  const _LoadIndexDashboardDetailScreen({
    required this.onOpenHomeTab,
    required this.onAddSubscription,
  });

  final ValueChanged<int>? onOpenHomeTab;
  final VoidCallback? onAddSubscription;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      bottomNavigationBar: _DashboardDetailBottomBar(
        currentIndex: 0,
        onTabSelected: (value) => _openDashboardDetailTab(context, value, onOpenHomeTab),
        onAddPressed: onAddSubscription,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
          children: const [
            _LoadIndexHeader(),
            SizedBox(height: 28),
            _LoadIndexHeroCard(),
            SizedBox(height: 24),
            _LoadIndexCompareCard(),
            SizedBox(height: 18),
            _LoadIndexInsightCards(),
          ],
        ),
      ),
    );
  }
}

class _LoadIndexHeader extends StatelessWidget {
  const _LoadIndexHeader();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.of(context).pop(),
              child: Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 21,
                  color: _dashboardText(context),
                ),
              ),
            ),
            Text(
              'Индекс нагрузки',
              style: _inter(
                color: _dashboardText(context),
                fontSize: 25,
                height: 1,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.35,
              ),
            ),
          ],
        ),
        const SizedBox(height: 9),
        Text(
          'Москва · М · 30–35 лет',
          style: _inter(
            color: _dashboardMuted(context),
            fontSize: 14.5,
            height: 1.15,
            fontWeight: FontWeight.w500,
            letterSpacing: -0.08,
          ),
        ),
      ],
    );
  }
}

class _LoadIndexHeroCard extends StatelessWidget {
  const _LoadIndexHeroCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFF111214),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20,
            top: -30,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF8B5CF6).withValues(alpha: 0.26),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.bar_chart_rounded,
                        size: 16,
                        color: Color(0xFFA78BFA),
                      ),
                      const SizedBox(width: 7),
                      Text(
                        'ВАША НАГРУЗКА',
                        style: _inter(
                          color: const Color(0xFFC4B5FD),
                          fontSize: 13,
                          height: 1,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 26),
                Text(
                  '127%',
                  style: _inter(
                    color: const Color(0xFFFFC21A),
                    fontSize: 45,
                    height: 0.95,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -1.6,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'от среднего по вашему сегменту',
                  style: _inter(
                    color: Colors.white.withValues(alpha: 0.78),
                    fontSize: 15,
                    height: 1.22,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadIndexCompareCard extends StatelessWidget {
  const _LoadIndexCompareCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 22),
      decoration: _dashboardCardDecoration(context, radius: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.balance_rounded,
                size: 24,
                color: Color(0xFF8B5CF6),
              ),
              const SizedBox(width: 10),
              Text(
                'Сравнение по категориям',
                style: _inter(
                  color: _dashboardText(context),
                  fontSize: 19,
                  height: 1.08,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.25,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const _LoadCompareRow(
            title: 'Развлечения',
            value: '+42%',
            progress: 0.75,
            color: Color(0xFFFFC21A),
            valueColor: Color(0xFFE53935),
          ),
          const SizedBox(height: 14),
          const _LoadCompareRow(
            title: 'AI и Софт',
            value: '+148%',
            progress: 0.88,
            color: Color(0xFFE53935),
            valueColor: Color(0xFFE53935),
          ),
          const SizedBox(height: 14),
          const _LoadCompareRow(
            title: 'Музыка',
            value: '+10%',
            progress: 0.55,
            color: Color(0xFF8B5CF6),
            valueColor: Color(0xFF555555),
          ),
          const SizedBox(height: 14),
          const _LoadCompareRow(
            title: 'Образование',
            value: '−24%',
            progress: 0.42,
            color: Color(0xFF16A34A),
            valueColor: Color(0xFF16A34A),
          ),
          const SizedBox(height: 14),
          const _LoadCompareRow(
            title: 'Здоровье',
            value: '−60%',
            progress: 0.18,
            color: Color(0xFF16A34A),
            valueColor: Color(0xFF16A34A),
          ),
        ],
      ),
    );
  }
}

class _LoadCompareRow extends StatelessWidget {
  const _LoadCompareRow({
    required this.title,
    required this.value,
    required this.progress,
    required this.color,
    required this.valueColor,
  });

  final String title;
  final String value;
  final double progress;
  final Color color;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: _inter(
                  color: _dashboardText(context),
                  fontSize: 15,
                  height: 1.08,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.1,
                ),
              ),
            ),
            Text(
              value,
              style: _inter(
                color: valueColor,
                fontSize: 14,
                height: 1,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 7,
            backgroundColor: const Color(0xFFEDEDED),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}



class _LoadIndexInsightCards extends StatelessWidget {
  const _LoadIndexInsightCards();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: const [
        _LoadIndexInsightCard(
          icon: Icons.emoji_events_rounded,
          iconColor: Color(0xFFEAB308),
          iconBackground: Color(0xFFFFF7D6),
          title: 'Топ 18% по AI',
          subtitle: 'Вы тратите на AI больше, чем 82% людей\nвашего сегмента',
        ),
        SizedBox(height: 10),
        _LoadIndexInsightCard(
          icon: Icons.local_fire_department_rounded,
          iconColor: Color(0xFFE53935),
          iconBackground: Color(0xFFFFEEF0),
          title: 'Зона риска',
          subtitle: 'Развлечения растут на 8% в месяц — выше\nнормы',
        ),
      ],
    );
  }
}

class _LoadIndexInsightCard extends StatelessWidget {
  const _LoadIndexInsightCard({
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
      decoration: _dashboardCardDecoration(context, radius: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 42,
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              icon,
              size: 20,
              color: iconColor,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: _inter(
                    color: _dashboardText(context),
                    fontSize: 16,
                    height: 1.05,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: _inter(
                    color: _dashboardMuted(context),
                    fontSize: 13.5,
                    height: 1.18,
                    fontWeight: FontWeight.w400,
                    letterSpacing: -0.05,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LegalAssistantDashboardDetailScreen extends StatelessWidget {
  const _LegalAssistantDashboardDetailScreen({
    required this.onOpenHomeTab,
    required this.onAddSubscription,
  });

  final ValueChanged<int>? onOpenHomeTab;
  final VoidCallback? onAddSubscription;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      bottomNavigationBar: _DashboardDetailBottomBar(
        currentIndex: 0,
        onTabSelected: (value) => _openDashboardDetailTab(context, value, onOpenHomeTab),
        onAddPressed: onAddSubscription,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
          children: const [
            _LegalAssistantHeader(),
            SizedBox(height: 24),
            _LegalAssistantStatsRow(),
            SizedBox(height: 26),
            _LegalAssistantDisputesSection(),
            SizedBox(height: 18),
            _LegalAssistantDiscoveryCard(),
          ],
        ),
      ),
    );
  }
}

class _LegalAssistantHeader extends StatelessWidget {
  const _LegalAssistantHeader();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.of(context).pop(),
              child: Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 21,
                  color: _dashboardText(context),
                ),
              ),
            ),
            Text(
              'Юр. ассистент',
              style: _inter(
                color: _dashboardText(context),
                fontSize: 25,
                height: 1,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.35,
              ),
            ),
          ],
        ),
        const SizedBox(height: 9),
        Text(
          'Гарантия отмены · ст. 32 ЗоЗПП РФ',
          style: _inter(
            color: _dashboardMuted(context),
            fontSize: 14.5,
            height: 1.15,
            fontWeight: FontWeight.w500,
            letterSpacing: -0.08,
          ),
        ),
      ],
    );
  }
}

class _LegalAssistantStatsRow extends StatelessWidget {
  const _LegalAssistantStatsRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: const [
        Expanded(
          child: _LegalAssistantStatCard(
            value: '94%',
            label: 'побед',
            color: Color(0xFFFFC928),
          ),
        ),
        SizedBox(width: 9),
        Expanded(
          child: _LegalAssistantStatCard(
            value: '8 940₽',
            label: 'возвращено',
            color: Color(0xFF22C55E),
          ),
        ),
        SizedBox(width: 9),
        Expanded(
          child: _LegalAssistantStatCard(
            value: '12',
            label: 'авто-дел',
            color: Color(0xFFA78BFA),
          ),
        ),
      ],
    );
  }
}

class _LegalAssistantStatCard extends StatelessWidget {
  const _LegalAssistantStatCard({
    required this.value,
    required this.label,
    required this.color,
  });

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72,
      padding: const EdgeInsets.fromLTRB(13, 13, 12, 12),
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _inter(
              color: color,
              fontSize: 18.5,
              height: 1,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.25,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _inter(
              color: Colors.white.withValues(alpha: 0.74),
              fontSize: 11.8,
              height: 1,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.55,
            ),
          ),
        ],
      ),
    );
  }
}

class _LegalAssistantDiscoveryCard extends StatelessWidget {
  const _LegalAssistantDiscoveryCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F3FF),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE1D3FF), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.92),
              borderRadius: BorderRadius.circular(5),
            ),
            child: Text(
              'AI ОБНАРУЖИЛ',
              style: _inter(
                color: const Color(0xFF8B5CF6),
                fontSize: 12.4,
                height: 1,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Незаконное повышение цен IVI на 35%',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: _inter(
              color: _dashboardText(context),
              fontSize: 15.8,
              height: 1.18,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.14,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'К жалобе уже присоединились 1247 пользователей.',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: _inter(
              color: _dashboardMuted(context),
              fontSize: 13.6,
              height: 1.28,
              fontWeight: FontWeight.w400,
              letterSpacing: -0.04,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 42,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'Присоединиться',
                    style: _inter(
                      color: Colors.white,
                      fontSize: 13.8,
                      height: 1,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.08,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  height: 42,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.black.withValues(alpha: 0.04)),
                  ),
                  child: Text(
                    'Подробнее',
                    style: _inter(
                      color: _dashboardText(context),
                      fontSize: 13.8,
                      height: 1,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.08,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LegalAssistantDisputesSection extends StatelessWidget {
  const _LegalAssistantDisputesSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Builder(
          builder: (context) => Text(
            'Активные оспаривания',
            style: _inter(
              color: _dashboardText(context),
              fontSize: 19,
              height: 1,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.28,
            ),
          ),
        ),
        SizedBox(height: 18),
        _LegalAssistantDisputeCard(
          status: 'В ПРОЦЕССЕ',
          title: 'Незаконное списание Yandex Plus',
          description: 'Списано 399 ₽ после отмены. AI отправил претензию 12 мая.',
          date: 'Ожидание · 3 дня',
          amount: '−399 ₽',
          accentColor: Color(0xFFCC2F2F),
          backgroundColor: Color(0xFFFFF6F6),
          borderColor: Color(0xFFFFC6C6),
          statusIcon: Icons.circle,
        ),
        SizedBox(height: 14),
        _LegalAssistantDisputeCard(
          status: 'ВОЗВРАЩЕНО',
          title: 'Двойное списание VK Music',
          description: 'AI добился возврата за 2 дня без участия пользователя.',
          date: 'Возврат · 4 мая',
          amount: '+299 ₽',
          accentColor: Color(0xFF16A34A),
          backgroundColor: Color(0xFFF2FBF5),
          borderColor: Color(0xFFB7F0C9),
          statusIcon: Icons.check_circle_rounded,
        ),
      ],
    );
  }
}


class _LegalAssistantDisputeCard extends StatelessWidget {
  const _LegalAssistantDisputeCard({
    required this.status,
    required this.title,
    required this.description,
    required this.date,
    required this.amount,
    required this.accentColor,
    required this.backgroundColor,
    required this.borderColor,
    required this.statusIcon,
  });

  final String status;
  final String title;
  final String description;
  final String date;
  final String amount;
  final Color accentColor;
  final Color backgroundColor;
  final Color borderColor;
  final IconData statusIcon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(statusIcon, size: 15, color: accentColor.withValues(alpha: 0.85)),
              const SizedBox(width: 9),
              Text(
                status,
                style: _inter(
                  color: accentColor,
                  fontSize: 12.2,
                  height: 1,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.7,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: _inter(
              color: _dashboardText(context),
              fontSize: 15.8,
              height: 1.15,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.14,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: _inter(
              color: _dashboardMuted(context),
              fontSize: 13.6,
              height: 1.28,
              fontWeight: FontWeight.w400,
              letterSpacing: -0.04,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  date,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _inter(
                    color: accentColor,
                    fontSize: 13.2,
                    height: 1,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.04,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                amount,
                style: _inter(
                  color: amount.startsWith('+') ? const Color(0xFF16A34A) : _dashboardText(context),
                  fontSize: 14.5,
                  height: 1,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.08,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CalendarDashboardDetailScreen extends StatelessWidget {
  const _CalendarDashboardDetailScreen({
    required this.onOpenHomeTab,
    required this.onAddSubscription,
  });

  final ValueChanged<int>? onOpenHomeTab;
  final VoidCallback? onAddSubscription;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      bottomNavigationBar: _DashboardDetailBottomBar(
        currentIndex: 0,
        onTabSelected: (value) => _openDashboardDetailTab(context, value, onOpenHomeTab),
        onAddPressed: onAddSubscription,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
          children: [
            Row(
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.of(context).pop(),
                  child: Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 21,
                      color: _dashboardText(context),
                    ),
                  ),
                ),
                Text(
                  'Календарь',
                  style: _inter(
                    color: _dashboardText(context),
                    fontSize: 25,
                    height: 1,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.35,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 9),
            Text(
              'Май 2026 · 20 платежей',
              style: _inter(
                color: _dashboardMuted(context),
                fontSize: 14.5,
                height: 1.15,
                fontWeight: FontWeight.w500,
                letterSpacing: -0.08,
              ),
            ),
            const SizedBox(height: 24),
            const _DashboardCalendarMonthCard(),
            const SizedBox(height: 22),
            const _DashboardCalendarPaymentsSection(),
          ],
        ),
      ),
    );
  }
}

class _DashboardCalendarMonthCard extends StatelessWidget {
  const _DashboardCalendarMonthCard();

  static const List<String> _weekdays = ['ПН', 'ВТ', 'СР', 'ЧТ', 'ПТ', 'СБ', 'ВС'];

  static const List<_CalendarDayItem> _days = [
    _CalendarDayItem('28', muted: true),
    _CalendarDayItem('29', muted: true),
    _CalendarDayItem('30', muted: true),
    _CalendarDayItem('1'),
    _CalendarDayItem('2', event: true),
    _CalendarDayItem('3'),
    _CalendarDayItem('4', event: true),
    _CalendarDayItem('5'),
    _CalendarDayItem('6', event: true),
    _CalendarDayItem('7'),
    _CalendarDayItem('8'),
    _CalendarDayItem('9', event: true),
    _CalendarDayItem('10'),
    _CalendarDayItem('11'),
    _CalendarDayItem('12', event: true),
    _CalendarDayItem('13'),
    _CalendarDayItem('14'),
    _CalendarDayItem('15', selected: true),
    _CalendarDayItem('16', event: true),
    _CalendarDayItem('17'),
    _CalendarDayItem('18', event: true),
    _CalendarDayItem('19'),
    _CalendarDayItem('20'),
    _CalendarDayItem('21', event: true),
    _CalendarDayItem('22'),
    _CalendarDayItem('23', event: true),
    _CalendarDayItem('24'),
    _CalendarDayItem('25'),
    _CalendarDayItem('26', event: true),
    _CalendarDayItem('27'),
    _CalendarDayItem('28'),
    _CalendarDayItem('29', event: true),
    _CalendarDayItem('30'),
    _CalendarDayItem('31'),
    _CalendarDayItem('1', muted: true),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 22),
      decoration: _dashboardCardDecoration(context, radius: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Май 2026',
                  style: _inter(
                    color: _dashboardText(context),
                    fontSize: 16.8,
                    height: 1,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
              const _CalendarArrowButton(icon: Icons.chevron_left_rounded),
              const SizedBox(width: 10),
              const _CalendarArrowButton(icon: Icons.chevron_right_rounded),
            ],
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              for (final day in _weekdays)
                Expanded(
                  child: Center(
                    child: Text(
                      day,
                      style: _inter(
                        color: _dashboardMuted(context),
                        fontSize: 12.4,
                        height: 1,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.12,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          GridView.builder(
            itemCount: _days.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 6,
              crossAxisSpacing: 6,
              childAspectRatio: 1,
            ),
            itemBuilder: (context, index) {
              return _CalendarDayCell(item: _days[index]);
            },
          ),
        ],
      ),
    );
  }
}

class _CalendarDayItem {
  const _CalendarDayItem(
    this.label, {
    this.event = false,
    this.selected = false,
    this.muted = false,
  });

  final String label;
  final bool event;
  final bool selected;
  final bool muted;
}

class _CalendarArrowButton extends StatelessWidget {
  const _CalendarArrowButton({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        shape: BoxShape.circle,
        border: Border.all(color: _dashboardBorder(context)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Icon(icon, size: 22, color: _dashboardText(context)),
    );
  }
}

class _CalendarDayCell extends StatelessWidget {
  const _CalendarDayCell({required this.item});

  final _CalendarDayItem item;

  @override
  Widget build(BuildContext context) {
    const purple = Color(0xFF8B5CF6);
    const yellow = Color(0xFFFFC21A);
    final surface = Theme.of(context).colorScheme.surface;
    final background = item.selected
        ? const Color(0xFF101010)
        : item.event
            ? purple.withValues(alpha: 0.08)
            : _dashboardText(context).withValues(alpha: item.muted ? 0.025 : 0.035);
    final textColor = item.selected
        ? Colors.white
        : item.event
            ? purple
            : item.muted
                ? _dashboardMuted(context).withValues(alpha: 0.36)
                : _dashboardText(context).withValues(alpha: 0.74);

    return Container(
      decoration: BoxDecoration(
        color: background == Colors.transparent ? surface : background,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            item.label,
            style: _inter(
              color: textColor,
              fontSize: 12.5,
              height: 1,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.05,
            ),
          ),
          const SizedBox(height: 4),
          SizedBox(
            height: 4,
            child: item.event || item.selected
                ? Container(
                    width: 4,
                    height: 4,
                    decoration: BoxDecoration(
                      color: item.selected ? yellow : purple,
                      shape: BoxShape.circle,
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}




class _DashboardCalendarPaymentsSection extends StatelessWidget {
  const _DashboardCalendarPaymentsSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        _DashboardCalendarPaymentsHeader(),
        SizedBox(height: 8),
        _DashboardCalendarPaymentCard(
          icon: Icons.bolt_rounded,
          iconColor: Color(0xFF0FA37F),
          title: 'ChatGPT Plus',
          subtitle: 'Ежемесячно',
          price: '1 990 ₽',
        ),
        SizedBox(height: 8),
        _DashboardCalendarPaymentCard(
          icon: Icons.palette_rounded,
          iconColor: Color(0xFF9B7AF5),
          title: 'Figma Pro',
          subtitle: 'Ежемесячно',
          price: '990 ₽',
        ),
        SizedBox(height: 8),
        _DashboardCalendarPaymentCard(
          icon: Icons.article_outlined,
          iconColor: Color(0xFF1BA8E5),
          title: 'Medium',
          subtitle: 'Ежемесячно',
          price: '450 ₽',
        ),
        SizedBox(height: 22),
        _DashboardCalendarTrialsHeader(),
        SizedBox(height: 10),
        _DashboardCalendarTrialCard(),
      ],
    );
  }
}

class _DashboardCalendarPaymentsHeader extends StatelessWidget {
  const _DashboardCalendarPaymentsHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            '18 мая · 3 списания',
            style: _inter(
              color: _dashboardText(context),
              fontSize: 16.8,
              height: 1.08,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.28,
            ),
          ),
        ),
        Text(
          '3 430 ₽',
          style: _inter(
            color: _dashboardText(context),
            fontSize: 16.8,
            height: 1.08,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.25,
          ),
        ),
      ],
    );
  }
}

class _DashboardCalendarPaymentCard extends StatelessWidget {
  const _DashboardCalendarPaymentCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.price,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String price;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(15, 12, 15, 12),
      decoration: _dashboardCardDecoration(context, radius: 16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconColor,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, size: 21, color: Colors.white),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _inter(
                    color: _dashboardText(context),
                    fontSize: 14.6,
                    height: 1.05,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.16,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: _inter(
                    color: _dashboardMuted(context),
                    fontSize: 12.2,
                    height: 1,
                    fontWeight: FontWeight.w500,
                    letterSpacing: -0.08,
                  ),
                ),
              ],
            ),
          ),
          Text(
            price,
            style: _inter(
              color: _dashboardText(context),
              fontSize: 14.8,
              height: 1,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.12,
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardCalendarTrialsHeader extends StatelessWidget {
  const _DashboardCalendarTrialsHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            'Активные триалы',
            style: _inter(
              color: _dashboardText(context),
              fontSize: 16.8,
              height: 1.08,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.28,
            ),
          ),
        ),
        Text(
          '2 истекают',
          style: _inter(
            color: const Color(0xFFF59E0B),
            fontSize: 14.4,
            height: 1.05,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.1,
          ),
        ),
      ],
    );
  }
}

class _DashboardCalendarTrialCard extends StatelessWidget {
  const _DashboardCalendarTrialCard();

  @override
  Widget build(BuildContext context) {
    const orange = Color(0xFFF97316);
    const yellow = Color(0xFFFFD84D);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEE),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: yellow.withValues(alpha: 0.72), width: 1),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Icon(Icons.music_note_rounded, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Apple Music',
                      style: _inter(
                        color: _dashboardText(context),
                        fontSize: 14.6,
                        height: 1.05,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.15,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Истекает через 4 дня',
                      style: _inter(
                        color: const Color(0xFFB45309),
                        fontSize: 12.3,
                        height: 1,
                        fontWeight: FontWeight.w500,
                        letterSpacing: -0.08,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '4',
                style: _inter(
                  color: orange,
                  fontSize: 20,
                  height: 1,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.25,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            height: 38,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(9),
            ),
            alignment: Alignment.center,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.notifications_rounded, color: Colors.white, size: 15),
                const SizedBox(width: 7),
                Text(
                  'Отменить до списания',
                  style: _inter(
                    color: Colors.white,
                    fontSize: 13.0,
                    height: 1,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.05,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}



class _ScenariosDashboardDetailScreen extends StatelessWidget {
  const _ScenariosDashboardDetailScreen({
    required this.title,
    required this.onOpenHomeTab,
    required this.onAddSubscription,
  });

  final String title;
  final ValueChanged<int>? onOpenHomeTab;
  final VoidCallback? onAddSubscription;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      bottomNavigationBar: _DashboardDetailBottomBar(
        currentIndex: 0,
        onTabSelected: (value) => _openDashboardDetailTab(context, value, onOpenHomeTab),
        onAddPressed: onAddSubscription,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
          children: [
            Row(
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.of(context).pop(),
                  child: Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 21,
                      color: _dashboardText(context),
                    ),
                  ),
                ),
                Text(
                  title,
                  style: _inter(
                    color: _dashboardText(context),
                    fontSize: 25,
                    height: 1,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.35,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 9),
            Text(
              'What-if моделирование',
              style: _inter(
                color: _dashboardMuted(context),
                fontSize: 14.5,
                height: 1.15,
                fontWeight: FontWeight.w500,
                letterSpacing: -0.08,
              ),
            ),
            const SizedBox(height: 24),
            const _ScenarioTotalsRow(),
            const SizedBox(height: 12),
            const _ScenarioPortfolioCard(),
            const SizedBox(height: 12),
            const _ScenarioForecastCard(),
          ],
        ),
      ),
    );
  }
}

class _ScenarioSummaryCard extends StatelessWidget {
  const _ScenarioSummaryCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
      decoration: BoxDecoration(
        color: const Color(0xFF141822),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.science_rounded, color: Color(0xFF22C55E), size: 19),
              const SizedBox(width: 10),
              Text(
                'Сценарии',
                style: _inter(
                  color: Colors.white,
                  fontSize: 19,
                  height: 1,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.18,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'What-if моделирование изменений бюджета',
            style: _inter(
              color: Colors.white.withValues(alpha: 0.60),
              fontSize: 13.5,
              height: 1.2,
              fontWeight: FontWeight.w500,
              letterSpacing: -0.06,
            ),
          ),
          const SizedBox(height: 15),
          const Row(
            children: [
              Expanded(
                child: _ScenarioSummaryValueCard(
                  header: 'СЕЙЧАС В МЕСЯЦ',
                  value: '12 480 ₽',
                  subtitle: '',
                  accent: false,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _ScenarioSummaryValueCard(
                  header: 'В СЦЕНАРИИ',
                  value: '9 510 ₽',
                  subtitle: '−2 970 ₽',
                  accent: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ScenarioSummaryValueCard extends StatelessWidget {
  const _ScenarioSummaryValueCard({
    required this.header,
    required this.value,
    required this.subtitle,
    required this.accent,
  });

  final String header;
  final String value;
  final String subtitle;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final bg = accent ? const Color(0xFF32D46A) : const Color(0xFF1C2230);
    final primary = accent ? const Color(0xFF08130C) : Colors.white;
    final secondary = accent ? const Color(0xFF0E5D27) : Colors.white.withValues(alpha: 0.58);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            header,
            style: _inter(
              color: secondary,
              fontSize: 11.4,
              height: 1,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.65,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: _inter(
              color: primary,
              fontSize: 17.8,
              height: 1,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.18,
            ),
          ),
          if (subtitle.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: _inter(
                color: secondary,
                fontSize: 13.0,
                height: 1,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.05,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ScenarioTotalsRow extends StatelessWidget {
  const _ScenarioTotalsRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: const [
        Expanded(
          child: _ScenarioTotalCard(
            title: 'СЕЙЧАС',
            value: '12 480 ₽',
            subtitle: 'в месяц',
            active: false,
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: _ScenarioTotalCard(
            title: 'В СЦЕНАРИИ',
            value: '9 510 ₽',
            subtitle: '−2 970 ₽ ↓',
            active: true,
          ),
        ),
      ],
    );
  }
}

class _RecommendationSummaryCard extends StatelessWidget {
  const _RecommendationSummaryCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
      decoration: BoxDecoration(
        color: const Color(0xFF141822),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Рекомендации',
            style: _inter(
              color: Colors.white,
              fontSize: 20,
              height: 1,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.18,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Экономия 3 240 ₽/мес · 38 880 ₽/год',
            style: _inter(
              color: Colors.white.withValues(alpha: 0.60),
              fontSize: 13.5,
              height: 1.2,
              fontWeight: FontWeight.w500,
              letterSpacing: -0.06,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFC82C),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(Icons.warning_amber_rounded, color: Color(0xFF171717), size: 21),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Бюджет превышен',
                      style: _inter(
                        color: Colors.white,
                        fontSize: 15.6,
                        height: 1,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.10,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '12 480 / 12 000 ₽',
                      style: _inter(
                        color: Colors.white.withValues(alpha: 0.58),
                        fontSize: 13.0,
                        height: 1,
                        fontWeight: FontWeight.w500,
                        letterSpacing: -0.04,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '104%',
                style: _inter(
                  color: const Color(0xFFFF6464),
                  fontSize: 18,
                  height: 1,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: Container(
              height: 6,
              color: const Color(0xFF36222A),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFFFF5A72), Color(0xFFFFA24A)],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScenarioTotalCard extends StatelessWidget {
  const _ScenarioTotalCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.active,
  });

  final String title;
  final String value;
  final String subtitle;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final textColor = active ? Colors.white : _dashboardText(context);
    final mutedColor = active ? Colors.white.withValues(alpha: 0.76) : _dashboardMuted(context);

    return Container(
      height: 96,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 13),
      decoration: BoxDecoration(
        color: active ? const Color(0xFF13963E) : Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(21),
        boxShadow: active
            ? [
                BoxShadow(
                  color: const Color(0xFF13963E).withValues(alpha: 0.10),
                  blurRadius: 16,
                  offset: const Offset(0, 7),
                ),
              ]
            : null,
        border: active ? null : Border.all(color: _dashboardBorder(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: _inter(
              color: mutedColor,
              fontSize: 12.2,
              height: 1,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.85,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            value,
            style: _inter(
              color: textColor,
              fontSize: 22,
              height: 1,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.42,
            ),
          ),
          const SizedBox(height: 7),
          _ScenarioTotalSubtitle(
            subtitle: subtitle,
            active: active,
          ),
        ],
      ),
    );
  }
}


class _ScenarioTotalSubtitle extends StatelessWidget {
  const _ScenarioTotalSubtitle({required this.subtitle, required this.active});

  final String subtitle;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final color = active ? const Color(0xFFFFC928) : _dashboardMuted(context);
    final hasArrow = subtitle.endsWith('↓') || subtitle.endsWith('↑');

    if (!hasArrow) {
      return Text(
        subtitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: _inter(
          color: color,
          fontSize: 12,
          height: 1,
          fontWeight: FontWeight.w500,
          letterSpacing: -0.03,
        ),
      );
    }

    final isDown = subtitle.endsWith('↓');
    final text = subtitle.substring(0, subtitle.length - 1).trimRight();

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: _inter(
            color: color,
            fontSize: 12,
            height: 1,
            fontWeight: FontWeight.w500,
            letterSpacing: -0.03,
          ),
        ),
        const SizedBox(width: 3),
        Icon(
          isDown ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
          size: 10,
          color: color,
        ),
      ],
    );
  }
}

class _ScenarioPortfolioCard extends StatelessWidget {
  const _ScenarioPortfolioCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 15, 14, 15),
      decoration: _dashboardCardDecoration(context, radius: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          _ScenarioSectionHeader(),
          SizedBox(height: 9),
          _ScenarioSwitchRow(
            icon: Icons.movie_creation_rounded,
            iconColor: Color(0xFFE50914),
            title: 'Отменить Netflix',
            enabled: true,
          ),
          SizedBox(height: 9),
          _ScenarioSwitchRow(
            icon: Icons.music_note_rounded,
            iconColor: Color(0xFF050505),
            title: 'Spotify Family',
            enabled: true,
            iconAccent: Color(0xFF1DB954),
          ),
          SizedBox(height: 9),
          _ScenarioSwitchRow(
            icon: Icons.code_rounded,
            iconColor: Color(0xFF050505),
            title: 'Отменить Copilot',
            enabled: true,
          ),
          SizedBox(height: 9),
          _ScenarioSwitchRow(
            icon: Icons.flash_on_rounded,
            iconColor: Color(0xFF10A37F),
            title: 'ChatGPT годовой',
            enabled: true,
          ),
          SizedBox(height: 9),
          _ScenarioSwitchRow(
            icon: Icons.cloud_rounded,
            iconColor: Color(0xFF4285F4),
            title: 'Отменить Dropbox',
            enabled: false,
          ),
        ],
      ),
    );
  }
}

class _ScenarioSectionHeader extends StatelessWidget {
  const _ScenarioSectionHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          Icons.toggle_on_rounded,
          color: const Color(0xFF8B5CF6),
          size: 21,
        ),
        const SizedBox(width: 10),
        Text(
          'Изменения в портфеле',
          style: _inter(
            color: _dashboardText(context),
            fontSize: 17,
            height: 1.05,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.22,
          ),
        ),
      ],
    );
  }
}


class _ScenarioForecastCard extends StatelessWidget {
  const _ScenarioForecastCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 17, 16, 16),
      decoration: _dashboardCardDecoration(context, radius: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.show_chart_rounded,
                color: const Color(0xFF8B5CF6),
                size: 22,
              ),
              const SizedBox(width: 10),
              Text(
                'Прогноз на 12 мес',
                style: _inter(
                  color: _dashboardText(context),
                  fontSize: 17,
                  height: 1.05,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.22,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 160,
            width: double.infinity,
            child: CustomPaint(
              painter: _ScenarioForecastPainter(),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _ScenarioForecastLegend(
                color: const Color(0xFF9CA3AF),
                label: 'Текущий',
              ),
              const SizedBox(width: 18),
              _ScenarioForecastLegend(
                color: const Color(0xFF7C3AED),
                label: 'Сценарий',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ScenarioForecastLegend extends StatelessWidget {
  const _ScenarioForecastLegend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 20,
          height: 2,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(99),
          ),
        ),
        const SizedBox(width: 7),
        Text(
          label,
          style: _inter(
            color: _dashboardMuted(context),
            fontSize: 12.2,
            height: 1,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.04,
          ),
        ),
      ],
    );
  }
}

class _ScenarioForecastPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = const Color(0xFFE8E8EC)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final currentPaint = Paint()
      ..color = const Color(0xFF9CA3AF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.3
      ..strokeCap = StrokeCap.round;

    final scenarioPaint = Paint()
      ..color = const Color(0xFF7C3AED)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final fillPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0x337C3AED),
          Color(0x087C3AED),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final topGrid = size.height * 0.32;
    final bottomGrid = size.height * 0.72;
    canvas.drawLine(Offset(0, topGrid), Offset(size.width, topGrid), gridPaint);
    canvas.drawLine(Offset(0, bottomGrid), Offset(size.width, bottomGrid), gridPaint);

    final currentPoints = <Offset>[
      Offset(0, size.height * 0.23),
      Offset(size.width * 0.12, size.height * 0.21),
      Offset(size.width * 0.24, size.height * 0.31),
      Offset(size.width * 0.36, size.height * 0.18),
      Offset(size.width * 0.48, size.height * 0.26),
      Offset(size.width * 0.62, size.height * 0.15),
      Offset(size.width * 0.75, size.height * 0.22),
      Offset(size.width * 0.88, size.height * 0.10),
      Offset(size.width, size.height * 0.15),
    ];

    final scenarioPoints = <Offset>[
      Offset(0, size.height * 0.55),
      Offset(size.width * 0.12, size.height * 0.60),
      Offset(size.width * 0.24, size.height * 0.72),
      Offset(size.width * 0.36, size.height * 0.76),
      Offset(size.width * 0.49, size.height * 0.84),
      Offset(size.width * 0.62, size.height * 0.88),
      Offset(size.width * 0.75, size.height * 0.96),
      Offset(size.width * 0.88, size.height * 0.99),
      Offset(size.width, size.height * 1.00),
    ];

    final currentPath = _pathFromPoints(currentPoints);
    final scenarioPath = _pathFromPoints(scenarioPoints);

    final fillPath = Path.from(scenarioPath)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(fillPath, fillPaint);

    _drawDashedPath(canvas, currentPath, currentPaint, dash: 7, gap: 7);
    canvas.drawPath(scenarioPath, scenarioPaint);

    final dotPaint = Paint()..color = const Color(0xFF7C3AED);
    canvas.drawCircle(scenarioPoints.last, 5, dotPaint);
    final currentDotPaint = Paint()..color = const Color(0xFF9CA3AF);
    canvas.drawCircle(currentPoints.last, 4, currentDotPaint);
  }

  Path _pathFromPoints(List<Offset> points) {
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }
    return path;
  }

  void _drawDashedPath(
    Canvas canvas,
    Path path,
    Paint paint, {
    required double dash,
    required double gap,
  }) {
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = distance + dash;
        canvas.drawPath(metric.extractPath(distance, next > metric.length ? metric.length : next), paint);
        distance = next + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ScenarioForecastPainter oldDelegate) => false;
}

class _ScenarioSwitchRow extends StatelessWidget {
  const _ScenarioSwitchRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.enabled,
    this.iconAccent,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final bool enabled;
  final Color? iconAccent;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconColor,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              icon,
              color: iconAccent ?? Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _inter(
                color: _dashboardText(context),
                fontSize: 14.2,
                height: 1.05,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.1,
              ),
            ),
          ),
          Transform.scale(
            scale: 0.82,
            child: Switch(
              value: enabled,
              onChanged: (_) {},
              activeColor: Colors.white,
              activeTrackColor: const Color(0xFF16A34A),
              inactiveThumbColor: Colors.white,
              inactiveTrackColor: const Color(0xFFD4D4D8),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
        ],
      ),
    );
  }
}


class _RecommendationsDashboardDetailScreen extends StatelessWidget {
  const _RecommendationsDashboardDetailScreen({
    required this.onOpenHomeTab,
    required this.onAddSubscription,
  });

  final ValueChanged<int>? onOpenHomeTab;
  final VoidCallback? onAddSubscription;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      bottomNavigationBar: _DashboardDetailBottomBar(
        currentIndex: 0,
        onTabSelected: (value) => _openDashboardDetailTab(context, value, onOpenHomeTab),
        onAddPressed: onAddSubscription,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
          children: [
            Row(
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.of(context).pop(),
                  child: Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 21,
                      color: _dashboardText(context),
                    ),
                  ),
                ),
                Text(
                  'Рекомендации',
                  style: _inter(
                    color: _dashboardText(context),
                    fontSize: 25,
                    height: 1,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.35,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 9),
            Text(
              'Экономия 3 240 ₽/мес · 38 880 ₽/год',
              style: _inter(
                color: _dashboardMuted(context),
                fontSize: 14.5,
                height: 1.15,
                fontWeight: FontWeight.w500,
                letterSpacing: -0.08,
              ),
            ),
            const SizedBox(height: 24),
            const _BudgetExceededCard(),
            const SizedBox(height: 12),
            const _RecommendationActionCard(
              badge: 'ЗАМЕНА',
              title: 'Netflix Premium → Standard',
              description: 'Вы не смотрите на 4K-экране. AI проанализировал устройства.',
              saving: '−360 ₽',
              borderColor: Color(0xFFDCCEFF),
              backgroundColor: Color(0xFFF7F2FF),
              badgeColor: Color(0xFF7C3AED),
            ),
            const SizedBox(height: 12),
            const _RecommendationActionCard(
              badge: 'СЕМЕЙНЫЙ ТАРИФ',
              title: 'Объединить Spotify в Family',
              description: 'У вас 3 индивидуальных подписки в семье. Family дешевле.',
              saving: '−278 ₽',
              borderColor: Color(0xFFB9F2CC),
              backgroundColor: Color(0xFFEFFFF4),
              badgeColor: Color(0xFF14934E),
            ),
            const SizedBox(height: 24),
            const _DeadSubscriptionsSection(),
          ],
        ),
      ),
    );
  }
}

class _BudgetExceededCard extends StatelessWidget {
  const _BudgetExceededCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 22),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF9D9),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFF4DD66)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFF28C00),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.warning_rounded,
                  color: Colors.white,
                  size: 25,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Бюджет превышен',
                      style: _inter(
                        color: _dashboardText(context),
                        fontSize: 15.8,
                        height: 1.05,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.12,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '12 480 / 12 000 ₽ · 104%',
                      style: _inter(
                        color: const Color(0xFF7A2C18),
                        fontSize: 13.0,
                        height: 1.05,
                        fontWeight: FontWeight.w500,
                        letterSpacing: -0.05,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: Container(
              height: 9,
              color: const Color(0xFFFFE2A8),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: 1,
                child: Container(color: const Color(0xFFD93025)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RecommendationActionCard extends StatelessWidget {
  const _RecommendationActionCard({
    required this.badge,
    required this.title,
    required this.description,
    required this.saving,
    required this.borderColor,
    required this.backgroundColor,
    required this.badgeColor,
  });

  final String badge;
  final String title;
  final String description;
  final String saving;
  final Color borderColor;
  final Color backgroundColor;
  final Color badgeColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 15, 16, 14),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.82),
              borderRadius: BorderRadius.circular(5),
            ),
            child: Text(
              badge,
              style: _inter(
                color: badgeColor,
                fontSize: 12.2,
                height: 1,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.95,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: _inter(
              color: _dashboardText(context),
              fontSize: 16.2,
              height: 1.1,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.12,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            description,
            style: _inter(
              color: _dashboardMuted(context),
              fontSize: 13.8,
              height: 1.35,
              fontWeight: FontWeight.w400,
              letterSpacing: -0.04,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                saving,
                style: _inter(
                  color: const Color(0xFF14934E),
                  fontSize: 26,
                  height: 0.95,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Text(
                  '/мес',
                  style: _inter(
                    color: _dashboardMuted(context),
                    fontSize: 12.5,
                    height: 1,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _RecommendationButton(
                  label: 'Применить',
                  filled: true,
                  onTap: () {},
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _RecommendationButton(
                  label: 'Позже',
                  onTap: () {},
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RecommendationButton extends StatelessWidget {
  const _RecommendationButton({
    required this.label,
    required this.onTap,
    this.filled = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(13),
      child: Container(
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: filled ? Colors.black : Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(13),
          border: filled ? null : Border.all(color: _dashboardBorder(context)),
        ),
        child: Text(
          label,
          style: _inter(
            color: filled ? Colors.white : _dashboardText(context),
            fontSize: 14,
            height: 1,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.04,
          ),
        ),
      ),
    );
  }
}


class _DeadSubscriptionsSection extends StatelessWidget {
  const _DeadSubscriptionsSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Мёртвые подписки',
                style: _inter(
                  color: _dashboardText(context),
                  fontSize: 18.5,
                  height: 1.05,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2,
                ),
              ),
            ),
            Text(
              'Отменить все',
              style: _inter(
                color: const Color(0xFF7C3AED),
                fontSize: 14.5,
                height: 1,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.06,
              ),
            ),
            const SizedBox(width: 5),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              color: Color(0xFF7C3AED),
              size: 15,
            ),
          ],
        ),
        const SizedBox(height: 14),
        const _DeadSubscriptionCard(
          icon: Icons.code_rounded,
          iconColor: Color(0xFF101114),
          title: 'GitHub copilot',
          inactive: '47 дней без активности',
          price: '990 ₽',
        ),
        const SizedBox(height: 12),
        const _DeadSubscriptionCard(
          icon: Icons.cloud_rounded,
          iconColor: Color(0xFF4285F4),
          title: 'Dropbox Plus',
          inactive: '62 дня без активности',
          price: '399 ₽',
        ),
        const SizedBox(height: 12),
        const _DeadSubscriptionCard(
          icon: Icons.fitness_center_rounded,
          iconColor: Color(0xFF7C3AED),
          title: 'FitnessPro+',
          inactive: '89 дней без активности',
          price: '158 ₽',
        ),
      ],
    );
  }
}


class _AiOptimizationMergedSectionTitle extends StatelessWidget {
  const _AiOptimizationMergedSectionTitle({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.iconColor,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(
            icon,
            color: iconColor,
            size: 21,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: _inter(
                  color: _dashboardText(context),
                  fontSize: 19,
                  height: 1.05,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.24,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: _inter(
                  color: _dashboardMuted(context),
                  fontSize: 13.2,
                  height: 1.2,
                  fontWeight: FontWeight.w500,
                  letterSpacing: -0.04,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AiOptimizationDashboardDetailScreen extends StatelessWidget {
  const _AiOptimizationDashboardDetailScreen({
    required this.onOpenHomeTab,
    required this.onAddSubscription,
  });

  final ValueChanged<int>? onOpenHomeTab;
  final VoidCallback? onAddSubscription;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      bottomNavigationBar: _DashboardDetailBottomBar(
        currentIndex: 0,
        onTabSelected: (value) => _openDashboardDetailTab(context, value, onOpenHomeTab),
        onAddPressed: onAddSubscription,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
          children: [
            Row(
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.of(context).pop(),
                  child: Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 21,
                      color: _dashboardText(context),
                    ),
                  ),
                ),
                Text(
                  'AI-оптимизация',
                  style: _inter(
                    color: _dashboardText(context),
                    fontSize: 25,
                    height: 1,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.35,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 9),
            Text(
              'Генетический алгоритм · 2.4 млн вариантов',
              style: _inter(
                color: _dashboardMuted(context),
                fontSize: 14.5,
                height: 1.15,
                fontWeight: FontWeight.w500,
                letterSpacing: -0.08,
              ),
            ),
            const SizedBox(height: 24),
            const _AiOptimizationHeroCard(),
            const SizedBox(height: 24),
            const _ScenarioSummaryCard(),
            const SizedBox(height: 12),
            const _RecommendationSummaryCard(),
            const SizedBox(height: 24),
            const _AiOptimizationCategoriesCard(),
            const SizedBox(height: 24),
            const _AiOptimizationPlanCard(),
            const SizedBox(height: 24),
            const _ScenarioPortfolioCard(),
            const SizedBox(height: 12),
            const _ScenarioForecastCard(),
            const SizedBox(height: 24),
            const _RecommendationActionCard(
              badge: 'ЗАМЕНА',
              title: 'Netflix Premium → Standard',
              description: 'Вы не смотрите на 4K-экране. AI проанализировал устройства.',
              saving: '−360 ₽',
              borderColor: Color(0xFFDCCEFF),
              backgroundColor: Color(0xFFF7F2FF),
              badgeColor: Color(0xFF7C3AED),
            ),
            const SizedBox(height: 12),
            const _RecommendationActionCard(
              badge: 'СЕМЕЙНЫЙ ТАРИФ',
              title: 'Объединить Spotify в Family',
              description: 'У вас 3 индивидуальных подписки в семье. Family дешевле.',
              saving: '−278 ₽',
              borderColor: Color(0xFFB9F2CC),
              backgroundColor: Color(0xFFEFFFF4),
              badgeColor: Color(0xFF14934E),
            ),
          ],
        ),
      ),
    );
  }
}

class _AiOptimizationHeroCard extends StatelessWidget {
  const _AiOptimizationHeroCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      padding: const EdgeInsets.fromLTRB(18, 17, 18, 18),
      decoration: BoxDecoration(
        color: const Color(0xFF161719),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.07),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -26,
            top: -40,
            child: Container(
              width: 126,
              height: 126,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.07),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFF7C3AED).withValues(alpha: 0.24),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.check_circle_rounded,
                      size: 14,
                      color: Color(0xFFA98BFF),
                    ),
                    const SizedBox(width: 7),
                    Text(
                      'ОПТИМИЗАЦИЯ ГОТОВА',
                      style: _inter(
                        color: const Color(0xFFB79BFF),
                        fontSize: 12.3,
                        height: 1,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.25,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'ГОДОВАЯ ЭКОНОМИЯ',
                style: _inter(
                  color: Colors.white.withValues(alpha: 0.62),
                  fontSize: 12.2,
                  height: 1,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.6,
                ),
              ),
              const SizedBox(height: 9),
              Text(
                '−47 280 ₽',
                style: _inter(
                  color: const Color(0xFFFFC42D),
                  fontSize: 35,
                  height: 0.95,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -1.0,
                ),
              ),
              const SizedBox(height: 9),
              Text(
                'на 30% меньше · 15 подписок вместо 20',
                style: _inter(
                  color: const Color(0xFFB79BFF),
                  fontSize: 13.4,
                  height: 1.2,
                  fontWeight: FontWeight.w400,
                  letterSpacing: 0.25,
                ),
              ),
              const SizedBox(height: 22),
              Container(
                height: 1,
                color: Colors.white.withValues(alpha: 0.12),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _AiOptimizationAmount(
                      label: 'СЕЙЧАС',
                      value: '12 480 ₽/мес',
                      valueColor: Colors.white,
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 18),
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      color: Color(0xFFB79BFF),
                      size: 28,
                    ),
                  ),
                  Expanded(
                    child: _AiOptimizationAmount(
                      label: 'БУДЕТ',
                      value: '9 243 ₽/мес',
                      valueColor: Color(0xFFFFC42D),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AiOptimizationAmount extends StatelessWidget {
  const _AiOptimizationAmount({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: _inter(
            color: Colors.white.withValues(alpha: 0.56),
            fontSize: 12.4,
            height: 1,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: _inter(
            color: valueColor,
            fontSize: 15.2,
            height: 1,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.1,
          ),
        ),
      ],
    );
  }
}

class _AiOptimizationCategoriesCard extends StatelessWidget {
  const _AiOptimizationCategoriesCard();

  static const List<_AiOptimizationCategoryItem> _items = [
    _AiOptimizationCategoryItem(Icons.movie_rounded, 'Видео', true),
    _AiOptimizationCategoryItem(Icons.music_note_rounded, 'Музыка', true),
    _AiOptimizationCategoryItem(Icons.smart_toy_rounded, 'AI', true),
    _AiOptimizationCategoryItem(Icons.cloud_rounded, 'Облако', false),
    _AiOptimizationCategoryItem(Icons.school_rounded, 'Учёба', true),
    _AiOptimizationCategoryItem(Icons.fitness_center_rounded, 'Спорт', false),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 15, 18, 16),
      decoration: _dashboardCardDecoration(context, radius: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.tune_rounded,
                color: Color(0xFF7C3AED),
                size: 21,
              ),
              const SizedBox(width: 9),
              Text(
                'Категории',
                style: _inter(
                  color: _dashboardText(context),
                  fontSize: 17,
                  height: 1,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _items.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 8,
              crossAxisSpacing: 10,
              childAspectRatio: 1.85,
            ),
            itemBuilder: (context, index) {
              return _AiOptimizationCategoryTile(item: _items[index]);
            },
          ),
        ],
      ),
    );
  }
}

class _AiOptimizationCategoryTile extends StatelessWidget {
  const _AiOptimizationCategoryTile({required this.item});

  final _AiOptimizationCategoryItem item;

  @override
  Widget build(BuildContext context) {
    final activeColor = const Color(0xFF7C3AED);
    final inactiveColor = _dashboardMuted(context);

    return Container(
      decoration: BoxDecoration(
        color: item.active
            ? activeColor.withValues(alpha: 0.045)
            : Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: item.active ? activeColor : _dashboardBorder(context),
          width: 1.4,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            item.icon,
            color: item.active ? activeColor : inactiveColor,
            size: 20,
          ),
          const SizedBox(height: 4),
          Text(
            item.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _inter(
              color: item.active ? _dashboardText(context) : inactiveColor,
              fontSize: 12.2,
              height: 1,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.05,
            ),
          ),
        ],
      ),
    );
  }
}

class _AiOptimizationCategoryItem {
  const _AiOptimizationCategoryItem(this.icon, this.title, this.active);

  final IconData icon;
  final String title;
  final bool active;
}


class _AiOptimizationPlanCard extends StatelessWidget {
  const _AiOptimizationPlanCard();

  static const List<_AiPlanStepData> _steps = [
    _AiPlanStepData(Icons.close_rounded, 'Отменить 3 мёртвые', '−1547 ₽'),
    _AiPlanStepData(Icons.swap_horiz_rounded, 'Netflix → Standard', '−360 ₽'),
    _AiPlanStepData(Icons.groups_rounded, 'Spotify Family', '−278 ₽'),
    _AiPlanStepData(Icons.calendar_month_rounded, 'ChatGPT годовой', '−398 ₽'),
    _AiPlanStepData(Icons.compare_arrows_rounded, 'Adobe → Affinity', '−654 ₽'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 17, 18, 18),
      decoration: _dashboardCardDecoration(context, radius: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.checklist_rounded,
                color: Color(0xFF7C3AED),
                size: 22,
              ),
              const SizedBox(width: 9),
              Text(
                'План AI · 5 шагов',
                style: _inter(
                  color: _dashboardText(context),
                  fontSize: 17,
                  height: 1,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          for (int i = 0; i < _steps.length; i++) ...[
            _AiPlanStep(data: _steps[i]),
            if (i != _steps.length - 1) const SizedBox(height: 10),
          ],
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                elevation: 0,
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
              child: Text(
                '⚡ Применить весь план',
                style: _inter(
                  color: Colors.white,
                  fontSize: 15,
                  height: 1,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.05,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AiPlanStep extends StatelessWidget {
  const _AiPlanStep({required this.data});

  final _AiPlanStepData data;

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF16A34A);

    return Container(
      padding: const EdgeInsets.fromLTRB(11, 10, 12, 10),
      decoration: BoxDecoration(
        color: const Color(0xFFEFFAF2),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: const BoxDecoration(
              color: green,
              shape: BoxShape.circle,
            ),
            child: Icon(
              data.icon,
              color: Colors.white,
              size: 17,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              data.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _inter(
                color: _dashboardText(context),
                fontSize: 14.5,
                height: 1,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.05,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            data.saving,
            style: _inter(
              color: green,
              fontSize: 14,
              height: 1,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.05,
            ),
          ),
        ],
      ),
    );
  }
}

class _AiPlanStepData {
  const _AiPlanStepData(this.icon, this.title, this.saving);

  final IconData icon;
  final String title;
  final String saving;
}


class _DeadSubscriptionCard extends StatelessWidget {
  const _DeadSubscriptionCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.inactive,
    required this.price,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String inactive;
  final String price;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF6F6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFFB8B8)),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: iconColor,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _inter(
                    color: _dashboardText(context),
                    fontSize: 15.8,
                    height: 1.05,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.12,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  inactive,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _inter(
                    color: const Color(0xFFC62828),
                    fontSize: 13.5,
                    height: 1.05,
                    fontWeight: FontWeight.w500,
                    letterSpacing: -0.04,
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
                price,
                style: _inter(
                  color: _dashboardText(context),
                  fontSize: 16.2,
                  height: 1,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.12,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'ОТМЕНИТЬ',
                style: _inter(
                  color: const Color(0xFFD32F2F),
                  fontSize: 12.2,
                  height: 1,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.85,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}


class _AnalyticsDashboardDetailScreen extends StatefulWidget {
  const _AnalyticsDashboardDetailScreen({
    required this.onOpenHomeTab,
    required this.onAddSubscription,
  });

  final ValueChanged<int>? onOpenHomeTab;
  final VoidCallback? onAddSubscription;

  @override
  State<_AnalyticsDashboardDetailScreen> createState() =>
      _AnalyticsDashboardDetailScreenState();
}

enum _DashboardAnalyticsPeriod { month, year }

class _AnalyticsDashboardDetailScreenState
    extends State<_AnalyticsDashboardDetailScreen> {
  _DashboardAnalyticsPeriod _period = _DashboardAnalyticsPeriod.month;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final app = AppStateScope.of(context);
    final activeSubscriptions = app.activeSubscriptions;
    final isYear = _period == _DashboardAnalyticsPeriod.year;
    final periodCost = isYear ? app.yearlyCost : app.monthlyCost;
    final averageCheck = isYear ? app.averageCheck * 12 : app.averageCheck;
    final forecast = isYear ? app.monthlyCost : app.yearlyCost;
    final categoryStats = <String, double>{
      for (final entry in app.categoryStats.entries)
        entry.key: isYear ? entry.value * 12 : entry.value,
    };
    final categories = _buildDashboardAnalyticsCategories(
      categoryStats: categoryStats,
      total: periodCost,
    );
    final months = _buildDashboardAnalyticsMonths(
      transactions: app.transactions,
      currentMonthlyCost: app.monthlyCost,
    );
    final expensiveSubscriptions = _buildDashboardExpensiveSubscriptions(
      activeSubscriptions,
    );
    final upcoming = app.upcomingSubscriptions.take(3).toList();

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      bottomNavigationBar: _DashboardDetailBottomBar(
        currentIndex: 0,
        onTabSelected: (value) => _openDashboardDetailTab(
          context,
          value,
          widget.onOpenHomeTab,
        ),
        onAddPressed: widget.onAddSubscription,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
          children: [
            Row(
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.of(context).pop(),
                  child: Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 21,
                      color: _dashboardText(context),
                    ),
                  ),
                ),
                Text(
                  'Аналитика',
                  style: _inter(
                    color: _dashboardText(context),
                    fontSize: 25,
                    height: 1,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.35,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _DashboardAnalyticsPeriodSwitch(
              period: _period,
              onChanged: (value) => setState(() => _period = value),
            ),
            const SizedBox(height: 16),
            _DashboardAnalyticsHeroCard(
              label: isYear
                  ? 'Разбор расходов за год'
                  : 'Разбор расходов за месяц',
              amount: periodCost,
              subtitle: isYear
                  ? '${rub(app.monthlyCost)} в месяц • ${activeSubscriptions.length} ${_dashboardSubscriptionWord(activeSubscriptions.length)}'
                  : '${activeSubscriptions.length} ${_dashboardSubscriptionWord(activeSubscriptions.length)} • ${rub(app.yearlyCost)} в год',
            ),
            const SizedBox(height: 14),
            _DashboardAnalyticsMetricGrid(
              periodCost: periodCost,
              averageCheck: averageCheck,
              forecast: forecast,
              possibleSavings: 0,
              isYear: isYear,
            ),
            const SizedBox(height: 22),
            _DashboardAnalyticsSection(
              title: 'Категории трат',
              child: categories.isEmpty
                  ? const EmptyState(
                      title: 'Категорий пока нет',
                      subtitle: 'Добавь подписки, и здесь появится круг расходов',
                    )
                  : _DashboardAnalyticsOldCategoryCard(
                      categories: categories,
                      total: periodCost,
                    ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 22),
              child: _DashboardAnalyticsDynamicsCard(months: months),
            ),
            const SizedBox(height: 4),
            const _AnalyticsHealthIndexCard(),
            const SizedBox(height: 22),
            _DashboardAnalyticsSection(
              title: 'Главные инсайды',
              child: _DashboardAnalyticsInsightsAndExpensiveCard(
                categories: categories,
                upcoming: upcoming,
                expensiveSubscriptions: expensiveSubscriptions,
              ),
            ),
            const SizedBox(height: 22),
            const _DeadSubscriptionsSection(),
          ],
        ),
      ),
    );
  }
}

class _DashboardAnalyticsPeriodSwitch extends StatelessWidget {
  const _DashboardAnalyticsPeriodSwitch({
    required this.period,
    required this.onChanged,
  });

  final _DashboardAnalyticsPeriod period;
  final ValueChanged<_DashboardAnalyticsPeriod> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _dashboardBorder(context)),
      ),
      child: Row(
        children: [
          _DashboardAnalyticsPeriodButton(
            label: 'Мес',
            selected: period == _DashboardAnalyticsPeriod.month,
            onTap: () => onChanged(_DashboardAnalyticsPeriod.month),
          ),
          _DashboardAnalyticsPeriodButton(
            label: 'Год',
            selected: period == _DashboardAnalyticsPeriod.year,
            onTap: () => onChanged(_DashboardAnalyticsPeriod.year),
          ),
        ],
      ),
    );
  }
}

class _DashboardAnalyticsPeriodButton extends StatelessWidget {
  const _DashboardAnalyticsPeriodButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? _dashboardText(context) : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            label,
            style: _inter(
              color: selected
                  ? Theme.of(context).colorScheme.surface
                  : _dashboardMuted(context),
              fontSize: 15.5,
              height: 1,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.1,
            ),
          ),
        ),
      ),
    );
  }
}

class _DashboardAnalyticsHeroCard extends StatelessWidget {
  const _DashboardAnalyticsHeroCard({
    required this.label,
    required this.amount,
    required this.subtitle,
  });

  final String label;
  final double amount;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
      decoration: _dashboardCardDecoration(context, radius: 24),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: _inter(
                    color: _dashboardMuted(context),
                    fontSize: 15,
                    height: 1.15,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.08,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  rub(amount),
                  style: _space(
                    color: _dashboardText(context),
                    fontSize: 34,
                    height: 1,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1.2,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  subtitle,
                  style: _inter(
                    color: _dashboardMuted(context),
                    fontSize: 14.5,
                    height: 1.15,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.08,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Container(
            width: 78,
            height: 78,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.analytics_outlined, color: accent, size: 34),
          ),
        ],
      ),
    );
  }
}

class _DashboardAnalyticsMetricGrid extends StatelessWidget {
  const _DashboardAnalyticsMetricGrid({
    required this.periodCost,
    required this.averageCheck,
    required this.forecast,
    required this.possibleSavings,
    required this.isYear,
  });

  final double periodCost;
  final double averageCheck;
  final double forecast;
  final double possibleSavings;
  final bool isYear;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      childAspectRatio: 1.04,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _DashboardAnalyticsOldMetricCard(
          icon: Icons.payments_outlined,
          accent: Theme.of(context).colorScheme.primary,
          title: isYear ? 'Всего за год' : 'Всего за месяц',
          value: rub(periodCost),
          subtitle: 'без истории',
        ),
        _DashboardAnalyticsOldMetricCard(
          icon: Icons.receipt_long_outlined,
          accent: AppColors.blue,
          title: 'Средний чек',
          value: rub(averageCheck),
          subtitle: 'без истории',
        ),
        _DashboardAnalyticsOldMetricCard(
          icon: Icons.trending_up_rounded,
          accent: AppColors.purple,
          title: isYear ? 'Прогноз месяца' : 'Прогноз года',
          value: rub(forecast),
          subtitle: isYear ? 'год / 12' : 'текущий месяц × 12',
        ),
        _DashboardAnalyticsOldMetricCard(
          icon: Icons.savings_outlined,
          accent: AppColors.green,
          title: 'Можно сэкономить',
          value: rub(possibleSavings),
          subtitle: 'рекомендаций пока нет',
        ),
      ],
    );
  }
}

class _DashboardAnalyticsOldMetricCard extends StatelessWidget {
  const _DashboardAnalyticsOldMetricCard({
    required this.icon,
    required this.accent,
    required this.title,
    required this.value,
    required this.subtitle,
  });

  final IconData icon;
  final Color accent;
  final String title;
  final String value;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _dashboardCardDecoration(context, radius: 24),
      child: Stack(
        children: [
          Positioned(
            right: -28,
            top: -30,
            child: Container(
              width: 86,
              height: 86,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.10),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: accent, size: 21),
              ),
              const Spacer(),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _inter(
                  color: _dashboardMuted(context),
                  fontSize: 12,
                  height: 1,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _space(
                  color: _dashboardText(context),
                  fontSize: 22,
                  height: 1,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.6,
                ),
              ),
              const SizedBox(height: 9),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _inter(
                        color: _dashboardMuted(context),
                        fontSize: 12,
                        height: 1,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Подробнее',
                    style: _inter(
                      color: accent,
                      fontSize: 12,
                      height: 1,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DashboardAnalyticsSection extends StatelessWidget {
  const _DashboardAnalyticsSection({
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: _inter(
              color: _dashboardText(context),
              fontSize: 18,
              height: 1,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _DashboardAnalyticsOldCategoryCard extends StatelessWidget {
  const _DashboardAnalyticsOldCategoryCard({
    required this.categories,
    required this.total,
  });

  final List<_DashboardAnalyticsCategoryExpense> categories;
  final double total;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _dashboardCardDecoration(context, radius: 24),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final chart = SizedBox(
            width: 154,
            height: 154,
            child: CustomPaint(
              painter: _DashboardAnalyticsCategoryDonutPainter(
                categories: categories,
                borderColor: _dashboardBorder(context),
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Всего',
                      style: _inter(
                        color: _dashboardMuted(context),
                        fontSize: 11,
                        height: 1,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      rub(total),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _space(
                        color: _dashboardText(context),
                        fontSize: 18,
                        height: 1,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );

          final legend = Column(
            children: categories
                .map((item) => _DashboardAnalyticsCategoryLegendRow(item: item))
                .toList(),
          );

          if (constraints.maxWidth < 360) {
            return Column(
              children: [
                Center(child: chart),
                const SizedBox(height: 16),
                legend,
              ],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              chart,
              const SizedBox(width: 18),
              Expanded(child: legend),
            ],
          );
        },
      ),
    );
  }
}

class _DashboardAnalyticsCategoryLegendRow extends StatelessWidget {
  const _DashboardAnalyticsCategoryLegendRow({required this.item});

  final _DashboardAnalyticsCategoryExpense item;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: item.color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _inter(
                    color: _dashboardText(context),
                    fontSize: 13,
                    height: 1,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${item.percent.toStringAsFixed(0)}% расходов',
                  style: _inter(
                    color: _dashboardMuted(context),
                    fontSize: 12,
                    height: 1,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            rub(item.amount),
            style: _space(
              color: _dashboardText(context),
              fontSize: 12.5,
              height: 1,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardAnalyticsDynamicsCard extends StatelessWidget {
  const _DashboardAnalyticsDynamicsCard({required this.months});

  final List<_DashboardAnalyticsMonthExpense> months;

  String _compactAmount(double amount) {
    if (amount <= 0) return '0 ₽';
    if (amount >= 1000) {
      final value = amount / 1000;
      final text = value >= 10
          ? value.toStringAsFixed(1)
          : value.toStringAsFixed(1);
      return '${text.endsWith('.0') ? text.substring(0, text.length - 2) : text}к';
    }
    return rub(amount);
  }

  @override
  Widget build(BuildContext context) {
    final maxValue = months.fold<double>(
      1,
      (max, item) => item.amount > max ? item.amount : max,
    );
    const dynamicsPurple = Color(0xFF6D2BFF);
    const dynamicsYellow = Color(0xFFFFB800);

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 17, 18, 18),
      decoration: _dashboardCardDecoration(context, radius: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.bar_chart_rounded,
                color: dynamicsPurple,
                size: 20,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  'Динамика трат',
                  style: _inter(
                    color: _dashboardText(context),
                    fontSize: 16,
                    height: 1,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.1,
                  ),
                ),
              ),
              Text(
                '${months.length} МЕС',
                style: _inter(
                  color: _dashboardMuted(context),
                  fontSize: 12,
                  height: 1,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.7,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 152,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(months.length, (index) {
                final item = months[index];
                final isLast = index == months.length - 1;
                final color = isLast ? dynamicsYellow : dynamicsPurple;
                final factor = maxValue <= 0
                    ? 0.0
                    : (item.amount / maxValue).clamp(0.0, 1.0).toDouble();
                final barHeight = item.amount <= 0 ? 10.0 : 40.0 + (factor * 58.0);

                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      SizedBox(
                        height: 128,
                        child: Stack(
                          clipBehavior: Clip.none,
                          alignment: Alignment.bottomCenter,
                          children: [
                            Positioned(
                              bottom: 0,
                              child: Container(
                                width: 24,
                                height: barHeight,
                                decoration: BoxDecoration(
                                  color: color,
                                  borderRadius: BorderRadius.circular(999),
                                  boxShadow: [
                                    BoxShadow(
                                      color: color.withValues(alpha: 0.18),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: barHeight + 8,
                              left: 0,
                              right: 0,
                              child: Center(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    _compactAmount(item.amount),
                                    maxLines: 1,
                                    style: _inter(
                                      color: _dashboardText(context),
                                      fontSize: 11.2,
                                      height: 1,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: -0.05,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 11),
                      Text(
                        item.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _inter(
                          color: _dashboardMuted(context),
                          fontSize: 11.4,
                          height: 1,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.1,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardAnalyticsInsightsAndExpensiveCard extends StatelessWidget {
  const _DashboardAnalyticsInsightsAndExpensiveCard({
    required this.categories,
    required this.upcoming,
    required this.expensiveSubscriptions,
  });

  final List<_DashboardAnalyticsCategoryExpense> categories;
  final List<Subscription> upcoming;
  final List<Subscription> expensiveSubscriptions;

  @override
  Widget build(BuildContext context) {
    final topSubscription = expensiveSubscriptions.isEmpty
        ? null
        : expensiveSubscriptions.first;
    final topCategory = categories.isEmpty ? null : categories.first;
    final nextPayment = upcoming.isEmpty ? null : upcoming.first;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _dashboardCardDecoration(context, radius: 24),
      child: Column(
        children: [
          _DashboardAnalyticsInsightRow(
            icon: Icons.local_fire_department_outlined,
            accent: AppColors.danger,
            title: 'Самая дорогая подписка',
            value: topSubscription == null ? 'Нет данных' : topSubscription.title,
            subtitle: topSubscription == null
                ? 'Добавь подписки, чтобы увидеть главный расход'
                : '${rub(monthlyEquivalent(topSubscription.price, topSubscription.period))} в месяц',
            onTap: topSubscription == null
                ? null
                : () => openSubscriptionDetail(context, topSubscription),
          ),
          const SizedBox(height: 12),
          _DashboardAnalyticsInsightRow(
            icon: Icons.pie_chart_outline_rounded,
            accent: AppColors.orange,
            title: 'Главная категория',
            value: topCategory == null ? 'Нет данных' : topCategory.name,
            subtitle: topCategory == null
                ? 'Категорий пока нет'
                : '${topCategory.percent.toStringAsFixed(0)}% расходов • ${rub(topCategory.amount)}',
          ),
          const SizedBox(height: 12),
          _DashboardAnalyticsInsightRow(
            icon: Icons.event_available_outlined,
            accent: AppColors.blue,
            title: 'Ближайшее списание',
            value: nextPayment == null ? 'Нет списаний' : nextPayment.title,
            subtitle: nextPayment == null
                ? 'Платежей в календаре нет'
                : '${formatShortDate(nextPayment.nextPaymentDate)} • ${rub(nextPayment.price)}',
            onTap: nextPayment == null
                ? null
                : () => openSubscriptionDetail(context, nextPayment),
          ),
          const SizedBox(height: 16),
          Divider(height: 1, color: _dashboardBorder(context)),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Самые дорогие подписки',
              style: _inter(
                color: _dashboardText(context),
                fontSize: 16,
                height: 1,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.1,
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (expensiveSubscriptions.isEmpty)
            const EmptyState(
              title: 'Пока нечего сравнивать',
              subtitle: 'Добавь активные подписки, и здесь появится топ расходов',
            )
          else
            ...expensiveSubscriptions.map(
              (item) => _DashboardAnalyticsExpensiveRow(subscription: item),
            ),
        ],
      ),
    );
  }
}

class _DashboardAnalyticsInsightRow extends StatelessWidget {
  const _DashboardAnalyticsInsightRow({
    required this.icon,
    required this.accent,
    required this.title,
    required this.value,
    required this.subtitle,
    this.onTap,
  });

  final IconData icon;
  final Color accent;
  final String title;
  final String value;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _dashboardBorder(context)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(icon, color: accent, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _inter(
                        color: _dashboardMuted(context),
                        fontSize: 12,
                        height: 1,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _inter(
                        color: _dashboardText(context),
                        fontSize: 15.5,
                        height: 1,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.1,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _inter(
                        color: _dashboardMuted(context),
                        fontSize: 12.2,
                        height: 1,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              if (onTap != null)
                Icon(Icons.chevron_right, color: _dashboardMuted(context), size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashboardAnalyticsExpensiveRow extends StatelessWidget {
  const _DashboardAnalyticsExpensiveRow({required this.subscription});

  final Subscription subscription;

  @override
  Widget build(BuildContext context) {
    final monthPrice = monthlyEquivalent(subscription.price, subscription.period);
    final yearPrice = monthPrice * 12;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _dashboardBorder(context)),
      ),
      child: InkWell(
        onTap: () => openSubscriptionDetail(context, subscription),
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              SubscriptionAvatar(subscription: subscription, size: 42),
              const SizedBox(width: 12),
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
                        fontSize: 14,
                        height: 1,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${subscription.category} • ${periodLabel(subscription.period)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _inter(
                        color: _dashboardMuted(context),
                        fontSize: 12,
                        height: 1,
                        fontWeight: FontWeight.w600,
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
                    rub(monthPrice),
                    style: _space(
                      color: _dashboardText(context),
                      fontSize: 13,
                      height: 1,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${rub(yearPrice)} в год',
                    style: _inter(
                      color: _dashboardMuted(context),
                      fontSize: 11.5,
                      height: 1,
                      fontWeight: FontWeight.w600,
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

class _DashboardAnalyticsCategoryDonutPainter extends CustomPainter {
  const _DashboardAnalyticsCategoryDonutPainter({
    required this.categories,
    required this.borderColor,
  });

  final List<_DashboardAnalyticsCategoryExpense> categories;
  final Color borderColor;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final strokeWidth = size.width * 0.17;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    var start = -math.pi / 2;
    for (final category in categories) {
      final sweep = math.pi * 2 * (category.percent / 100);
      paint.color = category.color;
      canvas.drawArc(
        rect.deflate(strokeWidth / 2),
        start,
        sweep <= 0 ? 0.001 : sweep,
        false,
        paint,
      );
      start += sweep;
    }

    final innerPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = borderColor;
    canvas.drawCircle(size.center(Offset.zero), size.width * 0.32, innerPaint);
  }

  @override
  bool shouldRepaint(covariant _DashboardAnalyticsCategoryDonutPainter oldDelegate) {
    return oldDelegate.categories != categories ||
        oldDelegate.borderColor != borderColor;
  }
}

class _DashboardAnalyticsCategoryExpense {
  const _DashboardAnalyticsCategoryExpense({
    required this.name,
    required this.amount,
    required this.percent,
    required this.color,
  });

  final String name;
  final double amount;
  final double percent;
  final Color color;
}

class _DashboardAnalyticsMonthExpense {
  const _DashboardAnalyticsMonthExpense({
    required this.month,
    required this.label,
    required this.amount,
  });

  final DateTime month;
  final String label;
  final double amount;
}

List<_DashboardAnalyticsCategoryExpense> _buildDashboardAnalyticsCategories({
  required Map<String, double> categoryStats,
  required double total,
}) {
  if (total <= 0) return const [];
  final items = categoryStats.entries
      .where((entry) => entry.value > 0)
      .map(
        (entry) => _DashboardAnalyticsCategoryExpense(
          name: entry.key,
          amount: entry.value,
          percent: (entry.value / total) * 100,
          color: _dashboardAnalyticsColorForCategory(entry.key),
        ),
      )
      .toList()
    ..sort((a, b) => b.amount.compareTo(a.amount));
  return items;
}

List<_DashboardAnalyticsMonthExpense> _buildDashboardAnalyticsMonths({
  required List<WalletTransaction> transactions,
  required double currentMonthlyCost,
}) {
  final now = DateTime.now();
  final firstChartMonth = DateTime(now.year, now.month - 6);
  final afterCurrentMonth = DateTime(now.year, now.month + 1);
  final totals = <DateTime, double>{};

  for (final transaction in transactions) {
    if (transaction.amount >= 0) continue;
    if (transaction.date.isBefore(firstChartMonth)) continue;
    if (!transaction.date.isBefore(afterCurrentMonth)) continue;
    final key = DateTime(transaction.date.year, transaction.date.month);
    totals[key] = (totals[key] ?? 0) + transaction.amount.abs();
  }

  return List<DateTime>.generate(
    7,
    (index) => DateTime(now.year, now.month - 6 + index),
  ).map((month) {
    final isCurrent = month.year == now.year && month.month == now.month;
    final amount = totals[month] ?? (isCurrent ? currentMonthlyCost : 0.0);
    return _DashboardAnalyticsMonthExpense(
      month: month,
      label: _dashboardShortMonthName(month.month),
      amount: amount,
    );
  }).toList();
}

List<Subscription> _buildDashboardExpensiveSubscriptions(
  List<Subscription> subscriptions,
) {
  final sorted = subscriptions.toList()
    ..sort(
      (a, b) => monthlyEquivalent(b.price, b.period).compareTo(
        monthlyEquivalent(a.price, a.period),
      ),
    );
  return sorted.take(3).toList();
}

Color _dashboardAnalyticsColorForCategory(String name) {
  switch (name.toLowerCase()) {
    case 'развлечения':
      return AppColors.danger;
    case 'музыка':
      return AppColors.green;
    case 'работа':
      return AppColors.purple;
    case 'здоровье':
      return AppColors.pink;
    case 'сервисы':
      return AppColors.blue;
    case 'обучение':
      return AppColors.orange;
    default:
      return AppColors.primary;
  }
}

String _dashboardShortMonthName(int month) {
  const names = [
    'янв',
    'фев',
    'мар',
    'апр',
    'май',
    'июн',
    'июл',
    'авг',
    'сен',
    'окт',
    'ноя',
    'дек',
  ];
  return names[month - 1];
}

String _dashboardSubscriptionWord(int count) {
  final mod10 = count % 10;
  final mod100 = count % 100;
  if (mod10 == 1 && mod100 != 11) return 'подписка';
  if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) {
    return 'подписки';
  }
  return 'подписок';
}

class _AnalyticsMetricCard extends StatelessWidget {
  const _AnalyticsMetricCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.footer,
    this.footerColor,
    this.dark = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final String footer;
  final Color? footerColor;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    const analyticsPurple = Color(0xFF7C3AED);
    final textColor = dark ? Colors.white : _dashboardText(context);
    final mutedColor = dark ? Colors.white.withValues(alpha: 0.72) : _dashboardMuted(context);
    final footerTextColor = dark ? const Color(0xFFFFC42D) : (footerColor ?? _dashboardMuted(context));

    return Container(
      padding: const EdgeInsets.fromLTRB(15, 14, 15, 13),
      decoration: dark
          ? BoxDecoration(
              color: const Color(0xFF111111),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            )
          : _dashboardCardDecoration(context, radius: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 16,
                color: dark ? const Color(0xFFFFC42D) : analyticsPurple,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _inter(
                    color: dark ? mutedColor : analyticsPurple,
                    fontSize: 12.5,
                    height: 1,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.4,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _inter(
              color: textColor,
              fontSize: 23,
              height: 1,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.45,
            ),
          ),
          const SizedBox(height: 7),
          _AnalyticsMetricFooter(
            footer: footer,
            color: footerTextColor,
          ),
        ],
      ),
    );
  }
}


class _AnalyticsMetricFooter extends StatelessWidget {
  const _AnalyticsMetricFooter({required this.footer, required this.color});

  final String footer;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final hasUp = footer.endsWith('↑');
    final hasDown = footer.endsWith('↓');
    if (!hasUp && !hasDown) {
      return Text(
        footer,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: _inter(
          color: color,
          fontSize: 11.8,
          height: 1,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.03,
        ),
      );
    }

    final hasUpArrow = footer.endsWith('↑');
    final text = footer.substring(0, footer.length - 1).trimRight();
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: _inter(
            color: color,
            fontSize: 11.8,
            height: 1,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.03,
          ),
        ),
        const SizedBox(width: 3),
        Icon(
          hasUpArrow ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
          size: 10,
          color: color,
        ),
      ],
    );
  }
}

class _AnalyticsBars extends StatelessWidget {
  const _AnalyticsBars();

  static const List<String> _months = ['НОЯ', 'ДЕК', 'ЯНВ', 'ФЕВ', 'МАР', 'АПР', 'МАЙ'];

  @override
  Widget build(BuildContext context) {
    const purple = Color(0xFF7C3AED);
    const accent = Color(0xFFFFA800);

    return Row(
      children: List.generate(_months.length, (index) {
        final isLast = index == _months.length - 1;
        return Expanded(
          child: Column(
            children: [
              Container(
                height: 9,
                margin: const EdgeInsets.symmetric(horizontal: 5),
                decoration: BoxDecoration(
                  color: isLast ? accent : purple,
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: [
                    BoxShadow(
                      color: (isLast ? accent : purple).withValues(alpha: 0.18),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 11),
              Text(
                _months[index],
                style: _inter(
                  color: isLast ? accent : _dashboardMuted(context),
                  fontSize: 11.5,
                  height: 1,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

class _AnalyticsDonutChart extends StatelessWidget {
  const _AnalyticsDonutChart();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _AnalyticsDonutPainter(
        colors: const [
          Color(0xFF7C3AED),
          Color(0xFF9B7AF5),
          Color(0xFFFFC42D),
          Color(0xFF16A34A),
          Color(0xFFE4E7EC),
        ],
      ),
    );
  }
}

class _AnalyticsDonutPainter extends CustomPainter {
  const _AnalyticsDonutPainter({required this.colors});

  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final strokeWidth = size.width * 0.14;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;
    final values = [32.0, 24.0, 19.0, 13.0, 12.0];
    var start = -math.pi / 2;

    for (var i = 0; i < values.length; i++) {
      final sweep = values[i] / 100 * math.pi * 2;
      paint.color = colors[i];
      canvas.drawArc(
        rect.deflate(strokeWidth / 2),
        start,
        sweep,
        false,
        paint,
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _AnalyticsDonutPainter oldDelegate) {
    return oldDelegate.colors != colors;
  }
}

class _AnalyticsCategoryLegend extends StatelessWidget {
  const _AnalyticsCategoryLegend();

  static const List<_AnalyticsCategoryItem> _items = [
    _AnalyticsCategoryItem('Развлечения', '32%', Color(0xFF6D2DE2)),
    _AnalyticsCategoryItem('AI и Софт', '24%', Color(0xFF9B7AF5)),
    _AnalyticsCategoryItem('Музыка', '19%', Color(0xFFFFC42D)),
    _AnalyticsCategoryItem('Образование', '13%', Color(0xFF16A34A)),
    _AnalyticsCategoryItem('Другое', '12%', Color(0xFFE4E7EC)),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: _items.map((item) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 9),
          child: Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: item.color,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _inter(
                    color: _dashboardText(context),
                    fontSize: 13.2,
                    height: 1,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.05,
                  ),
                ),
              ),
              Text(
                item.percent,
                style: _inter(
                  color: _dashboardMuted(context),
                  fontSize: 12.2,
                  height: 1,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _AnalyticsCategoryItem {
  const _AnalyticsCategoryItem(this.title, this.percent, this.color);

  final String title;
  final String percent;
  final Color color;
}

class _AnalyticsHealthIndexCard extends StatelessWidget {
  const _AnalyticsHealthIndexCard();

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF16A34A);

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
      decoration: _dashboardCardDecoration(context, radius: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.monitor_heart_rounded,
                color: green,
                size: 21,
              ),
              const SizedBox(width: 9),
              Text(
                'Индекс здоровья',
                style: _inter(
                  color: _dashboardText(context),
                  fontSize: 17,
                  height: 1,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Center(
            child: SizedBox(
              width: 132,
              height: 132,
              child: _AnalyticsHealthGauge(),
            ),
          ),
          const SizedBox(height: 22),
          Center(
            child: Text(
              '3 мёртвые подписки и превышение бюджета\nснижают оценку',
              textAlign: TextAlign.center,
              style: _inter(
                color: _dashboardMuted(context),
                fontSize: 13.4,
                height: 1.28,
                fontWeight: FontWeight.w500,
                letterSpacing: -0.06,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AnalyticsHealthGauge extends StatelessWidget {
  const _AnalyticsHealthGauge();

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF16A34A);

    return CustomPaint(
      painter: const _AnalyticsHealthGaugePainter(progress: 0.78),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '78',
              style: _inter(
                color: green,
                fontSize: 32,
                height: 0.95,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.55,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'ИЗ 100',
              style: _inter(
                color: _dashboardMuted(context),
                fontSize: 12.2,
                height: 1,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.25,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnalyticsHealthGaugePainter extends CustomPainter {
  const _AnalyticsHealthGaugePainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    const green = Color(0xFF16A34A);
    const background = Color(0xFFF0F1F4);
    final strokeWidth = size.width * 0.11;
    final rect = Offset.zero & size;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    paint.color = background;
    canvas.drawArc(
      rect.deflate(strokeWidth / 2),
      -math.pi / 2,
      math.pi * 2,
      false,
      paint,
    );

    paint.color = green;
    canvas.drawArc(
      rect.deflate(strokeWidth / 2),
      -math.pi / 2,
      math.pi * 2 * progress,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _AnalyticsHealthGaugePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _DashboardFeatureItem {
  const _DashboardFeatureItem({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.detailTitle,
    required this.detailSubtitle,
    required this.detailValue,
    required this.detailMeta,
    this.badge,
    this.badgeColor,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String detailTitle;
  final String detailSubtitle;
  final String detailValue;
  final String detailMeta;
  final String? badge;
  final Color? badgeColor;
}

// ignore: unused_element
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
                style: _inter(
                  fontSize: 16.5,
                  height: 1.1,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.1,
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
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: _dashboardCardDecoration(context, radius: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: categoryColor.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(11),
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
      decoration: _dashboardCardDecoration(context, radius: 20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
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
                    style: _inter(
                      color: _dashboardText(context),
                      fontSize: 15,
                      height: 1,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.1,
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


BoxDecoration _dashboardCardDecoration(BuildContext context, {double radius = 20}) {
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
  return TextStyle(
    fontFamily: 'Roboto',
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