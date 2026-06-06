part of 'profile_screen.dart';

class _ProfileNotificationsScreen extends StatefulWidget {
  const _ProfileNotificationsScreen();

  @override
  State<_ProfileNotificationsScreen> createState() => _ProfileNotificationsScreenState();
}

class _ProfileNotificationsScreenState extends State<_ProfileNotificationsScreen> {
  bool _markedRead = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_markedRead) return;
    _markedRead = true;

    final app = AppStateScope.of(context);
    if (app.unreadNotificationCount == 0) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      app.markAllNotificationsRead();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final notifications = _buildProfileNotificationItems(
      AppStateScope.of(context).sortedAppNotifications,
    );

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Row(
              children: [
                _RewardsBackButton(
                  onTap: () => Navigator.of(context).maybePop(),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Уведомления',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: colorScheme.onSurface,
                      fontSize: 22,
                      height: 1.05,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.35,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            AppCard(
              padding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
              borderRadius: 22,
              shadowBlurRadius: 18,
              shadowOffset: const Offset(0, 8),
              child: notifications.isEmpty
                  ? _EmptyNotificationsMessage(
                      color: colorScheme.onSurface.withValues(alpha: 0.48),
                    )
                  : Column(
                      children: [
                        for (var i = 0; i < notifications.length; i++) ...[
                          _NotificationCard(
                            icon: notifications[i].icon,
                            iconColor: notifications[i].color,
                            iconBackgroundColor: notifications[i].color,
                            title: notifications[i].title,
                            subtitle: notifications[i].subtitle,
                          ),
                          if (i != notifications.length - 1)
                            _NotificationDivider(
                              color: colorScheme.onSurface.withValues(alpha: 0.10),
                            ),
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyNotificationsMessage extends StatelessWidget {
  const _EmptyNotificationsMessage({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        'Новых уведомлений пока нет',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: color,
          fontSize: 14,
          height: 1.2,
          fontWeight: FontWeight.w500,
          letterSpacing: -0.08,
        ),
      ),
    );
  }
}
