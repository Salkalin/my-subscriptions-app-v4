part of 'profile_screen.dart';

class _AchievementsScreen extends StatefulWidget {
  const _AchievementsScreen({this.friendName});

  final String? friendName;

  @override
  State<_AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends State<_AchievementsScreen> {
  int _sectionIndex = 0;
  int _categoryIndex = 0;
  int _leaderboardIndex = 0;
  bool _achievementNotificationsSynced = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_achievementNotificationsSynced || widget.friendName != null) return;
    _achievementNotificationsSynced = true;

    final app = AppStateScope.of(context);
    Future.microtask(() => _syncProfileAchievementNotifications(app));
  }

  List<_AchievementViewItem> _achievementCatalog(AppController app) {
    final profileItems = widget.friendName == null
        ? _buildProfileAchievementGridItems(app)
        : _achievementGridItems;
    final extras = _extraAchievementCatalog(app);
    final ids = profileItems.map((item) => item.id).toSet();

    return [
      ...profileItems.map(_AchievementViewItem.fromGridItem),
      ...extras.where((item) => !ids.contains(item.id)),
    ];
  }

  List<_AchievementViewItem> _filteredCatalog(AppController app) {
    final source = _achievementCatalog(app);
    final selected = _achievementCategories[_categoryIndex];

    if (selected == 'Все') return source;
    return source.where((item) => item.category == selected).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final app = AppStateScope.of(context);
    final isFriend = widget.friendName != null;
    final stats = _buildProfileStats(app);
    final catalog = _achievementCatalog(app);
    final unlocked = catalog.where((item) => item.isReceived).length;
    final secrets = catalog.where((item) => item.isSecret).toList();
    final openedSecrets = secrets.where((item) => item.isReceived).length;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            _AchievementsHeader(
              title: isFriend ? 'Достижения ${widget.friendName}' : 'Достижения',
              onBack: () => Navigator.of(context).maybePop(),
              onShop: null,
            ),
            const SizedBox(height: 16),
            _AchievementsSummary(
              points: stats.points,
              unlocked: unlocked,
              total: catalog.length,
              levelTitle: _profileLevelName(stats.level),
              onShop: isFriend
                  ? null
                  : () => _open(context, const _RewardsShopScreen()),
            ),
            const SizedBox(height: 12),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeOutCubic,
              child: KeyedSubtree(
                key: ValueKey(_sectionIndex),
                child: _buildSelectedSection(
                  app: app,
                  stats: stats,
                  catalog: catalog,
                  unlocked: unlocked,
                  openedSecrets: openedSecrets,
                  secretsTotal: secrets.length,
                  isFriend: isFriend,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectedSection({
    required AppController app,
    required _ProfileStats stats,
    required List<_AchievementViewItem> catalog,
    required int unlocked,
    required int openedSecrets,
    required int secretsTotal,
    required bool isFriend,
  }) {
    switch (_sectionIndex) {
      case 1:
        return _CurrentChallengeSection(app: app);
      case 2:
        return _LeaderboardSection(
          selectedIndex: _leaderboardIndex,
          onChanged: (index) => setState(() => _leaderboardIndex = index),
          stats: stats,
        );
      case 3:
        return _SecretsSection(items: catalog.where((item) => item.isSecret).toList());
      case 4:
        return _RewardsPreviewSection(stats: stats, app: app);
      case 0:
      default:
        final selectedCategory = _achievementCategories[_categoryIndex];
        final showAll = selectedCategory == 'Все';
        final showChallenge = !isFriend && (showAll || selectedCategory == 'Регулярность');
        final showInProgress = showAll || selectedCategory == 'Основные' || selectedCategory == 'Экономия' || selectedCategory == 'Отмены';
        final showReceived = showAll || selectedCategory == 'Основные' || selectedCategory == 'Экономия' || selectedCategory == 'Отмены' || selectedCategory == 'Регулярность';
        final showSecrets = showAll || selectedCategory == 'Секретные';
        final showServiceBadges = showAll || selectedCategory == 'Сервисы';
        final showFriendsBlocks = showAll;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _AchievementCategoryChips(
              selectedIndex: _categoryIndex,
              onChanged: (index) => setState(() => _categoryIndex = index),
            ),
            if (showChallenge) ...[
              const SizedBox(height: 28),
              _MonthlyChallengeHero(app: app),
            ],
            if (showInProgress) ...[
              const SizedBox(height: 24),
              _InProgressAchievementsSection(category: selectedCategory),
            ],
            if (showReceived) ...[
              const SizedBox(height: 22),
              _ReceivedAchievementsSection(
                unlocked: unlocked,
                total: catalog.length,
                category: selectedCategory,
              ),
            ],
            if (showSecrets) ...[
              const SizedBox(height: 22),
              const _SecretAchievementsOverviewSection(),
            ],
            if (showServiceBadges) ...[
              const SizedBox(height: 18),
              _ServiceBadgesStrip(items: _serviceBadgeItems(app)),
            ],
            if (showFriendsBlocks) ...[
              const SizedBox(height: 22),
              const _FriendsLeaderboardSection(),
              const SizedBox(height: 22),
              const _FriendsActivityFeedSection(),
            ],
          ],
        );
    }
  }
}

const _achievementCategories = [
  'Все',
  'Основные',
  'Экономия',
  'Отмены',
  'Регулярность',
  'Секретные',
  'Сервисы',
];

const _achievementSections = [
  'Достижения',
  'Челлендж',
  'Лидеры',
  'Секретные',
  'Магазин',
];

class _AchievementViewItem {
  const _AchievementViewItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.rarity,
    required this.points,
    required this.progress,
    required this.icon,
    required this.color,
    required this.isReceived,
    required this.isLocked,
    required this.isSecret,
    this.hint,
  });

  factory _AchievementViewItem.fromGridItem(_AchievementGridItem item) {
    final category = _achievementCategoryFor(item);
    final isVisibleSecret = item.isSecret && item.isReceived;

    return _AchievementViewItem(
      id: item.id.isEmpty ? item.title : item.id,
      title: item.title,
      subtitle: _achievementSubtitleFor(item, category),
      category: category,
      rarity: item.rarity,
      points: _achievementPointsFor(item.rarity),
      progress: item.isReceived ? 1 : item.isSecret ? 0.28 : 0.62,
      icon: item.icon,
      color: item.color,
      isReceived: item.isReceived,
      isLocked: item.isLocked,
      isSecret: item.isSecret && !isVisibleSecret,
      hint: item.isSecret && !isVisibleSecret
          ? 'Подсказка появится после первого шага к цели.'
          : null,
    );
  }

  final String id;
  final String title;
  final String subtitle;
  final String category;
  final String rarity;
  final int points;
  final double progress;
  final IconData icon;
  final Color color;
  final bool isReceived;
  final bool isLocked;
  final bool isSecret;
  final String? hint;
}

class _AchievementsHeader extends StatelessWidget {
  const _AchievementsHeader({
    required this.title,
    required this.onBack,
    required this.onShop,
  });

  final String title;
  final VoidCallback onBack;
  final VoidCallback? onShop;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        _RewardsBackButton(onTap: onBack),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: 20,
              height: 1.08,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.35,
            ),
          ),
        ),
        if (onShop != null)
          _AchievementsPillButton(
            text: 'Магазин',
            icon: Icons.shopping_bag_outlined,
            onTap: onShop!,
          ),
      ],
    );
  }
}

class _AchievementsSummary extends StatelessWidget {
  const _AchievementsSummary({
    required this.points,
    required this.unlocked,
    required this.total,
    required this.levelTitle,
    required this.onShop,
  });

  final int points;
  final int unlocked;
  final int total;
  final String levelTitle;
  final VoidCallback? onShop;

  @override
  Widget build(BuildContext context) {
    final normalizedLevelTitle = levelTitle.trim().isEmpty ? 'Эксперт' : levelTitle;

    return Container(
      height: 174,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFF161616),
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0xFF181818),
                    const Color(0xFF151515),
                    const Color(0xFF1A1A1A),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            right: -34,
            top: -34,
            child: Container(
              width: 192,
              height: 192,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFFFF5A1F).withValues(alpha: 0.42),
                    const Color(0xFFFF5A1F).withValues(alpha: 0.16),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.42, 1.0],
                ),
              ),
            ),
          ),
          Positioned(
            left: 24,
            top: 26,
            right: 22,
            bottom: 24,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ВАШ БАЛАНС',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.54),
                    fontSize: 12.4,
                    height: 1.14,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 1.35,
                  ),
                ),
                const SizedBox(height: 7),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Flexible(
                      child: Text(
                        _formatProfileNumber(points),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 34,
                          height: 0.88,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -1.3,
                        ),
                      ),
                    ),
                    const SizedBox(width: 5),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        'баллов',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.62),
                          fontSize: 14.3,
                          height: 1,
                          fontWeight: FontWeight.w400,
                          letterSpacing: -0.45,
                        ),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    SizedBox(
                      width: 92,
                      child: _AchievementBalanceMetric(
                        label: 'ПОЛУЧЕНО',
                        value: '$unlocked/$total',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _AchievementBalanceMetric(
                        label: 'УРОВЕНЬ',
                        value: normalizedLevelTitle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    SizedBox(
                      height: 32,
                      child: ElevatedButton.icon(
                        onPressed: onShop,
                        style: ElevatedButton.styleFrom(
                          elevation: 0,
                          backgroundColor: const Color(0xFFFF5A1F),
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: const Color(0xFFFF5A1F).withValues(alpha: 0.45),
                          disabledForegroundColor: Colors.white.withValues(alpha: 0.70),
                          padding: const EdgeInsets.symmetric(horizontal: 11),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(11),
                          ),
                        ),
                        icon: const Icon(Icons.shopping_bag_outlined, size: 13.5),
                        label: const Text(
                          'Магазин',
                          style: TextStyle(
                            fontSize: 12.5,
                            height: 1,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.15,
                          ),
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
    );
  }
}

class _AchievementBalanceMetric extends StatelessWidget {
  const _AchievementBalanceMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.50),
            fontSize: 10.5,
            height: 1,
            fontWeight: FontWeight.w500,
            letterSpacing: 1.15,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14.5,
            height: 1,
            fontWeight: FontWeight.w500,
            letterSpacing: -0.25,
          ),
        ),
      ],
    );
  }
}

class _AchievementStatTile extends StatelessWidget {
  const _AchievementStatTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.accent,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AppCard(
      borderRadius: 22,
      shadowBlurRadius: 14,
      shadowOffset: const Offset(0, 6),
      padding: const EdgeInsets.fromLTRB(12, 13, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: accent, size: 19),
          ),
          const SizedBox(height: 11),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: colorScheme.onSurface.withValues(alpha: 0.52),
              fontSize: 11.5,
              height: 1,
              fontWeight: FontWeight.w500,
              letterSpacing: -0.08,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: 15.5,
              height: 1.05,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.28,
            ),
          ),
        ],
      ),
    );
  }
}

class _AchievementsSectionTabs extends StatelessWidget {
  const _AchievementsSectionTabs({required this.selectedIndex, required this.onChanged});

  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _achievementSections.length,
        separatorBuilder: (_, __) => const SizedBox(width: 5),
        itemBuilder: (context, index) {
          final selected = index == selectedIndex;

          return _AchievementsChip(
            text: _achievementSections[index],
            selected: selected,
            selectedColor: colorScheme.primary,
            onTap: () => onChanged(index),
          );
        },
      ),
    );
  }
}

class _AchievementCategoryChips extends StatelessWidget {
  const _AchievementCategoryChips({required this.selectedIndex, required this.onChanged});

  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _achievementCategories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 5),
        itemBuilder: (context, index) {
          return _AchievementsChip(
            text: _achievementCategories[index],
            selected: selectedIndex == index,
            selectedColor: const Color(0xFF161616),
            onTap: () => onChanged(index),
            compact: true,
          );
        },
      ),
    );
  }
}

class _AchievementsChip extends StatelessWidget {
  const _AchievementsChip({
    required this.text,
    required this.selected,
    required this.selectedColor,
    required this.onTap,
    this.compact = false,
  });

  final String text;
  final bool selected;
  final Color selectedColor;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(compact ? 15 : 17),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: compact ? 36 : 42,
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(horizontal: compact ? 13 : 16),
          decoration: BoxDecoration(
            color: selected
                ? selectedColor
                : colorScheme.surface.withValues(alpha: isDark ? 0.72 : 1),
            borderRadius: BorderRadius.circular(compact ? 15 : 17),
            border: Border.all(
              color: selected
                  ? selectedColor
                  : colorScheme.onSurface.withValues(alpha: isDark ? 0.12 : 0.08),
            ),
            boxShadow: [
              if (selected && !isDark)
                BoxShadow(
                  color: selectedColor.withValues(alpha: 0.22),
                  blurRadius: 14,
                  offset: const Offset(0, 7),
                ),
            ],
          ),
          child: Text(
            text,
            style: TextStyle(
              color: selected ? Colors.white : colorScheme.onSurface.withValues(alpha: 0.70),
              fontSize: compact ? 12.6 : 13.5,
              height: 1,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.12,
            ),
          ),
        ),
      ),
    );
  }
}

class _MonthlyChallengeHero extends StatelessWidget {
  const _MonthlyChallengeHero({required this.app});

  final AppController app;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final challenge = _buildProfileChallengeState(app);
    final cancelled = app.archivedSubscriptions.length;
    final current = cancelled.clamp(0, 3).toInt();
    final progress = (cancelled / 3).clamp(0.0, 1.0);
    final daysLeft = _daysUntilEndOfMonth(DateTime.now());
    final muted = colorScheme.onSurface.withValues(alpha: 0.58);
    final softMuted = colorScheme.onSurface.withValues(alpha: 0.44);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Text(
                'Челлендж месяца',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: colorScheme.onSurface,
                  fontSize: 19.5,
                  height: 1.05,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.35,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Пропустить',
              style: TextStyle(
                color: muted,
                fontSize: 13.2,
                height: 1,
                fontWeight: FontWeight.w500,
                letterSpacing: -0.08,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        AppCard(
          borderRadius: 22,
          shadowBlurRadius: 14,
          shadowOffset: const Offset(0, 6),
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(9, 7, 11, 7),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF5A1F).withValues(alpha: isDark ? 0.18 : 0.12),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.local_fire_department_rounded,
                      color: Color(0xFFFF5A1F),
                      size: 14,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'ПЕРСОНАЛЬНЫЙ · ДО КОНЦА МЕСЯЦА',
                      style: TextStyle(
                        color: const Color(0xFFFF5A1F),
                        fontSize: 10.2,
                        height: 1,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.85,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Оптимизатор',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: colorScheme.onSurface,
                  fontSize: 21,
                  height: 1.04,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.42,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Отмените 3 подписки, которыми не пользуетесь\nбольше 2 месяцев.',
                style: TextStyle(
                  color: colorScheme.onSurface.withValues(alpha: 0.70),
                  fontSize: 14.2,
                  height: 1.27,
                  fontWeight: FontWeight.w400,
                  letterSpacing: -0.08,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    'Прогресс',
                    style: TextStyle(
                      color: softMuted,
                      fontSize: 13.4,
                      height: 1,
                      fontWeight: FontWeight.w400,
                      letterSpacing: -0.05,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '$current из 3 · осталось $daysLeft дн.',
                    style: TextStyle(
                      color: colorScheme.onSurface.withValues(alpha: 0.88),
                      fontSize: 13.4,
                      height: 1,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.1,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  minHeight: 6,
                  value: progress,
                  backgroundColor: colorScheme.onSurface.withValues(alpha: isDark ? 0.16 : 0.09),
                  valueColor: AlwaysStoppedAnimation<Color>(colorScheme.onSurface),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  _ChallengeRewardBadge(text: '+250 + скидка 15%'),
                  const Spacer(),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.diamond_rounded,
                        color: Color(0xFF2F6DFF),
                        size: 14,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        challenge.isSavingsCompleted ? 'Готово' : 'Редкое',
                        style: TextStyle(
                          color: muted,
                          fontSize: 13.2,
                          height: 1,
                          fontWeight: FontWeight.w400,
                          letterSpacing: -0.06,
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
    );
  }
}

class _ChallengeRewardBadge extends StatelessWidget {
  const _ChallengeRewardBadge({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.fromLTRB(11, 8, 13, 8),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: colorScheme.onSurface.withValues(alpha: isDark ? 0.13 : 0.08),
        ),
        boxShadow: [
          if (!isDark)
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.035),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.monetization_on_rounded,
            color: Color(0xFFFF5A1F),
            size: 15,
          ),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              color: colorScheme.onSurface.withValues(alpha: 0.90),
              fontSize: 13.5,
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

class _AchievementsDashboardRow extends StatelessWidget {
  const _AchievementsDashboardRow({
    required this.unlocked,
    required this.total,
    required this.openedSecrets,
    required this.secretsTotal,
  });

  final int unlocked;
  final int total;
  final int openedSecrets;
  final int secretsTotal;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _MiniAchievementPanel(
            title: 'Получено',
            value: '$unlocked',
            subtitle: 'из $total',
            icon: Icons.emoji_events_outlined,
            color: const Color(0xFF20B26B),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _MiniAchievementPanel(
            title: 'Секретные',
            value: '$openedSecrets',
            subtitle: 'из $secretsTotal открыто',
            icon: Icons.lock_open_rounded,
            color: const Color(0xFF7C5CFF),
          ),
        ),
      ],
    );
  }
}



class _AchievementDetailsData {
  const _AchievementDetailsData({
    required this.title,
    required this.subtitle,
    required this.rarity,
    required this.reward,
    required this.bonus,
    required this.progress,
    required this.progressValue,
    required this.icon,
    required this.color,
    required this.iconBackground,
    this.isLocked = false,
  });

  factory _AchievementDetailsData.fromInProgress(_InProgressAchievementItem item) {
    final cleanSubtitle = item.subtitle.replaceAll('\n', ' ');
    final progressValue = switch (item.title) {
      'Оптимизатор' => '3 850 / 5 000',
      'Министр финансов' => '3 800 / 20 000',
      'Маг экономии' => '4 000 / 100 000',
      'Чистка шкафа' => '2 / 3',
      _ => item.progressLabel,
    };

    return _AchievementDetailsData(
      title: item.title,
      subtitle: cleanSubtitle,
      rarity: item.title == 'Маг экономии' ? 'Легендарное' : 'Редкое',
      reward: '${item.points} баллов',
      bonus: item.title == 'Оптимизатор' ? 'скидка 15%' : '—',
      progress: item.progress,
      progressValue: progressValue,
      icon: item.icon,
      color: item.color,
      iconBackground: item.iconBackground,
    );
  }

  factory _AchievementDetailsData.fromReceived(_ReceivedAchievementItem item) {
    return _AchievementDetailsData(
      title: item.title,
      subtitle: item.subtitle.replaceAll('\n', ' '),
      rarity: item.rarity,
      reward: '${item.points} баллов',
      bonus: '—',
      progress: 1,
      progressValue: 'Выполнено',
      icon: item.icon,
      color: item.color,
      iconBackground: item.iconBackground,
    );
  }

  factory _AchievementDetailsData.fromSecret(_SecretAchievementOverviewItem item) {
    final locked = !item.isUnlocked;
    return _AchievementDetailsData(
      title: locked ? '??? ???' : item.title,
      subtitle: locked ? item.subtitle.replaceAll('\n', ' ') : 'Секретное достижение открыто!',
      rarity: locked ? 'Скрыто' : item.rarity,
      reward: locked ? '—' : '${item.points} баллов',
      bonus: locked ? 'Подсказка скрыта' : '—',
      progress: locked ? item.progress : 1,
      progressValue: locked ? item.progressLabel : 'Выполнено',
      icon: locked ? Icons.lock_rounded : item.icon,
      color: locked ? const Color(0xFF8C9198) : item.color,
      iconBackground: locked ? const Color(0xFFEDEBE6) : item.iconBackground,
      isLocked: locked,
    );
  }

  final String title;
  final String subtitle;
  final String rarity;
  final String reward;
  final String bonus;
  final double progress;
  final String progressValue;
  final IconData icon;
  final Color color;
  final Color iconBackground;
  final bool isLocked;
}

void _showAchievementDetailsBottomSheet(
  BuildContext context,
  _AchievementDetailsData achievement,
) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: false,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.42),
    builder: (context) => _AchievementDetailsBottomSheet(achievement: achievement),
  );
}

class _AchievementDetailsBottomSheet extends StatelessWidget {
  const _AchievementDetailsBottomSheet({required this.achievement});

  final _AchievementDetailsData achievement;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final muted = colorScheme.onSurface.withValues(alpha: 0.48);
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final progressColor = achievement.isLocked ? muted : achievement.color;

    return Padding(
      padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 32),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(22, 14, 22, bottomPadding + 22),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.36 : 0.12),
                blurRadius: 28,
                offset: const Offset(0, -10),
              ),
            ],
          ),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 34,
                    height: 4,
                    decoration: BoxDecoration(
                      color: colorScheme.onSurface.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Center(
                  child: Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: achievement.iconBackground.withValues(alpha: isDark ? 0.18 : 1),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Icon(
                      achievement.icon,
                      color: achievement.color,
                      size: 34,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  achievement.title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colorScheme.onSurface.withValues(alpha: 0.88),
                    fontSize: 21,
                    height: 1.08,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.35,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  achievement.rarity.toUpperCase(),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: achievement.isLocked ? muted : achievement.color,
                    fontSize: 11.8,
                    height: 1,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2.6,
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  achievement.subtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: colorScheme.onSurface.withValues(alpha: 0.62),
                    fontSize: 14.2,
                    height: 1.28,
                    fontWeight: FontWeight.w400,
                    letterSpacing: -0.10,
                  ),
                ),
                const SizedBox(height: 20),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    minHeight: 6.5,
                    value: achievement.progress.clamp(0.0, 1.0).toDouble(),
                    backgroundColor: colorScheme.onSurface.withValues(alpha: isDark ? 0.14 : 0.08),
                    valueColor: AlwaysStoppedAnimation<Color>(progressColor),
                  ),
                ),
                const SizedBox(height: 13),
                Row(
                  children: [
                    Text(
                      achievement.progress >= 1 ? 'Статус' : 'Прогресс',
                      style: TextStyle(
                        color: muted,
                        fontSize: 12.5,
                        height: 1,
                        fontWeight: FontWeight.w500,
                        letterSpacing: -0.08,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      achievement.progressValue,
                      style: TextStyle(
                        color: colorScheme.onSurface.withValues(alpha: 0.50),
                        fontSize: 12.5,
                        height: 1,
                        fontWeight: FontWeight.w500,
                        letterSpacing: -0.08,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(
                      child: _AchievementDetailsInfoCard(
                        title: 'НАГРАДА',
                        value: achievement.reward,
                        valuePrefixBold: true,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _AchievementDetailsInfoCard(
                        title: 'БОНУС',
                        value: achievement.bonus,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                SizedBox(
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      backgroundColor: const Color(0xFF161616),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    icon: const Icon(Icons.share_rounded, size: 20),
                    label: const Text(
                      'Поделиться',
                      style: TextStyle(
                        fontSize: 15,
                        height: 1,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.12,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AchievementDetailsInfoCard extends StatelessWidget {
  const _AchievementDetailsInfoCard({
    required this.title,
    required this.value,
    this.valuePrefixBold = false,
  });

  final String title;
  final String value;
  final bool valuePrefixBold;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      constraints: const BoxConstraints(minHeight: 74),
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 12),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.12),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.018),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: TextStyle(
              color: colorScheme.onSurface.withValues(alpha: 0.42),
              fontSize: 11.2,
              height: 1,
              fontWeight: FontWeight.w600,
              letterSpacing: 2.3,
            ),
          ),
          const SizedBox(height: 13),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: colorScheme.onSurface.withValues(alpha: 0.88),
              fontSize: 18,
              height: 1,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.25,
            ),
          ),
        ],
      ),
    );
  }
}

class _InProgressAchievementsSection extends StatelessWidget {
  const _InProgressAchievementsSection({required this.category});

  final String category;

  static const _items = [
    _InProgressAchievementItem(
      title: 'Оптимизатор',
      subtitle: 'Накопите экономию 5\n000 ₽',
      progressLabel: '77%',
      points: '+100',
      progress: 0.77,
      icon: Icons.show_chart_rounded,
      color: Color(0xFF4A73F3),
      iconBackground: Color(0xFFEFF3FF),
      category: 'Экономия',
    ),
    _InProgressAchievementItem(
      title: 'Министр финансов',
      subtitle: 'Сэкономьте 20 000 ₽ на\nподписках',
      progressLabel: '19%',
      points: '+500',
      progress: 0.19,
      icon: Icons.workspace_premium_rounded,
      color: Color(0xFF8D63E6),
      iconBackground: Color(0xFFF3ECFF),
      category: 'Экономия',
    ),
    _InProgressAchievementItem(
      title: 'Маг экономии',
      subtitle: 'Накопленная экономия\n100 000 ₽',
      progressLabel: '4%',
      points: '+2000',
      progress: 0.04,
      icon: Icons.auto_fix_high_rounded,
      color: Color(0xFFC9A13B),
      iconBackground: Color(0xFFFFF5D9),
      category: 'Экономия',
    ),
    _InProgressAchievementItem(
      title: 'Чистка шкафа',
      subtitle: 'Отмените 3 подписки',
      progressLabel: '67%',
      points: '+50',
      progress: 0.67,
      icon: Icons.cleaning_services_rounded,
      color: Color(0xFF4776E8),
      iconBackground: Color(0xFFEFF3FF),
      category: 'Отмены',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final visibleItems = category == 'Все'
        ? _items
        : _items.where((item) => item.category == category).toList();

    if (visibleItems.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Text(
                'В процессе',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: colorScheme.onSurface,
                  fontSize: 19.5,
                  height: 1.05,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.35,
                ),
              ),
            ),
            _ArrowActionText(
              label: 'Все',
              color: colorScheme.onSurface.withValues(alpha: 0.48),
              labelFontSize: 13,
              arrowFontSize: 18,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.08,
            ),
          ],
        ),
        const SizedBox(height: 10),
        GridView.builder(
          itemCount: visibleItems.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 14,
            childAspectRatio: 1.03,
          ),
          itemBuilder: (context, index) {
            final item = visibleItems[index];
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _showAchievementDetailsBottomSheet(
                context,
                _AchievementDetailsData.fromInProgress(item),
              ),
              child: _InProgressAchievementCard(item: item),
            );
          },
        ),
      ],
    );
  }
}

class _InProgressAchievementItem {
  const _InProgressAchievementItem({
    required this.title,
    required this.subtitle,
    required this.progressLabel,
    required this.points,
    required this.progress,
    required this.icon,
    required this.color,
    required this.iconBackground,
    required this.category,
  });

  final String title;
  final String subtitle;
  final String progressLabel;
  final String points;
  final double progress;
  final IconData icon;
  final Color color;
  final Color iconBackground;
  final String category;
}

class _InProgressAchievementCard extends StatelessWidget {
  const _InProgressAchievementCard({required this.item});

  final _InProgressAchievementItem item;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = colorScheme.onSurface.withValues(alpha: 0.48);

    return AppCard(
      borderRadius: 20,
      shadowBlurRadius: 12,
      shadowOffset: const Offset(0, 5),
      padding: const EdgeInsets.fromLTRB(14, 15, 14, 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: item.iconBackground.withValues(alpha: isDark ? 0.18 : 1),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              item.icon,
              color: item.color,
              size: 22,
            ),
          ),
          const Spacer(),
          Text(
            item.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: colorScheme.onSurface.withValues(alpha: 0.82),
              fontSize: 14.6,
              height: 1.06,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.25,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            item.subtitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: muted,
              fontSize: 12.2,
              height: 1.22,
              fontWeight: FontWeight.w400,
              letterSpacing: -0.08,
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              minHeight: 4.5,
              value: item.progress,
              backgroundColor: colorScheme.onSurface.withValues(alpha: isDark ? 0.16 : 0.08),
              valueColor: AlwaysStoppedAnimation<Color>(item.color),
            ),
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              Text(
                item.progressLabel,
                style: TextStyle(
                  color: muted,
                  fontSize: 11.8,
                  height: 1,
                  fontWeight: FontWeight.w500,
                  letterSpacing: -0.05,
                ),
              ),
              const Spacer(),
              Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  color: Color(0xFFFF6A3D),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                item.points,
                style: TextStyle(
                  color: colorScheme.onSurface.withValues(alpha: 0.82),
                  fontSize: 13.1,
                  height: 1,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}


class _ReceivedAchievementsSection extends StatelessWidget {
  const _ReceivedAchievementsSection({
    required this.unlocked,
    required this.total,
    required this.category,
  });

  final int unlocked;
  final int total;
  final String category;

  static const _items = [
    _ReceivedAchievementItem(
      title: 'Первая копейка',
      subtitle: 'Сэкономьте свои первые\n1 000 ₽',
      rarity: 'Обычное',
      points: '+10',
      icon: Icons.savings_rounded,
      color: Color(0xFF2E9A49),
      iconBackground: Color(0xFFEAF7EF),
      category: 'Экономия',
    ),
    _ReceivedAchievementItem(
      title: 'Эконом-класс',
      subtitle: 'Накопите экономию 1 000\n₽',
      rarity: 'Обычное',
      points: '+30',
      icon: Icons.payments_rounded,
      color: Color(0xFF2E9A49),
      iconBackground: Color(0xFFEAF7EF),
      category: 'Экономия',
    ),
    _ReceivedAchievementItem(
      title: 'Смелый шаг',
      subtitle: 'Отмените свою первую\nподписку',
      rarity: 'Обычное',
      points: '+20',
      icon: Icons.cancel_rounded,
      color: Color(0xFF2E9A49),
      iconBackground: Color(0xFFEAF7EF),
      category: 'Отмены',
    ),
    _ReceivedAchievementItem(
      title: 'Первая оплата',
      subtitle: 'Совершите первую\nоплату через сервис',
      rarity: 'Обычное',
      points: '+10',
      icon: Icons.credit_card_rounded,
      color: Color(0xFF2E9A49),
      iconBackground: Color(0xFFEAF7EF),
      category: 'Основные',
    ),
    _ReceivedAchievementItem(
      title: 'Постоянный клиент',
      subtitle: 'Активные подписки 3\nмесяца',
      rarity: 'Редкое',
      points: '+100',
      icon: Icons.how_to_reg_rounded,
      color: Color(0xFF4776E8),
      iconBackground: Color(0xFFEFF3FF),
      category: 'Регулярность',
    ),
    _ReceivedAchievementItem(
      title: 'Метроном',
      subtitle: '7 дней подряд в\nприложении',
      rarity: 'Обычное',
      points: '+25',
      icon: Icons.local_fire_department_rounded,
      color: Color(0xFF2E9A49),
      iconBackground: Color(0xFFEAF7EF),
      category: 'Регулярность',
    ),
    _ReceivedAchievementItem(
      title: 'Первый анализ',
      subtitle: 'Откройте отчёт «На что\nуходят деньги»',
      rarity: 'Обычное',
      points: '+10',
      icon: Icons.pie_chart_rounded,
      color: Color(0xFF2E9A49),
      iconBackground: Color(0xFFEAF7EF),
      category: 'Экономия',
    ),
    _ReceivedAchievementItem(
      title: 'Шерлок',
      subtitle: 'Найдите забытую\nподписку',
      rarity: 'Редкое',
      points: '+50',
      icon: Icons.search_rounded,
      color: Color(0xFF4776E8),
      iconBackground: Color(0xFFEFF3FF),
      category: 'Экономия',
    ),
    _ReceivedAchievementItem(
      title: 'Друг в деле',
      subtitle: 'Пригласите 1 друга',
      rarity: 'Обычное',
      points: '+50',
      icon: Icons.person_add_rounded,
      color: Color(0xFF2E9A49),
      iconBackground: Color(0xFFEAF7EF),
      category: 'Основные',
    ),
    _ReceivedAchievementItem(
      title: 'Знакомство',
      subtitle: 'Добавьте свою первую\nподписку',
      rarity: 'Обычное',
      points: '+5',
      icon: Icons.add_rounded,
      color: Color(0xFF2E9A49),
      iconBackground: Color(0xFFEAF7EF),
      category: 'Основные',
    ),
    _ReceivedAchievementItem(
      title: 'Архивариус',
      subtitle: 'Добавьте 5 подписок\nвручную',
      rarity: 'Обычное',
      points: '+20',
      icon: Icons.account_tree_rounded,
      color: Color(0xFF2E9A49),
      iconBackground: Color(0xFFEAF7EF),
      category: 'Основные',
    ),
    _ReceivedAchievementItem(
      title: 'Полное досье',
      subtitle: 'Заполните профиль\nполностью',
      rarity: 'Обычное',
      points: '+15',
      icon: Icons.badge_rounded,
      color: Color(0xFF2E9A49),
      iconBackground: Color(0xFFEAF7EF),
      category: 'Основные',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final visibleItems = category == 'Все'
        ? _items
        : _items.where((item) => item.category == category).toList();

    if (visibleItems.isEmpty) return const SizedBox.shrink();


    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Text(
                'Получено',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: colorScheme.onSurface,
                  fontSize: 19.5,
                  height: 1.05,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.35,
                ),
              ),
            ),
            Text(
              '12 из 28',
              style: TextStyle(
                color: colorScheme.onSurface.withValues(alpha: 0.48),
                fontSize: 13,
                height: 1,
                fontWeight: FontWeight.w500,
                letterSpacing: -0.08,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        GridView.builder(
          itemCount: visibleItems.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 14,
            childAspectRatio: 1.03,
          ),
          itemBuilder: (context, index) {
            final item = visibleItems[index];
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _showAchievementDetailsBottomSheet(
                context,
                _AchievementDetailsData.fromReceived(item),
              ),
              child: _ReceivedAchievementCard(item: item),
            );
          },
        ),
      ],
    );
  }
}

class _ReceivedAchievementItem {
  const _ReceivedAchievementItem({
    required this.title,
    required this.subtitle,
    required this.rarity,
    required this.points,
    required this.icon,
    required this.color,
    required this.iconBackground,
    required this.category,
  });

  final String title;
  final String subtitle;
  final String rarity;
  final String points;
  final IconData icon;
  final Color color;
  final Color iconBackground;
  final String category;
}

class _ReceivedAchievementCard extends StatelessWidget {
  const _ReceivedAchievementCard({required this.item});

  final _ReceivedAchievementItem item;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = colorScheme.onSurface.withValues(alpha: 0.48);

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 15, 14, 13),
      decoration: BoxDecoration(
        color: colorScheme.surface.withValues(alpha: isDark ? 0.70 : 1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colorScheme.onSurface.withValues(alpha: isDark ? 0.22 : 0.90),
          width: 1,
        ),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            right: 0,
            top: 0,
            child: Container(
              width: 22,
              height: 22,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: Color(0xFF161616),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_rounded,
                color: Colors.white,
                size: 13.5,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: item.iconBackground.withValues(alpha: isDark ? 0.18 : 1),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  item.icon,
                  color: item.color,
                  size: 22,
                ),
              ),
              const Spacer(),
              Text(
                item.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: colorScheme.onSurface.withValues(alpha: 0.86),
                  fontSize: 14.6,
                  height: 1.06,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.25,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                item.subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: muted,
                  fontSize: 12.2,
                  height: 1.22,
                  fontWeight: FontWeight.w400,
                  letterSpacing: -0.08,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.rarity,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: muted,
                        fontSize: 11.8,
                        height: 1,
                        fontWeight: FontWeight.w500,
                        letterSpacing: -0.05,
                      ),
                    ),
                  ),
                  Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFF5A1F),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    item.points,
                    style: TextStyle(
                      color: colorScheme.onSurface.withValues(alpha: 0.86),
                      fontSize: 13.1,
                      height: 1,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.12,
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


class _SecretAchievementsOverviewSection extends StatelessWidget {
  const _SecretAchievementsOverviewSection();

  static const _items = [
    _SecretAchievementOverviewItem(
      title: 'Полуночник',
      subtitle: 'Секретное достижение\nоткрыто!',
      rarity: 'Обычное',
      points: '+30',
      icon: Icons.dark_mode_rounded,
      color: Color(0xFF2E9A49),
      iconBackground: Color(0xFFEAF7EF),
      isUnlocked: true,
    ),
    _SecretAchievementOverviewItem(
      title: '??? ???',
      subtitle: 'Что если поменять одно на\nдругое — но дешевле?',
      progressLabel: '60%',
      progress: 0.60,
      icon: Icons.question_mark_rounded,
      isUnlocked: false,
    ),
    _SecretAchievementOverviewItem(
      title: 'Шпион',
      subtitle: 'Секретное достижение\nоткрыто!',
      rarity: 'Редкое',
      points: '+75',
      icon: Icons.local_police_rounded,
      color: Color(0xFF4776E8),
      iconBackground: Color(0xFFEFF3FF),
      isUnlocked: true,
    ),
    _SecretAchievementOverviewItem(
      title: '??? ???',
      subtitle: 'Идеальный момент\nсуществует.',
      progressLabel: '40%',
      progress: 0.40,
      icon: Icons.question_mark_rounded,
      isUnlocked: false,
    ),
    _SecretAchievementOverviewItem(
      title: 'Гуру категорий',
      subtitle: 'Секретное достижение\nоткрыто!',
      rarity: 'Редкое',
      points: '+40',
      icon: Icons.account_tree_rounded,
      color: Color(0xFF4776E8),
      iconBackground: Color(0xFFEFF3FF),
      isUnlocked: true,
    ),
    _SecretAchievementOverviewItem(
      title: '??? ???',
      subtitle: 'Ваш друг сэкономил\nбольшую сумму...',
      progressLabel: '20%',
      progress: 0.20,
      icon: Icons.question_mark_rounded,
      isUnlocked: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Text(
                'Секретные',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: colorScheme.onSurface,
                  fontSize: 19.5,
                  height: 1.05,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.35,
                ),
              ),
            ),
            Text(
              '3 из 6 открыто',
              style: TextStyle(
                color: colorScheme.onSurface.withValues(alpha: 0.48),
                fontSize: 13,
                height: 1,
                fontWeight: FontWeight.w500,
                letterSpacing: -0.08,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        GridView.builder(
          itemCount: _items.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 14,
            childAspectRatio: 1.03,
          ),
          itemBuilder: (context, index) {
            final item = _items[index];
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _showAchievementDetailsBottomSheet(
                context,
                _AchievementDetailsData.fromSecret(item),
              ),
              child: _SecretAchievementOverviewCard(item: item),
            );
          },
        ),
      ],
    );
  }
}

class _SecretAchievementOverviewItem {
  const _SecretAchievementOverviewItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isUnlocked,
    this.rarity = 'Обычное',
    this.points = '',
    this.progressLabel = '',
    this.progress = 0,
    this.color = const Color(0xFF8C9198),
    this.iconBackground = const Color(0xFFEDEBE6),
  });

  final String title;
  final String subtitle;
  final String rarity;
  final String points;
  final String progressLabel;
  final double progress;
  final IconData icon;
  final Color color;
  final Color iconBackground;
  final bool isUnlocked;
}

class _SecretAchievementOverviewCard extends StatelessWidget {
  const _SecretAchievementOverviewCard({required this.item});

  final _SecretAchievementOverviewItem item;

  @override
  Widget build(BuildContext context) {
    if (item.isUnlocked) return _UnlockedSecretAchievementCard(item: item);
    return _LockedSecretAchievementCard(item: item);
  }
}

class _UnlockedSecretAchievementCard extends StatelessWidget {
  const _UnlockedSecretAchievementCard({required this.item});

  final _SecretAchievementOverviewItem item;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = colorScheme.onSurface.withValues(alpha: 0.48);

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 15, 14, 13),
      decoration: BoxDecoration(
        color: colorScheme.surface.withValues(alpha: isDark ? 0.70 : 1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colorScheme.onSurface.withValues(alpha: isDark ? 0.22 : 0.90),
          width: 1,
        ),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            right: 0,
            top: 0,
            child: Container(
              width: 22,
              height: 22,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: Color(0xFF161616),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_rounded,
                color: Colors.white,
                size: 13.5,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: item.iconBackground.withValues(alpha: isDark ? 0.18 : 1),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  item.icon,
                  color: item.color,
                  size: 22,
                ),
              ),
              const Spacer(),
              Text(
                item.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: colorScheme.onSurface.withValues(alpha: 0.86),
                  fontSize: 14.6,
                  height: 1.06,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.25,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                item.subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: muted,
                  fontSize: 12.2,
                  height: 1.22,
                  fontWeight: FontWeight.w400,
                  letterSpacing: -0.08,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.rarity,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: muted,
                        fontSize: 11.8,
                        height: 1,
                        fontWeight: FontWeight.w500,
                        letterSpacing: -0.05,
                      ),
                    ),
                  ),
                  Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFF5A1F),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    item.points,
                    style: TextStyle(
                      color: colorScheme.onSurface.withValues(alpha: 0.86),
                      fontSize: 13.1,
                      height: 1,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.12,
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

class _LockedSecretAchievementCard extends StatelessWidget {
  const _LockedSecretAchievementCard({required this.item});

  final _SecretAchievementOverviewItem item;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = colorScheme.onSurface.withValues(alpha: 0.48);
    final lockedColor = colorScheme.onSurface.withValues(alpha: isDark ? 0.58 : 0.45);

    return CustomPaint(
      painter: _DashedRRectBorderPainter(
        color: colorScheme.onSurface.withValues(alpha: isDark ? 0.26 : 0.18),
        radius: 20,
      ),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 15, 14, 13),
        decoration: BoxDecoration(
          color: colorScheme.surface.withValues(alpha: isDark ? 0.42 : 0.40),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFFEDEBE6).withValues(alpha: isDark ? 0.20 : 1),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(
                item.icon,
                color: lockedColor,
                size: 22,
              ),
            ),
            const Spacer(),
            Text(
              item.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: muted,
                fontSize: 14.6,
                height: 1.06,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.25,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              item.subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: muted,
                fontSize: 12.2,
                height: 1.22,
                fontWeight: FontWeight.w400,
                fontStyle: FontStyle.italic,
                letterSpacing: -0.08,
              ),
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                minHeight: 4.5,
                value: item.progress,
                backgroundColor: colorScheme.onSurface.withValues(alpha: isDark ? 0.16 : 0.08),
                valueColor: AlwaysStoppedAnimation<Color>(
                  colorScheme.onSurface.withValues(alpha: isDark ? 0.40 : 0.40),
                ),
              ),
            ),
            const SizedBox(height: 9),
            Row(
              children: [
                Text(
                  item.progressLabel,
                  style: TextStyle(
                    color: muted,
                    fontSize: 11.8,
                    height: 1,
                    fontWeight: FontWeight.w500,
                    letterSpacing: -0.05,
                  ),
                ),
                const Spacer(),
                Icon(
                  Icons.lock_rounded,
                  size: 13,
                  color: lockedColor,
                ),
                const SizedBox(width: 5),
                Text(
                  'Скрыто',
                  style: TextStyle(
                    color: colorScheme.onSurface.withValues(alpha: 0.84),
                    fontSize: 12.6,
                    height: 1,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.10,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DashedRRectBorderPainter extends CustomPainter {
  const _DashedRRectBorderPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          Radius.circular(radius),
        ),
      );

    for (final metric in path.computeMetrics()) {
      double distance = 0;
      const dash = 4.0;
      const gap = 4.0;
      while (distance < metric.length) {
        final end = distance + dash;
        final dashEnd = end < metric.length ? end : metric.length;
        canvas.drawPath(metric.extractPath(distance, dashEnd), paint);
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRRectBorderPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.radius != radius;
  }
}

class _MiniAchievementPanel extends StatelessWidget {
  const _MiniAchievementPanel({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AppCard(
      borderRadius: 24,
      shadowBlurRadius: 14,
      shadowOffset: const Offset(0, 7),
      padding: const EdgeInsets.fromLTRB(15, 15, 15, 14),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colorScheme.onSurface.withValues(alpha: 0.58),
                    fontSize: 12.3,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      value,
                      style: TextStyle(
                        color: colorScheme.onSurface,
                        fontSize: 22,
                        height: 1,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.20,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: colorScheme.onSurface.withValues(alpha: 0.46),
                          fontSize: 12.2,
                          fontWeight: FontWeight.w500,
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
    );
  }
}

class _ServiceBadgesStrip extends StatelessWidget {
  const _ServiceBadgesStrip({required this.items});

  final List<_ServiceBadgeItem> items;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 1),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Бейджи от сервисов',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colorScheme.onSurface,
                    fontSize: 19.5,
                    height: 1.05,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.35,
                  ),
                ),
              ),
              _ArrowActionText(
                label: 'Все',
                color: colorScheme.onSurface.withValues(alpha: 0.48),
                labelFontSize: 13,
                arrowFontSize: 18,
                fontWeight: FontWeight.w500,
                letterSpacing: -0.08,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 132,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(width: 11),
            itemBuilder: (context, index) {
              return _ServiceBadgeCard(item: items[index]);
            },
          ),
        ),
      ],
    );
  }
}

class _ServiceBadgeCard extends StatelessWidget {
  const _ServiceBadgeCard({required this.item});

  final _ServiceBadgeItem item;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: 128,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.09),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 14,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: item.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              item.icon,
              color: item.color,
              size: 24,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            item.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: 12.4,
              height: 1.0,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.22,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            item.subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colorScheme.onSurface.withValues(alpha: 0.48),
              fontSize: 10.5,
              height: 1,
              fontWeight: FontWeight.w500,
              letterSpacing: -0.08,
            ),
          ),
        ],
      ),
    );
  }
}

class _ArrowActionText extends StatelessWidget {
  const _ArrowActionText({
    required this.label,
    required this.color,
    required this.labelFontSize,
    required this.arrowFontSize,
    required this.fontWeight,
    required this.letterSpacing,
  });

  final String label;
  final Color color;
  final double labelFontSize;
  final double arrowFontSize;
  final FontWeight fontWeight;
  final double letterSpacing;

  @override
  Widget build(BuildContext context) {
    return RichText(
      maxLines: 1,
      text: TextSpan(
        children: [
          TextSpan(
            text: label,
            style: TextStyle(
              color: color,
              fontSize: labelFontSize,
              height: 1,
              fontWeight: fontWeight,
              letterSpacing: letterSpacing,
            ),
          ),
          TextSpan(
            text: ' →',
            style: TextStyle(
              color: color,
              fontSize: arrowFontSize,
              height: 1,
              fontWeight: fontWeight,
              letterSpacing: letterSpacing,
            ),
          ),
        ],
      ),
    );
  }
}


class _FriendsLeaderboardSection extends StatefulWidget {
  const _FriendsLeaderboardSection();

  @override
  State<_FriendsLeaderboardSection> createState() => _FriendsLeaderboardSectionState();
}

class _FriendsLeaderboardSectionState extends State<_FriendsLeaderboardSection> {
  int _selectedIndex = 0;

  static const _tabs = ['Баллы', 'Экономия', 'Отмены', 'Категории'];

  static const _rowsByTab = <List<_FriendLeaderboardRow>>[
    [
      _FriendLeaderboardRow(place: 1, initial: 'А', name: 'Анна К.', value: '2 840 баллов', showChallenge: true),
      _FriendLeaderboardRow(place: 2, initial: 'И', name: 'Иван П.', value: '2 110 баллов', showChallenge: true),
      _FriendLeaderboardRow(place: 3, initial: 'Я', name: 'Вы · вы', value: '1 245 баллов', showChallenge: false),
      _FriendLeaderboardRow(place: 4, initial: 'М', name: 'Мария С.', value: '980 баллов', showChallenge: true),
      _FriendLeaderboardRow(place: 5, initial: 'П', name: 'Пётр Л.', value: '540 баллов', showChallenge: true),
    ],
    [
      _FriendLeaderboardRow(place: 1, initial: 'И', name: 'Иван П.', value: '18 400 ₽ за всё время', showChallenge: true),
      _FriendLeaderboardRow(place: 2, initial: 'А', name: 'Анна К.', value: '12 200 ₽ за всё время', showChallenge: true),
      _FriendLeaderboardRow(place: 3, initial: 'М', name: 'Мария С.', value: '7 850 ₽ за всё время', showChallenge: true),
      _FriendLeaderboardRow(place: 4, initial: 'Я', name: 'Вы · вы', value: '3 850 ₽ за всё время', showChallenge: false),
      _FriendLeaderboardRow(place: 5, initial: 'П', name: 'Пётр Л.', value: '1 200 ₽ за всё время', showChallenge: true),
    ],
    [
      _FriendLeaderboardRow(place: 1, initial: 'А', name: 'Анна К.', value: '5 отмен в этом месяце', showChallenge: true),
      _FriendLeaderboardRow(place: 2, initial: 'Я', name: 'Вы · вы', value: '2 отмены в этом месяце', showChallenge: false),
      _FriendLeaderboardRow(place: 3, initial: 'И', name: 'Иван П.', value: '2 отмены в этом месяце', showChallenge: true),
      _FriendLeaderboardRow(place: 4, initial: 'М', name: 'Мария С.', value: '1 отмена в этом месяце', showChallenge: true),
      _FriendLeaderboardRow(place: 5, initial: 'П', name: 'Пётр Л.', value: '0 отмен в этом месяце', showChallenge: true),
    ],
    [
      _FriendLeaderboardRow(place: 1, initial: 'М', name: 'Мария С.', value: '9 категорий', showChallenge: true),
      _FriendLeaderboardRow(place: 2, initial: 'А', name: 'Анна К.', value: '7 категорий', showChallenge: true),
      _FriendLeaderboardRow(place: 3, initial: 'И', name: 'Иван П.', value: '5 категорий', showChallenge: true),
      _FriendLeaderboardRow(place: 4, initial: 'Я', name: 'Вы · вы', value: '4 категории', showChallenge: false),
      _FriendLeaderboardRow(place: 5, initial: 'П', name: 'Пётр Л.', value: '3 категории', showChallenge: true),
    ],
  ];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final rows = _rowsByTab[_selectedIndex];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 1),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Среди друзей',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colorScheme.onSurface,
                    fontSize: 19.5,
                    height: 1.05,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.35,
                  ),
                ),
              ),
              Text(
                'Пригласить',
                style: TextStyle(
                  color: colorScheme.onSurface.withValues(alpha: 0.48),
                  fontSize: 13,
                  height: 1,
                  fontWeight: FontWeight.w500,
                  letterSpacing: -0.08,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 13),
        Container(
          height: 48,
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: colorScheme.outline.withValues(alpha: 0.10),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.018),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            children: List.generate(_tabs.length, (index) {
              final selected = index == _selectedIndex;
              return Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _selectedIndex = index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOutCubic,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected ? const Color(0xFF161616) : Colors.transparent,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      _tabs[index],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: selected
                            ? Colors.white
                            : colorScheme.onSurface.withValues(alpha: 0.52),
                        fontSize: 12.6,
                        height: 1,
                        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                        letterSpacing: -0.10,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: colorScheme.outline.withValues(alpha: 0.10),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.022),
                blurRadius: 14,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Column(
              children: List.generate(rows.length, (index) {
                return _FriendLeaderboardTile(
                  row: rows[index],
                  showDivider: index != rows.length - 1,
                );
              }),
            ),
          ),
        ),
      ],
    );
  }
}

class _FriendLeaderboardRow {
  const _FriendLeaderboardRow({
    required this.place,
    required this.initial,
    required this.name,
    required this.value,
    required this.showChallenge,
  });

  final int place;
  final String initial;
  final String name;
  final String value;
  final bool showChallenge;
}

class _FriendLeaderboardTile extends StatelessWidget {
  const _FriendLeaderboardTile({required this.row, required this.showDivider});

  final _FriendLeaderboardRow row;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final placeColor = switch (row.place) {
      1 => const Color(0xFFC99A24),
      2 => const Color(0xFF9AA0A4),
      3 => const Color(0xFFC2763A),
      _ => colorScheme.onSurface.withValues(alpha: 0.48),
    };

    return Container(
      height: 58,
      decoration: BoxDecoration(
        border: showDivider
            ? Border(
                bottom: BorderSide(
                  color: colorScheme.outline.withValues(alpha: 0.09),
                ),
              )
            : null,
      ),
      child: Row(
        children: [
          SizedBox(
            width: 45,
            child: Center(
              child: Text(
                row.place.toString(),
                style: TextStyle(
                  color: placeColor,
                  fontSize: 13,
                  height: 1,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.10,
                ),
              ),
            ),
          ),
          Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: Color(0xFFFFE7DD),
              shape: BoxShape.circle,
            ),
            child: Text(
              row.initial,
              style: const TextStyle(
                color: Color(0xFFFF5A2A),
                fontSize: 13.5,
                height: 1,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.10,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  row.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colorScheme.onSurface.withValues(alpha: 0.90),
                    fontSize: 14.2,
                    height: 1.05,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.20,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  row.value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colorScheme.onSurface.withValues(alpha: 0.48),
                    fontSize: 12.5,
                    height: 1,
                    fontWeight: FontWeight.w500,
                    letterSpacing: -0.08,
                  ),
                ),
              ],
            ),
          ),
          if (row.showChallenge)
            Container(
              height: 32,
              padding: const EdgeInsets.symmetric(horizontal: 15),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: colorScheme.outline.withValues(alpha: 0.13),
                ),
              ),
              child: Text(
                'Вызов',
                style: TextStyle(
                  color: colorScheme.onSurface.withValues(alpha: 0.88),
                  fontSize: 12.4,
                  height: 1,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.10,
                ),
              ),
            ),
          SizedBox(width: row.showChallenge ? 15 : 92),
        ],
      ),
    );
  }
}


class _FriendsActivityFeedSection extends StatelessWidget {
  const _FriendsActivityFeedSection();

  static const _items = [
    _FriendActivityItem(
      initial: 'А',
      name: 'Анна',
      action: 'получила достижение',
      accent: '«Министр финансов»',
      time: '2 ч назад',
      heat: 14,
      highlighted: true,
    ),
    _FriendActivityItem(
      initial: 'И',
      name: 'Иван',
      action: 'сэкономил',
      accent: '5 000 ₽',
      suffix: 'за месяц',
      time: '5 ч назад',
      heat: 8,
    ),
    _FriendActivityItem(
      initial: 'П',
      name: 'Пётр',
      action: 'отменил подписку',
      accent: 'Netflix',
      time: 'вчера',
      heat: 3,
    ),
    _FriendActivityItem(
      initial: 'М',
      name: 'Мария',
      action: 'открыла секретное достижение',
      accent: '«Шпион»',
      time: '2 дня назад',
      heat: 21,
      highlighted: true,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 1),
          child: Text(
            'Лента друзей',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: 19.5,
              height: 1.05,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.35,
            ),
          ),
        ),
        const SizedBox(height: 18),
        ...List.generate(_items.length, (index) {
          final item = _items[index];
          return _FriendActivityTile(
            item: item,
            showDivider: index != _items.length - 1,
          );
        }),
      ],
    );
  }
}

class _FriendActivityItem {
  const _FriendActivityItem({
    required this.initial,
    required this.name,
    required this.action,
    required this.accent,
    this.suffix,
    required this.time,
    required this.heat,
    this.highlighted = false,
  });

  final String initial;
  final String name;
  final String action;
  final String accent;
  final String? suffix;
  final String time;
  final int heat;
  final bool highlighted;
}

class _FriendActivityTile extends StatelessWidget {
  const _FriendActivityTile({required this.item, required this.showDivider});

  final _FriendActivityItem item;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        border: showDivider
            ? Border(
                bottom: BorderSide(
                  color: colorScheme.outline.withValues(alpha: 0.09),
                ),
              )
            : null,
      ),
      padding: const EdgeInsets.symmetric(vertical: 15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: Color(0xFFEAF0FF),
              shape: BoxShape.circle,
            ),
            child: Text(
              item.initial,
              style: const TextStyle(
                color: Color(0xFF3D6FEA),
                fontSize: 13.5,
                height: 1,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.08,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                RichText(
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  text: TextSpan(
                    style: TextStyle(
                      color: colorScheme.onSurface.withValues(alpha: 0.90),
                      fontSize: 14.8,
                      height: 1.25,
                      fontWeight: FontWeight.w500,
                      letterSpacing: -0.17,
                    ),
                    children: [
                      TextSpan(
                        text: '${item.name} ',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      TextSpan(text: '${item.action} '),
                      TextSpan(
                        text: item.accent,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      if (item.suffix != null) TextSpan(text: ' ${item.suffix}'),
                    ],
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  item.time,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colorScheme.onSurface.withValues(alpha: 0.45),
                    fontSize: 11.8,
                    height: 1,
                    fontWeight: FontWeight.w500,
                    letterSpacing: -0.05,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          _ActivityHeatBadge(count: item.heat, highlighted: item.highlighted),
        ],
      ),
    );
  }
}

class _ActivityHeatBadge extends StatelessWidget {
  const _ActivityHeatBadge({required this.count, required this.highlighted});

  final int count;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final color = highlighted ? const Color(0xFFFF5A2A) : colorScheme.onSurface.withValues(alpha: 0.45);

    return Container(
      width: highlighted ? 58 : 44,
      height: highlighted ? 58 : 34,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: highlighted ? const Color(0xFFFFE8E1) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.local_fire_department_rounded,
            color: color,
            size: highlighted ? 17 : 16,
          ),
          const SizedBox(width: 4),
          Text(
            count.toString(),
            style: TextStyle(
              color: color,
              fontSize: highlighted ? 13.2 : 12.8,
              height: 1,
              fontWeight: FontWeight.w500,
              letterSpacing: -0.05,
            ),
          ),
        ],
      ),
    );
  }
}

class _AchievementsGroupHeader extends StatelessWidget {
  const _AchievementsGroupHeader({required this.title, this.actionText});

  final String title;
  final String? actionText;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: 18,
              height: 1.1,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.35,
            ),
          ),
        ),
        if (actionText != null)
          actionText!.trim().endsWith('→')
              ? _ArrowActionText(
                  label: actionText!.replaceAll('→', '').trimRight(),
                  color: colorScheme.primary,
                  labelFontSize: 10.5,
                  arrowFontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.12,
                )
              : Text(
                  actionText!,
                  style: TextStyle(
                    color: colorScheme.primary,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.12,
                  ),
                ),
      ],
    );
  }
}

class _AchievementListCard extends StatelessWidget {
  const _AchievementListCard({required this.item});

  final _AchievementViewItem item;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final locked = item.isLocked || item.isSecret;
    final iconColor = item.isSecret ? const Color(0xFF8C9198) : item.color;

    return AppCard(
      borderRadius: 24,
      shadowBlurRadius: 14,
      shadowOffset: const Offset(0, 7),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: locked
                    ? [
                        iconColor.withValues(alpha: 0.42),
                        iconColor.withValues(alpha: 0.24),
                      ]
                    : [
                        iconColor,
                        Color.lerp(iconColor, Colors.black, 0.16)!,
                      ],
              ),
              borderRadius: BorderRadius.circular(19),
            ),
            child: Icon(
              item.isSecret ? Icons.question_mark_rounded : item.icon,
              color: Colors.white,
              size: 25,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.isSecret ? 'Секретное достижение' : item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: colorScheme.onSurface.withValues(alpha: locked ? 0.52 : 1),
                          fontSize: 16.2,
                          height: 1.05,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.28,
                        ),
                      ),
                    ),
                    _RarityBadge(text: item.rarity, color: _rarityColor(item.rarity)),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  item.isSecret ? item.hint ?? 'Скрытое условие. Следите за подсказками.' : item.subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colorScheme.onSurface.withValues(alpha: locked ? 0.38 : 0.58),
                    fontSize: 12.9,
                    height: 1.22,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          minHeight: 6,
                          value: item.progress.clamp(0.0, 1.0),
                          backgroundColor: colorScheme.onSurface.withValues(alpha: 0.07),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            item.isReceived ? const Color(0xFF20B26B) : iconColor,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      item.isReceived ? 'Получено' : '+${item.points}',
                      style: TextStyle(
                        color: item.isReceived ? const Color(0xFF20B26B) : colorScheme.onSurface.withValues(alpha: 0.66),
                        fontSize: 12.6,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.1,
                      ),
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

class _RarityBadge extends StatelessWidget {
  const _RarityBadge({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 11.2,
          height: 1,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.08,
        ),
      ),
    );
  }
}

class _CurrentChallengeSection extends StatelessWidget {
  const _CurrentChallengeSection({required this.app});

  final AppController app;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _MonthlyChallengeHero(app: app),
        const SizedBox(height: 5),
        _ChallengeTaskCard(
          icon: Icons.spa_rounded,
          title: 'Детокс подписок',
          subtitle: 'Найдите 2 сервиса без платежей за последние 30 дней.',
          progress: app.activeSubscriptions.isEmpty ? 0.12 : 0.55,
          reward: '+180 баллов',
          color: const Color(0xFF20B26B),
        ),
        const SizedBox(height: 10),
        _ChallengeTaskCard(
          icon: Icons.account_balance_wallet_rounded,
          title: 'Бюджет под контролем',
          subtitle: 'Удержите месячные расходы на подписки ниже выбранного лимита.',
          progress: app.monthlyCost <= 1500 ? 0.80 : 0.42,
          reward: '+220 баллов',
          color: const Color(0xFFFF8A3D),
        ),
        const SizedBox(height: 10),
        _ChallengeTaskCard(
          icon: Icons.calendar_month_rounded,
          title: 'Регулярность',
          subtitle: 'Проверяйте подписки каждую неделю до конца месяца.',
          progress: 0.64,
          reward: '+120 баллов',
          color: const Color(0xFF7C5CFF),
        ),
      ],
    );
  }
}

class _ChallengeTaskCard extends StatelessWidget {
  const _ChallengeTaskCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.progress,
    required this.reward,
    required this.color,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final double progress;
  final String reward;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AppCard(
      borderRadius: 24,
      shadowBlurRadius: 14,
      shadowOffset: const Offset(0, 7),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(17),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: colorScheme.onSurface,
                          fontSize: 15.8,
                          height: 1.05,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.25,
                        ),
                      ),
                    ),
                    Text(
                      reward,
                      style: TextStyle(
                        color: color,
                        fontSize: 12.3,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colorScheme.onSurface.withValues(alpha: 0.54),
                    fontSize: 12.8,
                    height: 1.22,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 9),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    minHeight: 6,
                    value: progress,
                    backgroundColor: colorScheme.onSurface.withValues(alpha: 0.07),
                    valueColor: AlwaysStoppedAnimation<Color>(color),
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

class _LeaderboardSection extends StatelessWidget {
  const _LeaderboardSection({
    required this.selectedIndex,
    required this.onChanged,
    required this.stats,
  });

  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final _ProfileStats stats;

  static const _filters = ['Баллы', 'Экономия', 'Отмены', 'Категории'];

  @override
  Widget build(BuildContext context) {
    final leaders = _leaderboardItems(stats);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppCard(
          borderRadius: 26,
          shadowBlurRadius: 16,
          shadowOffset: const Offset(0, 8),
          padding: const EdgeInsets.fromLTRB(15, 15, 15, 15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _AchievementsGroupHeader(title: 'Среди друзей', actionText: 'Пригласить'),
              const SizedBox(height: 13),
              SizedBox(
                height: 38,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _filters.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 5),
                  itemBuilder: (context, index) {
                    return _AchievementsChip(
                      text: _filters[index],
                      selected: selectedIndex == index,
                      selectedColor: const Color(0xFF20B26B),
                      onTap: () => onChanged(index),
                      compact: true,
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              ...leaders.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 9),
                  child: _LeaderboardTile(item: item),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 5),
        _FriendFeedCard(),
      ],
    );
  }
}

class _LeaderboardTile extends StatelessWidget {
  const _LeaderboardTile({required this.item});

  final _LeaderboardItem item;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: colorScheme.onSurface.withValues(alpha: item.isMe ? 0.055 : 0.032),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: item.isMe
              ? colorScheme.primary.withValues(alpha: 0.28)
              : colorScheme.onSurface.withValues(alpha: 0.04),
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 25,
            child: Text(
              '#${item.place}',
              style: TextStyle(
                color: item.place == 1 ? const Color(0xFFFFB84D) : colorScheme.onSurface.withValues(alpha: 0.52),
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          CircleAvatar(
            radius: 18,
            backgroundColor: item.color,
            child: Text(
              item.initials,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              item.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: colorScheme.onSurface,
                fontSize: 14.4,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.18,
              ),
            ),
          ),
          Text(
            item.value,
            style: TextStyle(
              color: item.isMe ? colorScheme.primary : colorScheme.onSurface.withValues(alpha: 0.62),
              fontSize: 13.2,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _FriendFeedCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AppCard(
      borderRadius: 24,
      shadowBlurRadius: 14,
      shadowOffset: const Offset(0, 7),
      padding: const EdgeInsets.fromLTRB(15, 15, 15, 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _AchievementsGroupHeader(title: 'Лента друзей'),
          const SizedBox(height: 12),
          _FeedLine(icon: Icons.savings_rounded, text: 'Мария получила “Экономный профи”', color: const Color(0xFF20B26B)),
          const SizedBox(height: 10),
          _FeedLine(icon: Icons.cancel_rounded, text: 'Иван отменил неактивную подписку', color: const Color(0xFFFF8A3D)),
          const SizedBox(height: 10),
          _FeedLine(icon: Icons.workspace_premium_rounded, text: 'Ольга открыла секретное достижение', color: const Color(0xFF7C5CFF)),
          const SizedBox(height: 2),
          Text(
            'Обновляется в реальном времени после событий друзей.',
            style: TextStyle(
              color: colorScheme.onSurface.withValues(alpha: 0.42),
              fontSize: 12.2,
              height: 1.2,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _FeedLine extends StatelessWidget {
  const _FeedLine({required this.icon, required this.text, required this.color});

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 17),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: colorScheme.onSurface.withValues(alpha: 0.72),
              fontSize: 13.3,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _SecretsSection extends StatelessWidget {
  const _SecretsSection({required this.items});

  final List<_AchievementViewItem> items;

  @override
  Widget build(BuildContext context) {
    final secrets = items.isEmpty
        ? _extraAchievementCatalog(AppStateScope.of(context)).where((item) => item.isSecret).toList()
        : items;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppCard(
          borderRadius: 26,
          shadowBlurRadius: 16,
          shadowOffset: const Offset(0, 8),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 15),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: const Color(0xFF7C5CFF).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(17),
                ),
                child: const Icon(Icons.lock_rounded, color: Color(0xFF7C5CFF)),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Секретные достижения скрыты до выполнения условия. Показываем только тени, прогресс и мягкие намёки.',
                  style: TextStyle(fontSize: 13.4, height: 1.25, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 5),
        ...secrets.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _AchievementListCard(item: item),
          ),
        ),
      ],
    );
  }
}

class _RewardsPreviewSection extends StatelessWidget {
  const _RewardsPreviewSection({required this.stats, required this.app});

  final _ProfileStats stats;
  final AppController app;

  @override
  Widget build(BuildContext context) {
    final rewards = _rewardPreviewItems();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppCard(
          borderRadius: 26,
          shadowBlurRadius: 16,
          shadowOffset: const Offset(0, 8),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _AchievementsGroupHeader(title: 'Магазин наград'),
              const SizedBox(height: 6),
              Text(
                'Баланс: ${_formatProfileNumber(stats.points)}',
                style: const TextStyle(
                  fontSize: 26,
                  height: 1.05,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.55,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Тратьте заработанные баллы на скидки, премиум-функции и эксклюзивные награды.',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.55),
                  fontSize: 13.2,
                  height: 1.25,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 5),
        ...rewards.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _RewardPreviewTile(item: item, availablePoints: stats.points),
          ),
        ),
      ],
    );
  }
}

class _RewardPreviewTile extends StatelessWidget {
  const _RewardPreviewTile({required this.item, required this.availablePoints});

  final _RewardPreviewItem item;
  final int availablePoints;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final canBuy = availablePoints >= item.price;

    return AppCard(
      borderRadius: 24,
      shadowBlurRadius: 14,
      shadowOffset: const Offset(0, 7),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: item.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(17),
            ),
            child: Icon(item.icon, color: item.color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colorScheme.onSurface,
                    fontSize: 15.5,
                    height: 1.05,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.25,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  item.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colorScheme.onSurface.withValues(alpha: 0.52),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
            decoration: BoxDecoration(
              color: canBuy ? const Color(0xFF20B26B) : colorScheme.onSurface.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              '${item.price}',
              style: TextStyle(
                color: canBuy ? Colors.white : colorScheme.onSurface.withValues(alpha: 0.45),
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AchievementsPillButton extends StatelessWidget {
  const _AchievementsPillButton({
    required this.text,
    required this.icon,
    required this.onTap,
  });

  final String text;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: colorScheme.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: colorScheme.primary.withValues(alpha: 0.18)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: colorScheme.primary, size: 17),
              const SizedBox(width: 6),
              Text(
                text,
                style: TextStyle(
                  color: colorScheme.primary,
                  fontSize: 13.2,
                  height: 1,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ServiceBadgeItem {
  const _ServiceBadgeItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.unlocked,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final bool unlocked;
}

class _LeaderboardItem {
  const _LeaderboardItem({
    required this.place,
    required this.name,
    required this.initials,
    required this.value,
    required this.color,
    this.isMe = false,
  });

  final int place;
  final String name;
  final String initials;
  final String value;
  final Color color;
  final bool isMe;
}

class _RewardPreviewItem {
  const _RewardPreviewItem({
    required this.title,
    required this.subtitle,
    required this.price,
    required this.icon,
    required this.color,
  });

  final String title;
  final String subtitle;
  final int price;
  final IconData icon;
  final Color color;
}

List<_AchievementViewItem> _extraAchievementCatalog(AppController app) {
  final cancelled = app.archivedSubscriptions.length;
  final active = app.activeSubscriptions.length;
  final monthlyCost = app.monthlyCost;
  final transactions = app.sortedTransactions.length;
  final friends = _profileFriendsCount(app);
  final rewards = app.purchasedRewards.length;

  return [
    _achievementView('cancel_1', 'Первая отмена', 'Отмените первую ненужную подписку.', 'Отмены', 'Обычное', 80, cancelled >= 1, cancelled >= 1 ? 1 : 0.45, Icons.cancel_schedule_send_rounded, const Color(0xFFFF8A3D)),
    _achievementView('cancel_3', 'Чистый список', 'Отмените 3 подписки за месяц.', 'Отмены', 'Редкое', 160, cancelled >= 3, (cancelled / 3).clamp(0.0, 1.0), Icons.cleaning_services_rounded, const Color(0xFF20B26B)),
    _achievementView('cancel_7', 'Детокс мастер', 'Уберите 7 лишних сервисов.', 'Отмены', 'Эпичное', 320, cancelled >= 7, (cancelled / 7).clamp(0.0, 1.0), Icons.auto_delete_rounded, const Color(0xFF7C5CFF)),
    _achievementView('save_500', 'Экономия 500', 'Сэкономьте первые 500 ₽.', 'Экономия', 'Обычное', 90, monthlyCost <= 2500 && active > 0, monthlyCost <= 2500 && active > 0 ? 1 : 0.38, Icons.savings_rounded, const Color(0xFF20B26B)),
    _achievementView('save_2000', 'Экономия 2 000', 'Оптимизируйте бюджет подписок.', 'Экономия', 'Редкое', 180, cancelled >= 2, (cancelled / 2).clamp(0.0, 1.0), Icons.account_balance_wallet_rounded, const Color(0xFF13B8A6)),
    _achievementView('budget_guard', 'Хранитель бюджета', 'Держите расходы ниже 1 500 ₽.', 'Экономия', 'Редкое', 200, monthlyCost > 0 && monthlyCost <= 1500, monthlyCost > 0 && monthlyCost <= 1500 ? 1 : 0.54, Icons.shield_rounded, const Color(0xFF2F6BDB)),
    _achievementView('regular_1', 'Первая проверка', 'Проверьте календарь платежей.', 'Регулярность', 'Обычное', 70, transactions > 0, transactions > 0 ? 1 : 0.35, Icons.event_available_rounded, const Color(0xFF7C5CFF)),
    _achievementView('regular_4', '4 недели контроля', 'Возвращайтесь к подпискам 4 недели подряд.', 'Регулярность', 'Редкое', 180, transactions >= 4, (transactions / 4).clamp(0.0, 1.0), Icons.calendar_month_rounded, const Color(0xFF6366F1)),
    _achievementView('regular_12', 'Ритм эксперта', 'Сохраняйте активность 12 недель.', 'Регулярность', 'Эпичное', 360, transactions >= 12, (transactions / 12).clamp(0.0, 1.0), Icons.timeline_rounded, const Color(0xFF8B5CF6)),
    _achievementView('friend_3', 'Команда', 'Добавьте 3 друзей.', 'Социальные', 'Обычное', 100, friends >= 3, (friends / 3).clamp(0.0, 1.0), Icons.group_add_rounded, const Color(0xFF2F6BDB)),
    _achievementView('friend_10', 'Комьюнити', 'Соберите 10 друзей.', 'Социальные', 'Редкое', 220, friends >= 10, (friends / 10).clamp(0.0, 1.0), Icons.diversity_3_rounded, const Color(0xFF0EA5B8)),
    _achievementView('referral_1', 'Первый реферал', 'Пригласите первого пользователя.', 'Социальные', 'Обычное', 120, friends >= 1, friends >= 1 ? 1 : 0.25, Icons.person_add_alt_1_rounded, const Color(0xFF20B26B)),
    _achievementView('reward_1', 'Первая покупка', 'Купите награду в магазине.', 'Основные', 'Редкое', 180, rewards >= 1, rewards >= 1 ? 1 : 0.40, Icons.card_giftcard_rounded, const Color(0xFFEC4899)),
    _achievementView('reward_5', 'Коллекционер наград', 'Купите 5 наград.', 'Основные', 'Эпичное', 420, rewards >= 5, (rewards / 5).clamp(0.0, 1.0), Icons.redeem_rounded, const Color(0xFFEBA0BF)),
    _achievementView('netflix_badge', 'Netflix watcher', 'Добавьте активную подписку Netflix.', 'Сервисы', 'Редкое', 160, _hasActiveService(app, 'netflix'), _hasActiveService(app, 'netflix') ? 1 : 0.20, Icons.movie_creation_rounded, const Color(0xFFE14536)),
    _achievementView('spotify_badge', 'Spotify vibe', 'Добавьте активную подписку Spotify.', 'Сервисы', 'Редкое', 160, _hasActiveService(app, 'spotify'), _hasActiveService(app, 'spotify') ? 1 : 0.20, Icons.music_note_rounded, const Color(0xFF16A34A)),
    _achievementView('youtube_badge', 'YouTube Pro', 'Добавьте YouTube Premium.', 'Сервисы', 'Обычное', 100, _hasActiveService(app, 'youtube'), _hasActiveService(app, 'youtube') ? 1 : 0.18, Icons.smart_display_rounded, const Color(0xFFFF3434)),
    _achievementView('kinopoisk_badge', 'Кинопоиск', 'Добавьте Кинопоиск или Яндекс Плюс.', 'Сервисы', 'Обычное', 100, _hasActiveService(app, 'кинопоиск') || _hasActiveService(app, 'yandex'), _hasActiveService(app, 'кинопоиск') || _hasActiveService(app, 'yandex') ? 1 : 0.18, Icons.play_circle_rounded, const Color(0xFFFFB84D)),
    _achievementView('secret_night', 'Ночной ревизор', 'Проверьте подписки поздним вечером.', 'Секретные', 'Секретное', 250, false, 0.30, Icons.nightlight_round, const Color(0xFF8C9198), isSecret: true, hint: 'Подсказка: иногда полезно заглянуть сюда после заката.'),
    _achievementView('secret_zero', 'Нулевой шум', 'Отключите всё лишнее.', 'Секретные', 'Секретное', 300, false, 0.18, Icons.blur_off_rounded, const Color(0xFF8C9198), isSecret: true, hint: 'Подсказка: тишина начинается с отмен.'),
    _achievementView('secret_gold', 'Золотой баланс', 'Соберите редкую комбинацию экономии и активности.', 'Секретные', 'Секретное', 500, false, 0.12, Icons.diamond_rounded, const Color(0xFF8C9198), isSecret: true, hint: 'Подсказка: золото любит стабильность.'),
  ];
}

_AchievementViewItem _achievementView(
  String id,
  String title,
  String subtitle,
  String category,
  String rarity,
  int points,
  bool received,
  double progress,
  IconData icon,
  Color color, {
  bool isSecret = false,
  String? hint,
}) {
  return _AchievementViewItem(
    id: id,
    title: title,
    subtitle: subtitle,
    category: category,
    rarity: rarity,
    points: points,
    progress: received ? 1 : progress,
    icon: icon,
    color: color,
    isReceived: received,
    isLocked: !received && !isSecret,
    isSecret: isSecret && !received,
    hint: hint,
  );
}

List<_ServiceBadgeItem> _serviceBadgeItems(AppController app) {
  return [
    _ServiceBadgeItem(
      title: 'Король Netflix',
      subtitle: 'Netflix',
      icon: Icons.movie_creation_rounded,
      color: const Color(0xFF8B5CF6),
      unlocked: _hasActiveService(app, 'netflix'),
    ),
    _ServiceBadgeItem(
      title: 'Меломания',
      subtitle: '3 муз. сервиса',
      icon: Icons.music_note_rounded,
      color: const Color(0xFF2F68E7),
      unlocked: _hasActiveService(app, 'spotify'),
    ),
    _ServiceBadgeItem(
      title: 'Фитнес-гуру',
      subtitle: 'Онлайн-фитнес',
      icon: Icons.fitness_center_rounded,
      color: const Color(0xFF7EA0F5),
      unlocked: _hasActiveService(app, 'fitness') || _hasActiveService(app, 'фитнес'),
    ),
    _ServiceBadgeItem(
      title: 'Облачный господин',
      subtitle: '2 облака',
      icon: Icons.cloud_rounded,
      color: const Color(0xFF9B7AF6),
      unlocked: _hasActiveService(app, 'cloud') || _hasActiveService(app, 'облако'),
    ),
    _ServiceBadgeItem(
      title: 'Шопоголик',
      subtitle: '3 маркетплейса',
      icon: Icons.shopping_bag_rounded,
      color: const Color(0xFF2F9B50),
      unlocked: _hasActiveService(app, 'market') || _hasActiveService(app, 'маркет'),
    ),
  ];
}

List<_LeaderboardItem> _leaderboardItems(_ProfileStats stats) {
  return [
    const _LeaderboardItem(place: 1, name: 'Мария Соколова', initials: 'МС', value: '1 870', color: Color(0xFFD8327F)),
    _LeaderboardItem(place: 2, name: 'Вы', initials: 'Я', value: _formatProfileNumber(stats.points), color: const Color(0xFFFF8A3D), isMe: true),
    const _LeaderboardItem(place: 3, name: 'Иван Петров', initials: 'ИП', value: '980', color: Color(0xFF2F68E7)),
    const _LeaderboardItem(place: 4, name: 'Ольга Васильева', initials: 'ОВ', value: '740', color: Color(0xFF7C3FEB)),
  ];
}

List<_RewardPreviewItem> _rewardPreviewItems() {
  return const [
    _RewardPreviewItem(title: 'Скидка 5%', subtitle: 'На следующую оплату подписки', price: 100, icon: Icons.percent_rounded, color: Color(0xFF20B26B)),
    _RewardPreviewItem(title: 'Тема оформления', subtitle: 'Эксклюзивная тема профиля', price: 200, icon: Icons.palette_rounded, color: Color(0xFF7C5CFF)),
    _RewardPreviewItem(title: 'Билет на розыгрыш', subtitle: 'Участие в ежемесячном призе', price: 50, icon: Icons.confirmation_number_rounded, color: Color(0xFFFF8A3D)),
  ];
}

String _achievementCategoryFor(_AchievementGridItem item) {
  final id = item.id.toLowerCase();
  final title = item.title.toLowerCase();

  if (item.isSecret || item.rarity == 'Секретное') return 'Секретные';
  if (id.contains('music') || id.contains('video') || id.contains('books') || id.contains('games') || title.contains('меломан') || title.contains('киноман')) return 'Сервисы';
  if (id.contains('saved') || title.contains('эконом')) return 'Экономия';
  if (id.contains('social') || id.contains('popular') || title.contains('социаль') || title.contains('популяр')) return 'Социальные';
  if (id.contains('challenge') || title.contains('цель')) return 'Регулярность';
  return 'Основные';
}

String _achievementSubtitleFor(_AchievementGridItem item, String category) {
  if (item.isSecret) return 'Скрытое условие с прогрессом и подсказкой.';
  if (category == 'Экономия') return 'Снижайте расходы и получайте баллы.';
  if (category == 'Сервисы') return 'Бейдж за активную подписку сервиса.';
  if (category == 'Социальные') return 'Друзья, подписчики и рефералы.';
  if (category == 'Регулярность') return 'Выполняйте месячные цели без пропусков.';
  return 'Фиксированное достижение каталога.';
}

int _achievementPointsFor(String rarity) {
  switch (rarity) {
    case 'Легендарное':
      return 700;
    case 'Эпичное':
      return 420;
    case 'Редкое':
      return 220;
    case 'Секретное':
      return 300;
    case 'Обычное':
    default:
      return 120;
  }
}

Color _rarityColor(String rarity) {
  switch (rarity) {
    case 'Легендарное':
      return const Color(0xFFFFB84D);
    case 'Эпичное':
      return const Color(0xFF7C5CFF);
    case 'Редкое':
      return const Color(0xFF2F6BDB);
    case 'Секретное':
      return const Color(0xFF8C9198);
    case 'Обычное':
    default:
      return const Color(0xFF20B26B);
  }
}

bool _hasActiveService(AppController app, String keyword) {
  return _hasSubscriptionMatch(app.activeSubscriptions, [keyword]);
}

int _daysUntilEndOfMonth(DateTime now) {
  final nextMonth = DateTime(now.year, now.month + 1, 1);
  return nextMonth.difference(DateTime(now.year, now.month, now.day)).inDays.clamp(0, 31);
}
