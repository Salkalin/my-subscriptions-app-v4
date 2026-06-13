part of 'profile_screen.dart';

class _FriendProfileScreen extends StatelessWidget {
  const _FriendProfileScreen({required this.friend});

  final _Friend friend;

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final effectiveFriend =
        _resolveProfileFriend(app, friend.toScreenFriend())?.toFriend() ?? friend;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            Row(
              children: [
                _RewardsBackButton(onTap: () => Navigator.of(context).maybePop()),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    effectiveFriend.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: colorScheme.onSurface,
                      fontSize: 22,
                      height: 1.08,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.45,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                _FriendProfileCircleButton(
                  icon: Icons.more_horiz_rounded,
                  onTap: () => _showFriendMenu(context, effectiveFriend),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _FriendProfileHeaderCard(friend: effectiveFriend),
            const SizedBox(height: 14),
            const _FriendProfileSubscriptionsCard(),
            const SizedBox(height: 14),
            _FriendProfileAchievementsCard(
              onOpenAll: () => _open(
                context,
                _AchievementsScreen(friendName: effectiveFriend.name),
              ),
            ),
            const SizedBox(height: 14),
            const _FriendProfileCommonFriendsCard(),
            const SizedBox(height: 14),
            const _FriendProfileSubscriptionOpinionsCard(),
          ],
        ),
      ),
    );
  }

  void _showFriendMenu(BuildContext context, _Friend friend) {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (friend.relation == _FriendRelation.request)
                  _MenuRow(
                    icon: Icons.close_rounded,
                    title: 'Отклонить заявку',
                    subtitle: 'Заявка исчезнет из списка',
                    onTap: () {
                      Navigator.pop(context);
                      _rejectProfileFriendRequest(context, friend.toScreenFriend());
                    },
                  )
                else if (friend.relation == _FriendRelation.friend)
                  _MenuRow(
                    icon: Icons.person_remove_alt_1_outlined,
                    title: 'Убрать из друзей',
                    subtitle: 'Пользователь перейдёт в подписчики',
                    onTap: () {
                      Navigator.pop(context);
                      _removeProfileFriend(context, friend);
                    },
                  )
                else
                  _MenuRow(
                    icon: Icons.person_add_alt_1_rounded,
                    title: 'Добавить в друзья',
                    subtitle: 'Пользователь перейдёт в друзья',
                    onTap: () {
                      Navigator.pop(context);
                      _acceptProfileFriendRequest(context, friend.toScreenFriend());
                    },
                  ),
                _MenuRow(
                  icon: Icons.block_rounded,
                  title: 'Скрыть профиль',
                  subtitle: 'Не показывать рекомендации',
                  onTap: () {
                    Navigator.pop(context);
                    _hideProfileFriend(context, friend);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _FriendProfileCircleButton extends StatelessWidget {
  const _FriendProfileCircleButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Material(
      color: colorScheme.surface,
      shape: const CircleBorder(),
      elevation: isDark ? 0 : 1,
      shadowColor: Colors.black.withValues(alpha: 0.10),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 52,
          height: 52,
          child: Icon(icon, color: colorScheme.onSurface, size: 25),
        ),
      ),
    );
  }
}

class _FriendProfileHeaderCard extends StatelessWidget {
  const _FriendProfileHeaderCard({required this.friend});

  final _Friend friend;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final accent = colorScheme.primary;
    final muted = colorScheme.onSurface.withValues(alpha: 0.54);

    return AppCard(
      borderRadius: 28,
      shadowBlurRadius: 18,
      shadowOffset: const Offset(0, 8),
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _FriendProfileAvatar(
                initials: friend.initials,
                color: _friendProfileAvatarColor(friend.initials),
                size: 86,
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 7),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        friend.fullName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: colorScheme.onSurface,
                          fontSize: 21,
                          height: 1.05,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.45,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Row(
                        children: [
                          Icon(
                            Icons.cake_rounded,
                            color: colorScheme.onSurface.withValues(alpha: 0.58),
                            size: 17,
                          ),
                          const SizedBox(width: 7),
                          Text(
                            '28 лет',
                            style: TextStyle(
                              color: colorScheme.onSurface.withValues(alpha: 0.62),
                              fontSize: 14.5,
                              height: 1,
                              fontWeight: FontWeight.w400,
                              letterSpacing: -0.1,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 9),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: colorScheme.onSurface.withValues(alpha: 0.045),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.emoji_events_rounded, color: accent, size: 15),
                            const SizedBox(width: 6),
                            Text(
                              'Экономист 4-го уровня',
                              style: TextStyle(
                                color: colorScheme.onSurface.withValues(alpha: 0.66),
                                fontSize: 13.2,
                                height: 1,
                                fontWeight: FontWeight.w400,
                                letterSpacing: -0.08,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _FriendProfileActionButton(
                  icon: Icons.chat_bubble_outline,
                  label: 'Сообщение',
                  foregroundColor: theme.scaffoldBackgroundColor,
                  backgroundColor: colorScheme.onSurface,
                  borderColor: Colors.transparent,
                  onTap: () => _messageProfileFriend(context, friend),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Builder(
                  builder: (buttonContext) {
                    final relationLabel = switch (friend.relation) {
                      _FriendRelation.request => 'Принять',
                      _FriendRelation.follower => 'Подписан на вас',
                      _FriendRelation.friend => 'В друзьях',
                    };

                    return _FriendProfileActionButton(
                      icon: friend.relation == _FriendRelation.friend
                          ? Icons.group_rounded
                          : Icons.person_add_alt_1_rounded,
                      label: relationLabel,
                      labelFontSize: friend.relation == _FriendRelation.follower
                          ? 12.8
                          : 14.6,
                      scaleLabel: friend.relation == _FriendRelation.follower,
                      foregroundColor: accent,
                      backgroundColor: accent.withValues(alpha: 0.13),
                      borderColor: Colors.transparent,
                      onTap: switch (friend.relation) {
                        _FriendRelation.request =>
                          () => _acceptProfileFriendRequest(context, friend.toScreenFriend()),
                        _FriendRelation.follower =>
                          () => _showFollowerRelationMenu(context, buttonContext, friend),
                        _FriendRelation.friend =>
                          () => _showFriendRelationMenu(context, buttonContext, friend),
                      },
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _FriendProfileStatCard(
                  icon: Icons.groups_rounded,
                  value: '42',
                  label: 'друзей',
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _FriendProfileStatCard(
                  icon: Icons.star_rounded,
                  value: '3 120',
                  label: 'баллов',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _showFriendRelationMenu(
    BuildContext context,
    BuildContext buttonContext,
    _Friend friend,
  ) async {
    final selected = await _showFriendRelationPopupMenu(
      buttonContext,
      items: const [
        _FriendRelationMenuItem(
          value: 'remove',
          icon: Icons.person_remove_alt_1_outlined,
          title: 'Убрать из друзей',
          subtitle: 'Пользователь перейдёт в подписчики',
        ),
      ],
    );

    if (selected == 'remove' && context.mounted) {
      _removeProfileFriend(context, friend);
    }
  }

  Future<void> _showFollowerRelationMenu(
    BuildContext context,
    BuildContext buttonContext,
    _Friend friend,
  ) async {
    final selected = await _showFriendRelationPopupMenu(
      buttonContext,
      items: const [
        _FriendRelationMenuItem(
          value: 'add',
          icon: Icons.person_add_alt_1_rounded,
          title: 'Добавить в друзья',
          subtitle: 'Пользователь перейдёт в друзья',
        ),
      ],
    );

    if (selected == 'add' && context.mounted) {
      _acceptProfileFriendRequest(context, friend.toScreenFriend());
    }
  }
}

Future<String?> _showFriendRelationPopupMenu(
  BuildContext buttonContext, {
  required List<_FriendRelationMenuItem> items,
}) {
  final buttonBox = buttonContext.findRenderObject() as RenderBox?;
  final overlayBox = Overlay.of(buttonContext).context.findRenderObject() as RenderBox?;

  if (buttonBox == null || overlayBox == null) {
    return Future.value(null);
  }

  final buttonTopLeft = buttonBox.localToGlobal(
    Offset.zero,
    ancestor: overlayBox,
  );
  final buttonBottomRight = buttonBox.localToGlobal(
    buttonBox.size.bottomRight(Offset.zero),
    ancestor: overlayBox,
  );
  final buttonRect = Rect.fromPoints(buttonTopLeft, buttonBottomRight);
  final menuRect = Rect.fromLTWH(
    buttonRect.left,
    buttonRect.bottom + 8,
    buttonRect.width,
    buttonRect.height,
  );
  final colorScheme = Theme.of(buttonContext).colorScheme;

  return showMenu<String>(
    context: buttonContext,
    position: RelativeRect.fromRect(menuRect, Offset.zero & overlayBox.size),
    color: colorScheme.surface,
    elevation: 10,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    constraints: const BoxConstraints(minWidth: 232, maxWidth: 280),
    items: items
        .map(
          (item) => PopupMenuItem<String>(
            value: item.value,
            padding: EdgeInsets.zero,
            child: _FriendRelationPopupTile(item: item),
          ),
        )
        .toList(),
  );
}

class _FriendRelationMenuItem {
  const _FriendRelationMenuItem({
    required this.value,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final String value;
  final IconData icon;
  final String title;
  final String subtitle;
}

class _FriendRelationPopupTile extends StatelessWidget {
  const _FriendRelationPopupTile({required this.item});

  final _FriendRelationMenuItem item;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(item.icon, color: colorScheme.primary, size: 22),
          const SizedBox(width: 12),
          Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colorScheme.onSurface,
                    fontSize: 15,
                    height: 1.05,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colorScheme.onSurface.withValues(alpha: 0.54),
                    fontSize: 12.5,
                    height: 1.05,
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

class _FriendProfileAvatar extends StatelessWidget {
  const _FriendProfileAvatar({
    required this.initials,
    required this.color,
    required this.size,
  });

  final String initials;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
      child: Text(
        initials,
        style: TextStyle(
          color: Colors.white,
          fontSize: size * 0.34,
          height: 1,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.55,
        ),
      ),
    );
  }
}

class _FriendProfileActionButton extends StatelessWidget {
  const _FriendProfileActionButton({
    required this.icon,
    required this.label,
    required this.foregroundColor,
    required this.backgroundColor,
    required this.borderColor,
    required this.onTap,
    this.labelFontSize = 14.6,
    this.scaleLabel = false,
  });

  final IconData icon;
  final String label;
  final Color foregroundColor;
  final Color backgroundColor;
  final Color borderColor;
  final VoidCallback onTap;
  final double labelFontSize;
  final bool scaleLabel;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: Container(
          height: 46,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: foregroundColor, size: 19),
              const SizedBox(width: 8),
              if (scaleLabel)
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.visible,
                      style: TextStyle(
                        color: foregroundColor,
                        fontSize: labelFontSize,
                        height: 1,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.12,
                      ),
                    ),
                  ),
                )
              else
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: foregroundColor,
                      fontSize: labelFontSize,
                      height: 1,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.12,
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

class _FriendProfileStatCard extends StatelessWidget {
  const _FriendProfileStatCard({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      height: 68,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: colorScheme.onSurface.withValues(alpha: 0.035),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: colorScheme.onSurface.withValues(alpha: 0.62),
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    color: colorScheme.onSurface,
                    fontSize: 20,
                    height: 1,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.25,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  label,
                  style: TextStyle(
                    color: colorScheme.onSurface.withValues(alpha: 0.48),
                    fontSize: 12.5,
                    height: 1,
                    fontWeight: FontWeight.w400,
                    letterSpacing: -0.08,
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

class _FriendProfileSubscriptionsCard extends StatelessWidget {
  const _FriendProfileSubscriptionsCard();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      borderRadius: 24,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      shadowBlurRadius: 16,
      shadowOffset: const Offset(0, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          _FriendProfileSectionTitle(title: 'Подписки'),
          SizedBox(height: 14),
          _FriendProfileSubscriptionTile(
            title: 'Netflix',
            subtitle: 'Общая подписка',
            icon: Icons.movie_creation_outlined,
            color: Color(0xFFE0443A),
            isCommon: true,
          ),
          _FriendProfileDivider(),
          _FriendProfileSubscriptionTile(
            title: 'Spotify Premium',
            subtitle: 'Общая подписка',
            icon: Icons.music_note_rounded,
            color: Color(0xFF09A875),
            isCommon: true,
          ),
          _FriendProfileDivider(),
          _FriendProfileSubscriptionTile(
            title: 'Bookmate',
            subtitle: 'Только у друга',
            icon: Icons.menu_book_rounded,
            color: Color(0xFF7C3FE6),
            isCommon: false,
          ),
          SizedBox(height: 16),
          _FriendProfileCompareButton(),
        ],
      ),
    );
  }
}

class _FriendProfileSectionTitle extends StatelessWidget {
  const _FriendProfileSectionTitle({required this.title, this.actionText, this.onAction});

  final String title;
  final String? actionText;
  final VoidCallback? onAction;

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
              fontSize: 20,
              height: 1.1,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.35,
            ),
          ),
        ),
        if (actionText != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              foregroundColor: colorScheme.primary,
              padding: EdgeInsets.zero,
              minimumSize: const Size(46, 28),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              textStyle: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.1,
              ),
            ),
            child: Text(actionText!),
          ),
      ],
    );
  }
}

class _FriendProfileSubscriptionTile extends StatelessWidget {
  const _FriendProfileSubscriptionTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.isCommon,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final bool isCommon;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: Colors.white, size: 25),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colorScheme.onSurface,
                    fontSize: 16.2,
                    height: 1.08,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.24,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colorScheme.onSurface.withValues(alpha: 0.52),
                    fontSize: 13.5,
                    height: 1,
                    fontWeight: FontWeight.w400,
                    letterSpacing: -0.08,
                  ),
                ),
              ],
            ),
          ),
          if (isCommon)
            const Padding(
              padding: EdgeInsets.only(left: 12),
              child: Icon(Icons.check_rounded, color: Color(0xFF159457), size: 27),
            ),
        ],
      ),
    );
  }
}

class _FriendProfileDivider extends StatelessWidget {
  const _FriendProfileDivider();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 66, top: 12, bottom: 12),
      child: Divider(
        height: 1,
        thickness: 1,
        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.10),
      ),
    );
  }
}

class _FriendProfileCompareButton extends StatelessWidget {
  const _FriendProfileCompareButton();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: colorScheme.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () {},
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: colorScheme.onSurface.withValues(alpha: 0.12)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.compare_arrows_rounded, color: colorScheme.onSurface, size: 21),
              const SizedBox(width: 9),
              Text(
                'Сравнить подписки',
                style: TextStyle(
                  color: colorScheme.onSurface,
                  fontSize: 14.5,
                  height: 1,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FriendProfileAchievementsCard extends StatelessWidget {
  const _FriendProfileAchievementsCard({required this.onOpenAll});

  final VoidCallback onOpenAll;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      borderRadius: 24,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      shadowBlurRadius: 16,
      shadowOffset: const Offset(0, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _FriendProfileSectionTitle(
            title: 'Достижения',
            actionText: 'Все 18',
            onAction: onOpenAll,
          ),
          const SizedBox(height: 15),
          Row(
            children: const [
              Expanded(
                child: _FriendProfileAchievementItem(
                  title: 'Экономный',
                  icon: Icons.savings_outlined,
                  color: Color(0xFFF29600),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _FriendProfileAchievementItem(
                  title: 'Меломан',
                  icon: Icons.headphones_rounded,
                  color: Color(0xFF7C3FE6),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _FriendProfileAchievementItem(
                  title: 'Стратег',
                  icon: Icons.sports_esports_rounded,
                  color: Color(0xFF0EA5B8),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _FriendProfileAchievementItem(
                  title: 'Любимчик',
                  icon: Icons.favorite_rounded,
                  color: Color(0xFFD72F83),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FriendProfileAchievementItem extends StatelessWidget {
  const _FriendProfileAchievementItem({
    required this.title,
    required this.icon,
    required this.color,
  });

  final String title;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        Container(
          width: 58,
          height: 58,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(17),
          ),
          child: Icon(icon, color: Colors.white, size: 29),
        ),
        const SizedBox(height: 9),
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: colorScheme.onSurface.withValues(alpha: 0.64),
            fontSize: 13.2,
            height: 1,
            fontWeight: FontWeight.w400,
            letterSpacing: -0.1,
          ),
        ),
        const SizedBox(height: 7),
        Container(
          width: 38,
          height: 24,
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(99),
            border: Border.all(color: colorScheme.onSurface.withValues(alpha: 0.12)),
          ),
          child: Icon(Icons.star_rounded, color: colorScheme.onSurface, size: 16),
        ),
      ],
    );
  }
}

class _FriendProfileCommonFriendsCard extends StatelessWidget {
  const _FriendProfileCommonFriendsCard();

  @override
  Widget build(BuildContext context) {
    final friends = _friends.where((friend) => friend.initials != 'ОВ').take(3).toList(growable: false);

    return AppCard(
      borderRadius: 24,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
      shadowBlurRadius: 16,
      shadowOffset: const Offset(0, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _FriendProfileSectionTitle(title: 'Общие друзья'),
          const SizedBox(height: 18),
          Row(
            children: [
              for (var index = 0; index < friends.length; index++) ...[
                _FriendProfileCommonFriend(friend: friends[index]),
                if (index != friends.length - 1) const SizedBox(width: 24),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _FriendProfileCommonFriend extends StatelessWidget {
  const _FriendProfileCommonFriend({required this.friend});

  final _Friend friend;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      width: 64,
      child: Column(
        children: [
          _FriendProfileAvatar(
            initials: friend.initials,
            color: _friendProfileAvatarColor(friend.initials),
            size: 60,
          ),
          const SizedBox(height: 9),
          Text(
            friend.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colorScheme.onSurface.withValues(alpha: 0.62),
              fontSize: 13,
              height: 1,
              fontWeight: FontWeight.w400,
              letterSpacing: -0.08,
            ),
          ),
        ],
      ),
    );
  }
}


class _FriendProfileSubscriptionOpinionsCard extends StatelessWidget {
  const _FriendProfileSubscriptionOpinionsCard();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final muted = colorScheme.onSurface.withValues(alpha: 0.58);

    return AppCard(
      borderRadius: 24,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
      shadowBlurRadius: 16,
      shadowOffset: const Offset(0, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Мнения о подписках',
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: 20,
              height: 1.1,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.35,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Посты пользователя о сервисах и личном опыте',
            style: TextStyle(
              color: muted,
              fontSize: 13.5,
              height: 1.22,
              fontWeight: FontWeight.w500,
              letterSpacing: -0.12,
            ),
          ),
          const SizedBox(height: 12),
          const _FriendProfileSubscriptionOpinionTile(
            initials: 'МС',
            service: 'Netflix',
            text: 'Оставила общий тариф для семьи. Так удобнее контролировать оплату и не держать несколько отдельных подписок.',
            likes: 24,
            comments: 6,
          ),
          const _FriendProfileSubscriptionOpinionTile(
            initials: 'МС',
            service: 'Spotify Premium',
            text: 'Family-тариф оказался выгоднее индивидуальной подписки. Расходы стали заметно ниже.',
            likes: 18,
            comments: 3,
          ),
          const _FriendProfileSubscriptionOpinionTile(
            initials: 'МС',
            service: 'Bookmate',
            text: 'Пользуюсь редко, поэтому оставила только для чтения в поездках. Пока подписка не мешает бюджету.',
            likes: 11,
            comments: 2,
            showDivider: false,
          ),
        ],
      ),
    );
  }
}

class _FriendProfileSubscriptionOpinionTile extends StatelessWidget {
  const _FriendProfileSubscriptionOpinionTile({
    required this.initials,
    required this.service,
    required this.text,
    required this.likes,
    required this.comments,
    this.showDivider = true,
  });

  final String initials;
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
                            'Мария Соколова',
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

Color _friendProfileAvatarColor(String initials) {
  switch (initials) {
    case 'МС':
      return const Color(0xFFD72F83);
    case 'ИП':
      return const Color(0xFF2F65D4);
    case 'ОВ':
      return const Color(0xFFFF572F);
    case 'ДК':
      return const Color(0xFF07956F);
    case 'АН':
      return const Color(0xFFFF6A3D);
    case 'СМ':
      return const Color(0xFF0EA5B8);
    default:
      return const Color(0xFFFF6500);
  }
}

