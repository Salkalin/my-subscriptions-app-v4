part of 'profile_screen.dart';

class _ProfileHeaderCard extends StatelessWidget {
  const _ProfileHeaderCard({required this.profileName});

  final String profileName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final accent = colorScheme.primary;
    final muted = colorScheme.onSurface.withValues(alpha: 0.56);
    final app = AppStateScope.of(context);
    final stats = _buildProfileStats(app);

    return AppCard(
      borderRadius: 28,
      shadowBlurRadius: 18,
      shadowOffset: const Offset(0, 8),
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _EditableInitialsAvatar(
                initials: _initials(profileName),
                size: 68,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _open(context, const _ProfileAccountSettingsScreen()),
                      child: Row(
                        children: [
                          Flexible(
                            child: Text(
                              profileName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: colorScheme.onSurface,
                                fontSize: 22,
                                height: 1.05,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.45,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            Icons.edit_rounded,
                            color: colorScheme.onSurface.withValues(alpha: 0.42),
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            AppStateScope.of(context).profileEmail?.trim().isNotEmpty == true
                                ? AppStateScope.of(context).profileEmail!.trim()
                                : 'a.kravtsov@mail.ru',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: muted,
                              fontSize: 15,
                              height: 1.1,
                              fontWeight: FontWeight.w400,
                              letterSpacing: -0.1,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.check_circle,
                          color: Color(0xFF1F9D55),
                          size: 16,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _ProfileBirthdayPill(
                      label: _profileBirthdayLabel(app),
                      onTap: () => _open(context, const _ProfileAccountSettingsScreen()),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Divider(
            height: 1,
            thickness: 1,
            color: colorScheme.onSurface.withValues(alpha: 0.10),
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stats.levelTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colorScheme.onSurface,
                        fontSize: 17.5,
                        height: 1.08,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.35,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'До «${stats.nextLevelTitle}» — ${stats.xpToNextLevel} XP',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: muted,
                        fontSize: 14,
                        height: 1.15,
                        fontWeight: FontWeight.w400,
                        letterSpacing: -0.1,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              InkWell(
                onTap: () => _open(context, const _PointsHistoryScreen()),
                borderRadius: BorderRadius.circular(14),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        _formatProfileNumber(stats.points),
                        style: TextStyle(
                          color: colorScheme.onSurface,
                          fontSize: 22.5,
                          height: 0.95,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.35,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'баллов',
                        style: TextStyle(
                          color: muted,
                          fontSize: 13,
                          height: 1,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: stats.levelProgress,
              minHeight: 7,
              valueColor: AlwaysStoppedAnimation<Color>(accent),
              backgroundColor: colorScheme.onSurface.withValues(alpha: 0.10),
            ),
          ),
          const SizedBox(height: 9),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _MutedLabel('Уровень ${stats.level}'),
              _MutedLabel('Уровень ${stats.nextLevel}'),
            ],
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: _HeaderRewardButton(
                  icon: Icons.card_giftcard_rounded,
                  label: 'Магазин наград',
                  onTap: () => _open(context, const _RewardsShopScreen()),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _HeaderInviteButton(
                  icon: Icons.share_rounded,
                  label: 'Пригласить',
                  onTap: () => _open(context, const _ReferralProgramScreen()),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _HeaderCounterCard(
                  icon: Icons.group_rounded,
                  value: _formatProfileNumber(stats.friendsCount),
                  label: 'друзей',
                  onTap: () => _open(context, const _FriendsScreen()),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _HeaderCounterCard(
                  icon: Icons.person_add_alt_1_rounded,
                  value: _formatProfileNumber(stats.followersCount),
                  label: 'подписчиков',
                  onTap: () => _open(context, const _FriendsScreen(initialTab: 1)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EditableInitialsAvatar extends StatelessWidget {
  const _EditableInitialsAvatar({required this.initials, required this.size});

  final String initials;
  final double size;

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final referral = _buildReferralProgramStats(app);
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      width: size + 8,
      height: size + 8,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            top: 0,
            child: _InitialsAvatar(initials: initials, size: size),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: colorScheme.onSurface,
                shape: BoxShape.circle,
                border: Border.all(color: colorScheme.surface, width: 3),
              ),
              child: Icon(
                Icons.photo_camera_rounded,
                color: colorScheme.surface,
                size: 15,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileBirthdayPill extends StatelessWidget {
  const _ProfileBirthdayPill({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final accent = colorScheme.primary;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(10, 6, 12, 7),
        decoration: BoxDecoration(
          color: colorScheme.onSurface.withValues(alpha: 0.035),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cake_rounded, color: accent, size: 18),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: colorScheme.onSurface.withValues(alpha: 0.64),
                  fontSize: 13.5,
                  height: 1.18,
                  fontWeight: FontWeight.w400,
                  letterSpacing: -0.1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderRewardButton extends StatelessWidget {
  const _HeaderRewardButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return FilledButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 16),
      label: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      style: FilledButton.styleFrom(
        backgroundColor: colorScheme.onSurface,
        foregroundColor: colorScheme.surface,
        minimumSize: const Size.fromHeight(44),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        textStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.15,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
      ),
    );
  }
}

class _HeaderInviteButton extends StatelessWidget {
  const _HeaderInviteButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final accent = colorScheme.primary;

    return FilledButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 16),
      label: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      style: FilledButton.styleFrom(
        backgroundColor: accent.withValues(alpha: 0.13),
        foregroundColor: accent,
        minimumSize: const Size.fromHeight(44),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        textStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.15,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
      ),
    );
  }
}

class _HeaderCounterCard extends StatelessWidget {
  const _HeaderCounterCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String value;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: colorScheme.onSurface.withValues(alpha: 0.035),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: colorScheme.onSurface.withValues(alpha: 0.62),
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: TextStyle(
                      color: colorScheme.onSurface,
                      fontSize: 19,
                      height: 1.0,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.35,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: colorScheme.onSurface.withValues(alpha: 0.56),
                      fontSize: 12.5,
                      height: 1.0,
                      fontWeight: FontWeight.w400,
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

class _PrivacyCard extends StatelessWidget {
  const _PrivacyCard();

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final settings = app.settings;
    final colorScheme = Theme.of(context).colorScheme;
    final privacyAvailable = app.canEditProfilePrivacy;

    return AppCard(
      borderRadius: 28,
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Приватность',
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: 17.5,
              height: 1.08,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.35,
            ),
          ),
          if (!privacyAvailable) ...[
            const SizedBox(height: 10),
            Text(
              'Редактирование приватности доступно на тарифах PRO, Premium и Business.',
              style: TextStyle(
                color: colorScheme.onSurface.withValues(alpha: 0.52),
                fontSize: 13.5,
                height: 1.2,
                fontWeight: FontWeight.w400,
                letterSpacing: -0.08,
              ),
            ),
          ],
          const SizedBox(height: 18),
          _PrivacySegment(
            title: 'Кто видит мои подписки',
            value: settings.profileSubscriptionsVisibility,
            onChanged: (value) => privacyAvailable
                ? _updatePrivacySettings(
                    context,
                    settings.copyWith(profileSubscriptionsVisibility: value),
                  )
                : _showPrivacyTariffMessage(context),
          ),
          const SizedBox(height: 16),
          _PrivacySegment(
            title: 'Кто видит мои достижения',
            value: settings.profileAchievementsVisibility,
            onChanged: (value) => privacyAvailable
                ? _updatePrivacySettings(
                    context,
                    settings.copyWith(profileAchievementsVisibility: value),
                  )
                : _showPrivacyTariffMessage(context),
          ),
          const SizedBox(height: 18),
          _PrivacyDivider(color: colorScheme.onSurface.withValues(alpha: 0.10)),
          _PrivacySegment(
            title: 'Кто видит мои баллы',
            value: settings.profilePointsVisibility,
            onChanged: (value) => privacyAvailable
                ? _updatePrivacySettings(
                    context,
                    settings.copyWith(profilePointsVisibility: value),
                  )
                : _showPrivacyTariffMessage(context),
          ),
          const SizedBox(height: 16),
          _PrivacySegment(
            title: 'Кто видит прогресс челленджа',
            value: settings.profileChallengeVisibility,
            onChanged: (value) => privacyAvailable
                ? _updatePrivacySettings(
                    context,
                    settings.copyWith(profileChallengeVisibility: value),
                  )
                : _showPrivacyTariffMessage(context),
          ),
        ],
      ),
    );
  }

  Future<void> _updatePrivacySettings(
    BuildContext context,
    UserSettings settings,
  ) async {
    await AppStateScope.of(context, listen: false).updateSettings(settings);
  }

  void _showPrivacyTariffMessage(BuildContext context) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        const SnackBar(
          content: Text('Приватность редактируется на тарифах PRO, Premium и Business.'),
        ),
      );
  }
}

class _AchievementsPreviewCard extends StatelessWidget {
  const _AchievementsPreviewCard();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final app = AppStateScope.of(context);
    final achievements = _buildProfilePreviewAchievements(app);

    return AppCard(
      borderRadius: 24,
      padding: const EdgeInsets.fromLTRB(16, 16, 0, 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Достижения',
                    style: TextStyle(
                      color: colorScheme.onSurface,
                      fontSize: 17.5,
                      height: 1.08,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.35,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => _open(context, const _AchievementsScreen()),
                  style: TextButton.styleFrom(
                    foregroundColor: colorScheme.primary,
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(36, 28),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    textStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.1,
                    ),
                  ),
                  child: const Text('Все'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 94,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(right: 16),
              itemCount: achievements.length,
              separatorBuilder: (_, __) => const SizedBox(width: 13),
              itemBuilder: (context, index) {
                final item = achievements[index];
                return _AchievementPreviewBadge(
                  achievement: item,
                  color: _achievementPreviewColors[index % _achievementPreviewColors.length],
                  icon: _achievementPreviewIcons[index % _achievementPreviewIcons.length],
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: InkWell(
              onTap: () => _open(context, const _ChallengeScreen()),
              borderRadius: BorderRadius.circular(18),
              child: const _ChallengePreviewCard(),
            ),
          ),
        ],
      ),
    );
  }
}


class _AchievementPreviewBadge extends StatelessWidget {
  const _AchievementPreviewBadge({
    required this.achievement,
    required this.color,
    required this.icon,
  });

  final _Achievement achievement;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      width: 76,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  color.withValues(alpha: 0.98),
                  Color.lerp(color, Colors.black, 0.12)!,
                ],
              ),
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            achievement.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colorScheme.onSurface.withValues(alpha: 0.68),
              fontSize: 12.5,
              height: 1.05,
              fontWeight: FontWeight.w400,
              letterSpacing: -0.15,
            ),
          ),
        ],
      ),
    );
  }
}

class _ChallengePreviewCard extends StatelessWidget {
  const _ChallengePreviewCard();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final challenge = _buildProfileChallengeState(AppStateScope.of(context));
    final accent = colorScheme.primary;
    const dark = Color(0xFF171511);

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      decoration: BoxDecoration(
        color: dark,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.local_fire_department_rounded,
                color: accent.withValues(alpha: 0.78),
                size: 15,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Активный челлендж · ${challenge.headerLabel}'.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: accent.withValues(alpha: 0.78),
                    fontSize: 12,
                    height: 1.1,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.9,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Text(
            challenge.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white,
              fontSize: 16.5,
              height: 1.1,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: challenge.progress,
              minHeight: 6,
              backgroundColor: Colors.white.withValues(alpha: 0.16),
              valueColor: AlwaysStoppedAnimation<Color>(accent),
            ),
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              Expanded(
                child: Text(
                  challenge.progressText,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.58),
                    fontSize: 13,
                    height: 1,
                    fontWeight: FontWeight.w400,
                    letterSpacing: -0.1,
                  ),
                ),
              ),
              Text(
                '${challenge.progressPercent}%',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.58),
                  fontSize: 13,
                  height: 1,
                  fontWeight: FontWeight.w400,
                  letterSpacing: -0.1,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FriendsPreviewCard extends StatelessWidget {
  const _FriendsPreviewCard();

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final app = AppStateScope.of(context);
    final friends = _friendsForTab(app, 0)
        .take(5)
        .map((friend) => friend.toFriend())
        .toList(growable: false);
    final friendsCount = _profileFriendsCount(app);

    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 15, 16, 16),
      borderRadius: 22,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Друзья',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 17.5,
                    height: 1.08,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.35,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => _open(context, const _FriendsScreen()),
                style: TextButton.styleFrom(
                  foregroundColor: accent,
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(46, 28),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  textStyle: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.1,
                  ),
                ),
                child: Text('Все $friendsCount'),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              for (var index = 0; index < friends.length; index++) ...[
                Expanded(
                  child: _FriendPreviewItem(
                    friend: friends[index],
                    color: _friendPreviewColors[index % _friendPreviewColors.length],
                  ),
                ),
                if (index != friends.length - 1) const SizedBox(width: 10),
              ],
            ],
          ),
        ],
      ),
    );
  }
}


class _FriendPreviewItem extends StatelessWidget {
  const _FriendPreviewItem({required this.friend, required this.color});

  final _Friend friend;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: () => _open(context, _FriendProfileScreen(friend: friend)),
      borderRadius: BorderRadius.circular(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 54,
            height: 54,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  color.withValues(alpha: 0.98),
                  Color.lerp(color, Colors.black, 0.13)!,
                ],
              ),
            ),
            child: Text(
              friend.initials,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                height: 1,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.45,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            friend.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colorScheme.onSurface.withValues(alpha: 0.68),
              fontSize: 12.5,
              height: 1.05,
              fontWeight: FontWeight.w400,
              letterSpacing: -0.15,
            ),
          ),
        ],
      ),
    );
  }
}

class _FriendsPreviewActionButton extends StatelessWidget {
  const _FriendsPreviewActionButton({
    required this.icon,
    required this.label,
    required this.foregroundColor,
    required this.backgroundColor,
    required this.borderColor,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color foregroundColor;
  final Color backgroundColor;
  final Color borderColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: foregroundColor, size: 18),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: foregroundColor,
                  fontSize: 14.5,
                  height: 1,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.18,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GiftSubscriptionPreviewCard extends StatelessWidget {
  const _GiftSubscriptionPreviewCard();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 15, 16, 16),
      borderRadius: 22,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Подарить подписку',
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: 17.5,
              height: 1.08,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.35,
            ),
          ),
          const SizedBox(height: 11),
          RichText(
            text: TextSpan(
              style: TextStyle(
                color: colorScheme.onSurface.withValues(alpha: 0.66),
                fontSize: 14.5,
                height: 1.32,
                fontWeight: FontWeight.w400,
                letterSpacing: -0.15,
              ),
              children: [
                const TextSpan(
                  text: 'Подарите нашу подписку другу — отличный способ поздравить и заработать ',
                ),
                TextSpan(
                  text: '+50 баллов',
                  style: TextStyle(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _GiftServicePreviewItem(
                  label: 'Pro',
                  icon: Icons.rocket_launch_rounded,
                  backgroundColor: Color(0xFFFB923C),
                  endColor: Color(0xFFF97316),
                  foregroundColor: Colors.white,
                ),
              ),
              Expanded(
                child: _GiftServicePreviewItem(
                  label: 'Premium',
                  icon: Icons.workspace_premium_rounded,
                  backgroundColor: Color(0xFF7C3AED),
                  endColor: Color(0xFF5B21B6),
                  foregroundColor: Colors.white,
                ),
              ),
              Expanded(
                child: _GiftServicePreviewItem(
                  label: 'Author',
                  icon: Icons.auto_awesome_rounded,
                  backgroundColor: Color(0xFF0EA5A4),
                  endColor: Color(0xFF0F766E),
                  foregroundColor: Colors.white,
                ),
              ),
              Expanded(
                child: _GiftServicePreviewItem(
                  label: 'Открыть',
                  icon: Icons.more_horiz_rounded,
                  backgroundColor: Color(0xFFF6F3EE),
                  foregroundColor: Color(0xFF6B6760),
                  onTap: () => _open(context, const _GiftSubscriptionScreen()),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          _GiftPreviewButton(
            onTap: () => _open(context, const _GiftSubscriptionScreen()),
          ),
        ],
      ),
    );
  }
}

class _GiftServicePreviewItem extends StatelessWidget {
  const _GiftServicePreviewItem({
    required this.label,
    required this.icon,
    required this.backgroundColor,
    required this.foregroundColor,
    this.endColor,
    this.onTap,
  });

  final String label;
  final IconData icon;
  final Color backgroundColor;
  final Color foregroundColor;
  final Color? endColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 50,
          height: 50,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: endColor == null ? backgroundColor : null,
            gradient: endColor == null
                ? null
                : LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [backgroundColor, endColor!],
                  ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(icon, color: foregroundColor, size: 23),
        ),
        const SizedBox(height: 7),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.66),
            fontSize: 12.5,
            height: 1,
            fontWeight: FontWeight.w400,
            letterSpacing: -0.12,
          ),
        ),
      ],
    );

    if (onTap == null) {
      return content;
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: content,
      ),
    );
  }
}

class _GiftPreviewButton extends StatelessWidget {
  const _GiftPreviewButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(17),
      child: Container(
        height: 46,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFF14120F),
          borderRadius: BorderRadius.circular(17),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.card_giftcard_rounded, color: Colors.white, size: 18),
            SizedBox(width: 10),
            Text(
              'Подарить подписку',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14.5,
                height: 1,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}


class _ProfileSubscriptionPostsPreviewCard extends StatelessWidget {
  const _ProfileSubscriptionPostsPreviewCard();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final muted = colorScheme.onSurface.withValues(alpha: 0.58);

    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 15, 16, 6),
      borderRadius: 22,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Мнения о подписках',
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: 17.5,
              height: 1.08,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.35,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'Посты пользователей о сервисах и личном опыте',
            style: TextStyle(
              color: muted,
              fontSize: 13.5,
              height: 1.22,
              fontWeight: FontWeight.w500,
              letterSpacing: -0.12,
            ),
          ),
          const SizedBox(height: 12),
          const _ProfileSubscriptionPostItem(
            initials: 'МС',
            author: 'Мария Соколова',
            service: 'Netflix',
            text: 'Оставила только общий тариф. Для семьи оказалось выгоднее, чем платить за несколько отдельных подписок.',
            likes: 24,
            comments: 6,
          ),
          const _ProfileSubscriptionPostItem(
            initials: 'ИП',
            author: 'Иван Петров',
            service: 'Spotify Premium',
            text: 'Перешёл на Family и заметно снизил расходы. Теперь эта подписка реально окупается.',
            likes: 18,
            comments: 3,
          ),
          const _ProfileSubscriptionPostItem(
            initials: 'АК',
            author: 'Анна К.',
            service: 'ChatGPT',
            text: 'Использую почти каждый день для работы, поэтому годовой тариф выглядит самым разумным вариантом.',
            likes: 31,
            comments: 9,
            showDivider: false,
          ),
        ],
      ),
    );
  }
}

class _ProfileSubscriptionPostItem extends StatelessWidget {
  const _ProfileSubscriptionPostItem({
    required this.initials,
    required this.author,
    required this.service,
    required this.text,
    required this.likes,
    required this.comments,
    this.showDivider = true,
  });

  final String initials;
  final String author;
  final String service;
  final String text;
  final int likes;
  final int comments;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final muted = colorScheme.onSurface.withValues(alpha: 0.56);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colorScheme.primary.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  initials,
                  style: TextStyle(
                    color: colorScheme.primary,
                    fontSize: 14,
                    height: 1,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            author,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: colorScheme.onSurface,
                              fontSize: 14.5,
                              height: 1.05,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.2,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: colorScheme.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            service,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: colorScheme.primary,
                              fontSize: 11.5,
                              height: 1,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.08,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 7),
                    Text(
                      text,
                      style: TextStyle(
                        color: colorScheme.onSurface.withValues(alpha: 0.72),
                        fontSize: 13.5,
                        height: 1.28,
                        fontWeight: FontWeight.w500,
                        letterSpacing: -0.1,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Icon(Icons.favorite_border_rounded, size: 17, color: muted),
                        const SizedBox(width: 5),
                        Text(
                          likes.toString(),
                          style: TextStyle(
                            color: muted,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Icon(Icons.mode_comment_outlined, size: 16, color: muted),
                        const SizedBox(width: 5),
                        Text(
                          comments.toString(),
                          style: TextStyle(
                            color: muted,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (showDivider)
          Divider(
            height: 1,
            thickness: 1,
            color: colorScheme.outlineVariant.withValues(alpha: 0.48),
          ),
      ],
    );
  }
}

class _ReferralPreviewCard extends StatelessWidget {
  const _ReferralPreviewCard();

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final referral = _buildReferralProgramStats(app);
    final colorScheme = Theme.of(context).colorScheme;
    final accent = colorScheme.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
          borderRadius: 22,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(
                Icons.redeem_rounded,
                color: accent,
                size: 42,
              ),
              const SizedBox(height: 14),
              Text(
                'Приглашайте друзей',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: colorScheme.onSurface,
                  fontSize: 19,
                  height: 1.08,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.35,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Получайте 100 баллов за каждого друга, который установит SubHub и оформит подписку',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: colorScheme.onSurface.withValues(alpha: 0.56),
                  fontSize: 13.5,
                  height: 1.28,
                  fontWeight: FontWeight.w400,
                  letterSpacing: -0.08,
                ),
              ),
              const SizedBox(height: 18),
              _ReferralPreviewCodeBox(
                code: referral.code,
                onTap: () => _copyReferralCode(context, referral.code),
              ),
              const SizedBox(height: 14),
              _ReferralPreviewShareButton(
                onTap: () => _copyReferralInvite(context, referral.inviteText),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AppCard(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
          borderRadius: 20,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Статистика',
                style: TextStyle(
                  color: colorScheme.onSurface.withValues(alpha: 0.56),
                  fontSize: 15.5,
                  height: 1,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(child: _ReferralPreviewStat(value: referral.invitedCount.toString(), label: 'приглашено')),
                  const SizedBox(width: 9),
                  Expanded(child: _ReferralPreviewStat(value: referral.paidCount.toString(), label: 'платящих')),
                  const SizedBox(width: 9),
                  Expanded(child: _ReferralPreviewStat(value: referral.bonusPoints.toString(), label: 'бонусов')),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ReferralPreviewShareButton extends StatelessWidget {
  const _ReferralPreviewShareButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFF14120F),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.share_rounded, color: Colors.white, size: 19),
            SizedBox(width: 10),
            Text(
              'Поделиться ссылкой',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14.5,
                height: 1,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReferralPreviewCodeBox extends StatelessWidget {
  const _ReferralPreviewCodeBox({
    required this.code,
    required this.onTap,
  });

  final String code;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 68,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: colorScheme.onSurface.withValues(alpha: 0.035),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ВАШ КОД',
                    style: TextStyle(
                      color: colorScheme.onSurface.withValues(alpha: 0.44),
                      fontSize: 11.5,
                      height: 1,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    code,
                    style: TextStyle(
                      color: colorScheme.onSurface,
                      fontSize: 19,
                      height: 1,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.25,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.copy_rounded,
              color: colorScheme.onSurface.withValues(alpha: 0.58),
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}

class _ReferralPreviewStat extends StatelessWidget {
  const _ReferralPreviewStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      height: 62,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colorScheme.onSurface.withValues(alpha: 0.045),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: 19,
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
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colorScheme.onSurface.withValues(alpha: 0.50),
              fontSize: 11.5,
              height: 1,
              fontWeight: FontWeight.w400,
              letterSpacing: -0.05,
            ),
          ),
        ],
      ),
    );
  }
}

