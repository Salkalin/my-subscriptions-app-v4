import 'dart:ui';

import 'package:flutter/material.dart';

import '../../router/home_shell.dart';
import '../subscriptions/subscriptions_screen.dart';

class AuthorProfileScreen extends StatefulWidget {
  const AuthorProfileScreen({super.key});

  @override
  State<AuthorProfileScreen> createState() => _AuthorProfileScreenState();
}

class _AuthorProfileScreenState extends State<AuthorProfileScreen> {
  int _selectedTab = 0;

  static const _tabs = [
    'Статьи',
    'Видео',
    'Аудио',
    'Галерея',
    'Календарь',
    'Избранное',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Профиль автора',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
        ),
        actions: [
          IconButton(
            onPressed: () => _showActionsSheet(context),
            icon: const Icon(Icons.more_horiz_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 26),
        children: [
          const _AuthorHeaderCard(),
          const SizedBox(height: 14),
          _CurrentPlanCard(onChangeTap: () => _showTariffsSheet(context)),
          const SizedBox(height: 14),
          const _AuthorSearchField(),
          const SizedBox(height: 14),
          _AuthorTabs(
            tabs: _tabs,
            selectedIndex: _selectedTab,
            onChanged: (index) => setState(() => _selectedTab = index),
          ),
          const SizedBox(height: 14),
          ..._contentForSelectedTab(),
          const SizedBox(height: 18),
          _SubscriberReviewsSection(onAllTap: () => _showReviewsSheet(context)),
          const SizedBox(height: 18),
          const _SimilarAuthorsTitle(),
          const SizedBox(height: 10),
          const _SimilarAuthorsList(),
        ],
      ),
      bottomNavigationBar: _AuthorProfileBottomBar(
        currentIndex: 1,
        onTabSelected: _openHomeTab,
        onAddPressed: _showAddSheet,
      ),
    );
  }

  void _openHomeTab(int value) {
    if (value == 1) {
      Navigator.of(context).pop();
      return;
    }

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => HomeShell(initialIndex: value),
      ),
      (route) => false,
    );
  }

  Future<void> _showAddSheet() async {
    await showSubscriptionFormSheet(context);
  }

  List<Widget> _contentForSelectedTab() {
    switch (_selectedTab) {
      case 1:
        return [
          _VideoLessonCard(onTap: () => _showVideoSheet(context)),
          const SizedBox(height: 12),
          _LiveVideoCard(onTap: () => _showLiveSheet(context)),
        ];
      case 2:
        return [
          _PodcastAudioCard(onTap: () => _showAudioSheet(context)),
          const SizedBox(height: 12),
          const _MeditationAudioCard(),
        ];
      case 4:
        return const [
          _CalendarList(),
        ];
      case 5:
        return const [
          _FoldersList(),
        ];
      case 3:
        return const [
          _GalleryGrid(),
        ];
      case 0:
      default:
        return [
          _ArticleImageCard(
            onTap: () => _showArticleSheet(context),
          ),
          const SizedBox(height: 10),
          _PremiumMaterialCard(onTap: () => _showPurchaseSheet(context)),
          const SizedBox(height: 10),
          _ArticleImageCard(
            title: 'Психология цвета в digital-продуктах',
            description: 'Как цвета влияют на конверсию и поведение пользователей в интерфейсах...',
            meta: 'неделю назад · 6 мин',
            likeCount: '256',
            commentCount: '19',
            gradientColors: [Color(0xFF27BCD6), Color(0xFF2F83F4)],
            icon: Icons.palette_rounded,
          ),
        ];
    }
  }
}

class _AuthorProfileBottomBar extends StatelessWidget {
  const _AuthorProfileBottomBar({
    required this.currentIndex,
    required this.onTabSelected,
    required this.onAddPressed,
  });

  final int currentIndex;
  final ValueChanged<int> onTabSelected;
  final VoidCallback onAddPressed;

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
                child: _AuthorBottomTabItem(
                  icon: Icons.dashboard_outlined,
                  label: 'Главная',
                  selected: currentIndex == 0,
                  onTap: () => onTabSelected(0),
                ),
              ),
              Expanded(
                child: _AuthorBottomTabItem(
                  icon: Icons.storefront_rounded,
                  label: 'Маркет',
                  selected: currentIndex == 1,
                  onTap: () => onTabSelected(1),
                ),
              ),
              SizedBox(
                width: 62,
                child: Center(
                  child: _AuthorBottomAddButton(onTap: onAddPressed),
                ),
              ),
              Expanded(
                child: _AuthorBottomTabItem(
                  icon: Icons.dynamic_feed_outlined,
                  label: 'Лента',
                  selected: currentIndex == 2,
                  onTap: () => onTabSelected(2),
                ),
              ),
              Expanded(
                child: _AuthorBottomTabItem(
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

class _AuthorBottomTabItem extends StatelessWidget {
  const _AuthorBottomTabItem({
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

class _AuthorBottomAddButton extends StatelessWidget {
  const _AuthorBottomAddButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accentColor = theme.colorScheme.primary;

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

class _AuthorHeaderCard extends StatefulWidget {
  const _AuthorHeaderCard();

  @override
  State<_AuthorHeaderCard> createState() => _AuthorHeaderCardState();
}

class _AuthorHeaderCardState extends State<_AuthorHeaderCard> {
  bool _isSubscribed = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(0, 2, 0, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 118,
            height: 118,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFF8D16), Color(0xFFFF3F1A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(59),
            ),
            child: const Text(
              'МД',
              style: TextStyle(
                color: Colors.white,
                fontSize: 38,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.9,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Мария Дизайнова',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontSize: 23,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.55,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            '@maria_designs',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurface.withValues(alpha: 0.52),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 9),
          Text(
            'Делюсь секретами UI/UX дизайна, кейсами и инсайтами из мира digital. Эксклюзивный контент каждую неделю ✨',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurface.withValues(alpha: 0.68),
              height: 1.34,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),
          const Row(
            children: [
              _AuthorStat(
                value: '4.9',
                label: '247 отзывов',
                icon: Icons.star_rounded,
              ),
              SizedBox(width: 22),
              _AuthorStat(
                value: '12,4K',
                label: 'подписчиков',
                icon: Icons.people_alt_rounded,
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () {
                    setState(() {
                      _isSubscribed = !_isSubscribed;
                    });
                  },
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _isSubscribed
                          ? colorScheme.onSurface.withValues(alpha: 0.08)
                          : colorScheme.onSurface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _isSubscribed ? Icons.check_rounded : Icons.add_rounded,
                          size: 18,
                          color: _isSubscribed ? colorScheme.onSurface : colorScheme.surface,
                        ),
                        const SizedBox(width: 7),
                        Text(
                          _isSubscribed ? 'Подписан' : 'Подписаться',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: _isSubscribed ? colorScheme.onSurface : colorScheme.surface,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              _HeaderActionButton(
                icon: Icons.chat_bubble_rounded,
                onTap: () => _showChatSheet(context),
              ),
              const SizedBox(width: 8),
              _HeaderActionButton(
                icon: Icons.more_horiz_rounded,
                onTap: () => _showActionsSheet(context),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AuthorStat extends StatelessWidget {
  const _AuthorStat({
    required this.value,
    required this.label,
    required this.icon,
  });

  final String value;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final showStar = icon == Icons.star_rounded;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.25,
          ),
        ),
        if (showStar) ...[
          const SizedBox(width: 4),
          Icon(icon, size: 20, color: const Color(0xFFFFB332)),
          const SizedBox(width: 4),
          Text(
            '·',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurface.withValues(alpha: 0.62),
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 4),
        ] else
          const SizedBox(width: 6),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.visible,
          style: theme.textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurface.withValues(alpha: 0.62),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _HeaderActionButton extends StatelessWidget {
  const _HeaderActionButton({
    required this.icon,
    required this.onTap,
  });

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 50,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: colorScheme.onSurface.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          icon,
          size: 20,
          color: colorScheme.onSurface,
        ),
      ),
    );
  }
}

class _CurrentPlanCard extends StatelessWidget {
  const _CurrentPlanCard({required this.onChangeTap});

  final VoidCallback onChangeTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ТЕКУЩИЙ ТАРИФ',
            style: theme.textTheme.bodySmall?.copyWith(
              color: const Color(0xFF7C3AED),
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Premium ⭐',
            style: theme.textTheme.titleMedium?.copyWith(
              color: Colors.black,
              fontSize: 18,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            '490 ₽/мес · Следующее списание: 27.06.2026',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.black.withValues(alpha: 0.46),
              fontSize: 15,
              fontWeight: FontWeight.w400,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 5),
          Row(
            children: [
              _PlanAction(icon: Icons.auto_awesome_rounded, label: 'Изменить', onTap: onChangeTap),
              const SizedBox(width: 8),
              _PlanAction(icon: Icons.pause_rounded, label: 'Пауза', onTap: () {}),
              const SizedBox(width: 8),
              _PlanAction(icon: Icons.close_rounded, label: 'Отменить', danger: true, onTap: () => _showCancelSheet(context)),
            ],
          ),
        ],
      ),
    );
  }
}

class _PlanAction extends StatelessWidget {
  const _PlanAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final actionColor = danger ? const Color(0xFFE54839) : Colors.black;

    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),
        child: Container(
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.78),
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: danger ? const Color(0xFFFFB8B8) : Colors.black.withValues(alpha: 0.08)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: actionColor),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: danger ? const Color(0xFFE54839) : Colors.black.withValues(alpha: 0.82),
                    fontWeight: FontWeight.w800,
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

class _AuthorSearchField extends StatelessWidget {
  const _AuthorSearchField();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colorScheme.onSurface.withValues(alpha: 0.06)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.search_rounded,
            size: 24,
            color: colorScheme.onSurface.withValues(alpha: 0.42),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'AI-поиск по контенту автора...',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.42),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 10),
          const Icon(
            Icons.mic_rounded,
            size: 24,
            color: Color(0xFF7C3AED),
          ),
        ],
      ),
    );
  }
}

class _AuthorTabs extends StatelessWidget {
  const _AuthorTabs({
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
  });

  final List<String> tabs;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < tabs.length; i++)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: InkWell(
                onTap: () => onChanged(i),
                borderRadius: BorderRadius.circular(999),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  height: 36,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selectedIndex == i ? Colors.black : colorScheme.surface,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: selectedIndex == i
                          ? Colors.black
                          : colorScheme.onSurface.withValues(alpha: 0.07),
                    ),
                  ),
                  child: Text(
                    tabs[i],
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: selectedIndex == i ? Colors.white : colorScheme.onSurface.withValues(alpha: 0.7),
                      fontWeight: FontWeight.w800,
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


class _VideoLessonCard extends StatelessWidget {
  const _VideoLessonCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(19),
          border: Border.all(color: colorScheme.onSurface.withValues(alpha: 0.06)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.025),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 168,
              width: double.infinity,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: const BoxDecoration(
                        color: Color(0xFF121A2A),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 16,
                    top: 14,
                    child: _VideoDarkBadge(label: 'Видео', icon: Icons.videocam_rounded),
                  ),
                  const Center(
                    child: _PlayCircle(size: 58, iconSize: 36, color: Color(0xFFF2F4F8), iconColor: Color(0xFF121A2A)),
                  ),
                  Positioned(
                    right: 16,
                    bottom: 14,
                    child: _DarkBadge(label: '24:18'),
                  ),
                  const Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: LinearProgressIndicator(
                      minHeight: 3,
                      value: 0.36,
                      backgroundColor: Color(0xFF202A3E),
                      valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFF4A50)),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 13, 12, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Делаем мобильное приложение в\nFigma с нуля',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.black,
                      fontSize: 16.2,
                      height: 1.16,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.18,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Полный воркшоп: от вайрфреймов до\nфинального дизайна. Продолжить с 8:30',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.black.withValues(alpha: 0.52),
                      height: 1.26,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '3 дня назад · 1.2K просмотров',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.black.withValues(alpha: 0.42),
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                      const _IconStat(icon: Icons.favorite_border_rounded, value: '412'),
                      const SizedBox(width: 14),
                      const _IconStat(icon: Icons.chat_bubble_outline_rounded, value: '67'),
                    ],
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

class _LiveVideoCard extends StatelessWidget {
  const _LiveVideoCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(19),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(19),
          border: Border.all(color: colorScheme.onSurface.withValues(alpha: 0.06)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.025),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 168,
              width: double.infinity,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF843EF2), Color(0xFF9D45F5)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 16,
                    top: 14,
                    child: _VideoDarkBadge(label: 'Эфир', icon: Icons.graphic_eq_rounded),
                  ),
                  const Center(
                    child: _PlayCircle(size: 58, iconSize: 34, color: Color(0xFFF2E9FF), iconColor: Color(0xFF8A3EF2)),
                  ),
                  const Positioned(
                    right: 16,
                    bottom: 14,
                    child: _LiveBadge(),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 13, 12, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Прямой эфир: Q&A с Марией о\nкарьере дизайнера',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.black,
                      fontSize: 16.2,
                      height: 1.16,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.18,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Сегодня в 19:00 · Задавайте вопросы в чате\nпрямо во время эфира',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.black.withValues(alpha: 0.52),
                      height: 1.26,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Скоро начнется',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.black.withValues(alpha: 0.42),
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                      Icon(Icons.notifications_none_rounded, size: 18, color: Colors.black.withValues(alpha: 0.42)),
                      const SizedBox(width: 5),
                      Text(
                        '89',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.black.withValues(alpha: 0.48),
                          fontWeight: FontWeight.w500,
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
    );
  }
}

class _PlayCircle extends StatelessWidget {
  const _PlayCircle({
    required this.size,
    required this.iconSize,
    required this.color,
    required this.iconColor,
  });

  final double size;
  final double iconSize;
  final Color color;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
      child: Icon(Icons.play_arrow_rounded, size: iconSize, color: iconColor),
    );
  }
}

class _VideoDarkBadge extends StatelessWidget {
  const _VideoDarkBadge({required this.label, required this.icon});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.76),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 14),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}

class _PodcastAudioCard extends StatelessWidget {
  const _PodcastAudioCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _AudioMediaCard(
      onTap: onTap,
      type: 'Подкаст',
      typeIcon: Icons.podcasts_rounded,
      title: 'Эпизод 24: Как нанять первого дизайнера',
      description: 'Гость — основатель студии ABC. Обсуждаем найм, тестовые задания и адаптацию...',
      meta: 'неделю назад',
      likeCount: '198',
      commentCount: '12',
      duration: '42:15',
      imageColors: const [Color(0xFF10B76B), Color(0xFF039D5E)],
      centerIcon: Icons.podcasts_rounded,
      showProgress: true,
      activeLike: true,
    );
  }
}

class _MeditationAudioCard extends StatelessWidget {
  const _MeditationAudioCard();

  @override
  Widget build(BuildContext context) {
    return const _AudioMediaCard(
      type: 'Аудио',
      typeIcon: Icons.music_note_rounded,
      title: 'Медитация для дизайнеров: фокус и креатив',
      description: 'Авторская практика для снятия стресса и поиска вдохновения...',
      meta: '2 недели назад',
      likeCount: '145',
      commentCount: '8',
      duration: '18:42',
      imageColors: [Color(0xFFF6A300), Color(0xFFF08A00)],
      centerIcon: Icons.headphones_rounded,
    );
  }
}

class _AudioMediaCard extends StatelessWidget {
  const _AudioMediaCard({
    required this.type,
    required this.typeIcon,
    required this.title,
    required this.description,
    required this.meta,
    required this.likeCount,
    required this.commentCount,
    required this.duration,
    required this.imageColors,
    required this.centerIcon,
    this.showProgress = false,
    this.activeLike = false,
    this.onTap,
  });

  final String type;
  final IconData typeIcon;
  final String title;
  final String description;
  final String meta;
  final String likeCount;
  final String commentCount;
  final String duration;
  final List<Color> imageColors;
  final IconData centerIcon;
  final bool showProgress;
  final bool activeLike;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(19),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(19),
          border: Border.all(color: colorScheme.onSurface.withValues(alpha: 0.06)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.025),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 158,
              width: double.infinity,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: imageColors,
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 16,
                    top: 14,
                    child: _VideoDarkBadge(label: type, icon: typeIcon),
                  ),
                  Center(
                    child: Icon(
                      centerIcon,
                      color: Colors.white,
                      size: type == 'Аудио' ? 58 : 48,
                    ),
                  ),
                  Positioned(
                    right: 16,
                    bottom: 14,
                    child: _DarkBadge(label: duration),
                  ),
                  if (showProgress)
                    const Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: LinearProgressIndicator(
                        minHeight: 3,
                        value: 0.58,
                        backgroundColor: Color(0xFF0B8751),
                        valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFF4A50)),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 13, 12, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.black,
                      fontSize: 16.2,
                      height: 1.16,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.18,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    description,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.black.withValues(alpha: 0.52),
                      height: 1.26,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          meta,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.black.withValues(alpha: 0.42),
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                      _IconStat(
                        icon: activeLike ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                        value: likeCount,
                        active: activeLike,
                      ),
                      const SizedBox(width: 14),
                      _IconStat(icon: Icons.chat_bubble_outline_rounded, value: commentCount),
                    ],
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


class _GalleryGrid extends StatelessWidget {
  const _GalleryGrid();

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 14,
      crossAxisSpacing: 14,
      childAspectRatio: 1,
      children: const [
        _GalleryTile(
          colors: [Color(0xFFE449A9), Color(0xFF7E42F4)],
        ),
        _GalleryTile(
          colors: [Color(0xFF21C6D6), Color(0xFF2F80ED)],
        ),
        _GalleryTile(
          colors: [Color(0xFFFFA31A), Color(0xFFFF3F45)],
        ),
        _GalleryTile(
          colors: [Color(0xFF08B66D), Color(0xFF007F58)],
        ),
        _GalleryTile(
          colors: [Color(0xFF7A39F2), Color(0xFF9A46F4)],
        ),
        _GalleryTile(
          colors: [Color(0xFF6B7A8E), Color(0xFF263445)],
        ),
      ],
    );
  }
}

class _GalleryTile extends StatelessWidget {
  const _GalleryTile({required this.colors});

  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
      ),
      child: const Center(
        child: Icon(
          Icons.image_rounded,
          color: Colors.white,
          size: 34,
        ),
      ),
    );
  }
}

class _ContentCard extends StatelessWidget {
  const _ContentCard({
    required this.type,
    required this.title,
    required this.description,
    required this.meta,
    required this.stats,
    this.mediaLabel,
    this.onTap,
  });

  final String type;
  final String title;
  final String description;
  final String meta;
  final String stats;
  final String? mediaLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(21),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(21),
          border: Border.all(color: colorScheme.onSurface.withValues(alpha: 0.06)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _TypeBadge(label: type),
                if (mediaLabel != null) ...[
                  const Spacer(),
                  _DarkBadge(label: mediaLabel!),
                ],
              ],
            ),
            const SizedBox(height: 11),
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontSize: 16.2,
                height: 1.16,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.24,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              description,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.58),
                height: 1.34,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    meta,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurface.withValues(alpha: 0.44),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                _StatsText(text: stats),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ArticleImageCard extends StatelessWidget {
  const _ArticleImageCard({
    this.onTap,
    this.title = '10 принципов современного UI для\nмобильных приложений',
    this.description = 'Разбираем главные тренды 2026 года: микроанимации, glassmorphism, адаптивная типографика...',
    this.meta = '2 дня назад · 8 мин',
    this.likeCount = '342',
    this.commentCount = '28',
    this.gradientColors = const [Color(0xFF7B3FF2), Color(0xFFE745A8)],
    this.icon = Icons.eco_rounded,
    this.rotateIcon = true,
    this.activeLike = true,
  });

  final VoidCallback? onTap;
  final String title;
  final String description;
  final String meta;
  final String likeCount;
  final String commentCount;
  final List<Color> gradientColors;
  final IconData icon;
  final bool rotateIcon;
  final bool activeLike;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final imageIcon = Icon(
      icon,
      size: 42,
      color: Colors.white,
    );

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(19),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(19),
          border: Border.all(color: colorScheme.onSurface.withValues(alpha: 0.06)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.022),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 152,
              width: double.infinity,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: gradientColors,
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                    ),
                  ),
                  Center(
                    child: rotateIcon
                        ? Transform.rotate(
                            angle: -0.72,
                            child: imageIcon,
                          )
                        : imageIcon,
                  ),
                  const Positioned(
                    left: 14,
                    top: 14,
                    child: _ArticleDarkBadge(),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 9, 12, 9),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontSize: 15.7,
                      height: 1.16,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.18,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurface.withValues(alpha: 0.56),
                      height: 1.24,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          meta,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurface.withValues(alpha: 0.44),
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                      _IconStat(icon: activeLike ? Icons.favorite_rounded : Icons.favorite_border_rounded, value: likeCount, active: activeLike),
                      const SizedBox(width: 12),
                      _IconStat(icon: Icons.chat_bubble_outline_rounded, value: commentCount),
                    ],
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

class _PremiumMaterialCard extends StatelessWidget {
  const _PremiumMaterialCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(19),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(19),
          border: Border.all(color: colorScheme.onSurface.withValues(alpha: 0.06)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.025),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 154,
              width: double.infinity,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: ImageFiltered(
                      imageFilter: ImageFilter.blur(sigmaX: 2.2, sigmaY: 2.2),
                      child: const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFF8F5B10), Color(0xFF792232)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.1),
                      ),
                    ),
                  ),
                  Center(
                    child: Text(
                      'Доступ за\nразовую\nпокупку',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.displaySmall?.copyWith(
                        color: Colors.white,
                        fontSize: 27,
                        height: 1.12,
                        fontWeight: FontWeight.w300,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                  Positioned(
                    left: 16,
                    top: 14,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFCC27),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.local_fire_department_rounded, size: 10, color: Colors.black),
                          const SizedBox(width: 3),
                          Text(
                            'PREMIUM',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: Colors.black,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.15,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: -13,
                    child: Center(
                      child: Container(
                        height: 26,
                        width: 118,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFC226),
                          borderRadius: BorderRadius.circular(999),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.08),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Text(
                          'Купить за 299 ₽',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: Colors.black,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.1,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 20, 12, 9),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Секретный гайд: Figma + AI для\nдизайнеров',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.black,
                      fontSize: 15.7,
                      height: 1.16,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.18,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Полный курс с готовыми шаблонами, плагинами и пошаговыми инструкциями...',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.black.withValues(alpha: 0.5),
                      height: 1.24,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '5 дней назад',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.black.withValues(alpha: 0.42),
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                      const _IconStat(icon: Icons.favorite_border_rounded, value: '178'),
                      const SizedBox(width: 14),
                      const _IconStat(icon: Icons.chat_bubble_outline_rounded, value: '45'),
                    ],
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

class _ArticleDarkBadge extends StatelessWidget {
  const _ArticleDarkBadge();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.76),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.article_rounded, color: Colors.white, size: 16),
          const SizedBox(width: 6),
          Text(
            'Статья',
            style: theme.textTheme.labelMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _IconStat extends StatelessWidget {
  const _IconStat({
    required this.icon,
    required this.value,
    this.active = false,
  });

  final IconData icon;
  final String value;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = active ? const Color(0xFFE54839) : Colors.black.withValues(alpha: 0.46);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 4),
        Text(
          value,
          style: theme.textTheme.bodySmall?.copyWith(
            color: color,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _LiveCard extends StatelessWidget {
  const _LiveCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(21),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFFE9D8), Color(0xFFFFF8EF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(21),
          border: Border.all(color: const Color(0xFFFFD8B8)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: const [
                _TypeBadge(label: 'Эфир'),
                Spacer(),
                _LiveBadge(),
              ],
            ),
            const SizedBox(height: 11),
            Text(
              'Прямой эфир: Q&A с Марией о карьере дизайнера',
              style: theme.textTheme.titleMedium?.copyWith(
                color: Colors.black,
                fontSize: 16.2,
                height: 1.16,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.24,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Сегодня в 19:00 · Задавайте вопросы в чате прямо во время эфира',
              style: theme.textTheme.bodySmall?.copyWith(
                color: Colors.black.withValues(alpha: 0.6),
                height: 1.34,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 9),
            Row(
              children: [
                Text(
                  'Скоро начнется',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.black.withValues(alpha: 0.48),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                Text(
                  '89',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.black.withValues(alpha: 0.75),
                    fontWeight: FontWeight.w900,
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

class _TypeBadge extends StatelessWidget {
  const _TypeBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEEE1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: const Color(0xFFE8652A),
          fontWeight: FontWeight.w900,
          letterSpacing: 0.25,
        ),
      ),
    );
  }
}

class _DarkBadge extends StatelessWidget {
  const _DarkBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _DarkOnDarkBadge extends StatelessWidget {
  const _DarkOnDarkBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: const Color(0xFFFFB16A),
          fontWeight: FontWeight.w900,
          letterSpacing: 0.45,
        ),
      ),
    );
  }
}

class _LiveBadge extends StatelessWidget {
  const _LiveBadge();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFE54839),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        'LIVE',
        style: theme.textTheme.labelSmall?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _StatsText extends StatelessWidget {
  const _StatsText({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Text(
      text,
      style: theme.textTheme.bodySmall?.copyWith(
        color: colorScheme.onSurface.withValues(alpha: 0.58),
        fontWeight: FontWeight.w800,
      ),
    );
  }
}

class _CalendarList extends StatelessWidget {
  const _CalendarList();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _CalendarItem(
          day: '28',
          month: 'МАЯ',
          title: 'Прямой эфир: Q&A',
          subtitle: '19:00 · Длительность ~1 ч',
        ),
        SizedBox(height: 12),
        _CalendarItem(
          day: '02',
          month: 'ИЮН',
          title: 'Новый воркшоп по Figma',
          subtitle: '18:00 · Premium доступ',
        ),
        SizedBox(height: 12),
        _CalendarItem(
          day: '10',
          month: 'ИЮН',
          title: 'Релиз курса: AI для дизайна',
          subtitle: 'Весь день',
        ),
      ],
    );
  }
}

class _CalendarItem extends StatelessWidget {
  const _CalendarItem({
    required this.day,
    required this.month,
    required this.title,
    required this.subtitle,
  });

  final String day;
  final String month;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    const accentColor = Color(0xFF7C3AED);

    return Container(
      height: 76,
      padding: const EdgeInsets.fromLTRB(14, 9, 14, 9),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(19),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.035),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: const Color(0xFFF4EEFF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  day,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: accentColor,
                    fontWeight: FontWeight.w700,
                    height: 0.9,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  month,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: accentColor,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    height: 1,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                    height: 1.08,
                    letterSpacing: -0.15,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.access_time_rounded,
                      size: 16,
                      color: colorScheme.onSurface.withValues(alpha: 0.43),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurface.withValues(alpha: 0.5),
                          fontWeight: FontWeight.w400,
                          height: 1.15,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Icon(
            Icons.notifications_rounded,
            size: 24,
            color: colorScheme.onSurface,
          ),
        ],
      ),
    );
  }
}

class _FoldersList extends StatelessWidget {
  const _FoldersList();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FolderRow(
          icon: Icons.folder_rounded,
          title: 'Любимые уроки по Figma',
          subtitle: '12 материалов · обновлено вчера',
          gradientStart: Color(0xFF8D3DF1),
          gradientEnd: Color(0xFFE83FA6),
        ),
        SizedBox(height: 9),
        _FolderRow(
          icon: Icons.bolt_rounded,
          title: 'Умная: Все подкасты',
          subtitle: '8 материалов · авто-обновление',
          gradientStart: Color(0xFF19C3D8),
          gradientEnd: Color(0xFF2D80F4),
        ),
        SizedBox(height: 9),
        _FolderRow(
          icon: Icons.download_rounded,
          title: 'Загружено офлайн',
          subtitle: '5 материалов · 240 МБ',
          gradientStart: Color(0xFFFF9A1F),
          gradientEnd: Color(0xFFF0442F),
        ),
        SizedBox(height: 11),
        _CreateFolderRow(),
      ],
    );
  }
}

class _FolderRow extends StatelessWidget {
  const _FolderRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.gradientStart,
    required this.gradientEnd,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color gradientStart;
  final Color gradientEnd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      height: 76,
      padding: const EdgeInsets.fromLTRB(14, 9, 14, 9),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: colorScheme.onSurface.withValues(alpha: 0.045)),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [gradientStart, gradientEnd],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.w700,
                    height: 1.08,
                    letterSpacing: -0.25,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurface.withValues(alpha: 0.46),
                    fontWeight: FontWeight.w500,
                    height: 1.12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Icon(
            Icons.chevron_right_rounded,
            color: colorScheme.onSurface.withValues(alpha: 0.22),
            size: 28,
          ),
        ],
      ),
    );
  }
}

class _CreateFolderRow extends StatelessWidget {
  const _CreateFolderRow();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    const accentColor = Color(0xFF7C3AF2);

    return CustomPaint(
      painter: _DashedRRectPainter(
        color: colorScheme.onSurface.withValues(alpha: 0.16),
        radius: 19,
      ),
      child: Container(
        height: 56,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(19),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.add_rounded, color: accentColor, size: 22),
            const SizedBox(width: 6),
            Text(
              'Создать папку',
              style: theme.textTheme.titleMedium?.copyWith(
                color: accentColor,
                fontWeight: FontWeight.w700,
                height: 1.1,
                letterSpacing: -0.15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashedRRectPainter extends CustomPainter {
  const _DashedRRectPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final rect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    ).deflate(0.75);

    final path = Path()..addRRect(rect);
    for (final metric in path.computeMetrics()) {
      double distance = 0;
      const dash = 8.0;
      const gap = 7.0;
      while (distance < metric.length) {
        final next = distance + dash;
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance = next + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRRectPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.radius != radius;
  }
}


class _SubscriberReviewsSection extends StatelessWidget {
  const _SubscriberReviewsSection({required this.onAllTap});

  final VoidCallback onAllTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      color: const Color(0xFFF5F5F7),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 15, 18, 10),
            child: Text(
              'ОТЗЫВЫ ПОДПИСЧИКОВ',
              style: theme.textTheme.titleSmall?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.42),
                fontSize: 14,
                height: 1.05,
                letterSpacing: 1.6,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const _SubscriberReviewRow(
            initials: 'АИ',
            name: 'Анна И.',
            avatarColor: Color(0xFF7B35F2),
            text: 'Лучшие материалы по UX, которые я\nвидела. Стоят каждой копейки!',
          ),
          Divider(height: 1, thickness: 1, color: colorScheme.onSurface.withValues(alpha: 0.05)),
          const _SubscriberReviewRow(
            initials: 'ДМ',
            name: 'Дмитрий М.',
            avatarColor: Color(0xFFE83F9A),
            text: 'Уже год подписан, контент только\nулучшается. Рекомендую!',
          ),
          Divider(height: 1, thickness: 1, color: colorScheme.onSurface.withValues(alpha: 0.05)),
          InkWell(
            onTap: onAllTap,
            child: Container(
              height: 48,
              alignment: Alignment.center,
              color: colorScheme.surface,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Все 247 отзывов',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: const Color(0xFF7C3AED),
                      fontSize: 15,
                      height: 1.1,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.2,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: Color(0xFF7C3AED),
                    size: 23,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SubscriberReviewRow extends StatelessWidget {
  const _SubscriberReviewRow({
    required this.initials,
    required this.name,
    required this.avatarColor,
    required this.text,
  });

  final String initials;
  final String name;
  final Color avatarColor;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      color: colorScheme.surface,
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: avatarColor,
              shape: BoxShape.circle,
            ),
            child: Text(
              initials,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                height: 1,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.2,
              ),
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontSize: 16,
                    height: 1.08,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.15,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  '★★★★★',
                  style: TextStyle(
                    color: Color(0xFFFFB52E),
                    fontSize: 14,
                    height: 1,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.9,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  text,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurface.withValues(alpha: 0.68),
                    fontSize: 15,
                    height: 1.32,
                    fontWeight: FontWeight.w400,
                    letterSpacing: 0.05,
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

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.25,
            ),
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({
    required this.initials,
    required this.name,
    required this.text,
  });

  final String initials;
  final String name;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: colorScheme.onSurface.withValues(alpha: 0.06)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SmallAvatar(initials: initials),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        name,
                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    Text(
                      '★★★★★',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: const Color(0xFFFFB84D),
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.4,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  text,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurface.withValues(alpha: 0.6),
                    height: 1.32,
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

class _SmallAvatar extends StatelessWidget {
  const _SmallAvatar({required this.initials});

  final String initials;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 39,
      height: 39,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFFFFEEE1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        initials,
        style: const TextStyle(
          color: Color(0xFFE8652A),
          fontWeight: FontWeight.w900,
          fontSize: 13,
        ),
      ),
    );
  }
}

class _OutlineButtonRow extends StatelessWidget {
  const _OutlineButtonRow({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(17),
      child: Container(
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: colorScheme.onSurface.withValues(alpha: 0.07)),
        ),
        child: Text(
          label,
          style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}

class _SimilarAuthorsTitle extends StatelessWidget {
  const _SimilarAuthorsTitle();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Text(
      'ПОХОЖИЕ АВТОРЫ',
      style: theme.textTheme.titleSmall?.copyWith(
        color: colorScheme.onSurface.withValues(alpha: 0.42),
        fontSize: 14,
        height: 1.05,
        letterSpacing: 1.6,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _SimilarAuthorsList extends StatelessWidget {
  const _SimilarAuthorsList();

  @override
  Widget build(BuildContext context) {
    final items = const [
      _SimilarAuthorItem(
        initials: 'АК',
        name: 'Алексей К.',
        price: 'от 290 ₽/мес',
        color: Color(0xFF2F9BEA),
      ),
      _SimilarAuthorItem(
        initials: 'ЕП',
        name: 'Елена П.',
        price: 'от 390 ₽/мес',
        color: Color(0xFFFF6A2E),
      ),
      _SimilarAuthorItem(
        initials: 'СВ',
        name: 'Сергей В.',
        price: 'от 190 ₽/мес',
        color: Color(0xFF20C783),
      ),
      _SimilarAuthorItem(
        initials: 'ОН',
        name: 'Ольга Н.',
        price: 'от 490 ₽/мес',
        color: Color(0xFF8B5CF6),
      ),
    ];

    return SizedBox(
      height: 154,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(left: 12, right: 12),
        physics: const BouncingScrollPhysics(),
        itemBuilder: (context, index) => _SimilarAuthorCard(item: items[index]),
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemCount: items.length,
      ),
    );
  }
}

class _SimilarAuthorItem {
  const _SimilarAuthorItem({
    required this.initials,
    required this.name,
    required this.price,
    required this.color,
  });

  final String initials;
  final String name;
  final String price;
  final Color color;
}

class _SimilarAuthorCard extends StatelessWidget {
  const _SimilarAuthorCard({required this.item});

  final _SimilarAuthorItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      width: 150,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colorScheme.onSurface.withValues(alpha: 0.04)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 46,
            height: 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: item.color,
              shape: BoxShape.circle,
            ),
            child: Text(
              item.initials,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                height: 1,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.2,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            item.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleSmall?.copyWith(
              fontSize: 14,
              height: 1.05,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.15,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            item.price,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurface.withValues(alpha: 0.5),
              fontSize: 12,
              height: 1.1,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            height: 26,
            width: double.infinity,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFF7C3AED),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Подписаться',
              style: theme.textTheme.labelMedium?.copyWith(
                color: Colors.white,
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                height: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

void _showTariffsSheet(BuildContext context) {
  _showAuthorBottomSheet(
    context,
    child: const _TariffsSheetContent(),
  );
}

void _showCancelSheet(BuildContext context) {
  _showAuthorBottomSheet(
    context,
    child: const _CancelSheetContent(),
  );
}

void _showReviewsSheet(BuildContext context) {
  _showAuthorBottomSheet(
    context,
    child: const _ReviewsSheetContent(),
  );
}

void _showArticleSheet(BuildContext context) {
  _showAuthorBottomSheet(
    context,
    child: const _ArticleSheetContent(),
  );
}

void _showVideoSheet(BuildContext context) {
  _showAuthorBottomSheet(
    context,
    child: const _VideoSheetContent(),
  );
}

void _showAudioSheet(BuildContext context) {
  _showAuthorBottomSheet(
    context,
    child: const _AudioSheetContent(),
  );
}

void _showPurchaseSheet(BuildContext context) {
  _showAuthorBottomSheet(
    context,
    child: const _PurchaseSheetContent(),
  );
}

void _showActionsSheet(BuildContext context) {
  _showAuthorBottomSheet(
    context,
    child: const _ActionsSheetContent(),
  );
}

void _showChatSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      final height = MediaQuery.of(context).size.height * 0.64;

      return Container(
        height: height,
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
            child: const _ChatSheetContent(),
          ),
        ),
      );
    },
  );
}

void _showLiveSheet(BuildContext context) {
  _showAuthorBottomSheet(
    context,
    child: const _LiveSheetContent(),
  );
}

void _showAuthorBottomSheet(BuildContext context, {required Widget child}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      final theme = Theme.of(context);
      final colorScheme = theme.colorScheme;

      return Container(
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 42,
                    height: 5,
                    decoration: BoxDecoration(
                      color: colorScheme.onSurface.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  const SizedBox(height: 18),
                  child,
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _TariffsSheetContent extends StatelessWidget {
  const _TariffsSheetContent();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const _SheetTitle(title: 'Уровни подписки', subtitle: 'Выберите подходящий тариф'),
        const SizedBox(height: 14),
        const _TariffRow(title: 'Базовый', price: '190 ₽/мес', description: 'Доступ к статьям и базовому контенту'),
        const SizedBox(height: 8),
        const _TariffRow(title: 'Premium ⭐', price: '490 ₽/мес', description: 'Все статьи, видео, аудио, доступ в чат и эфиры', current: true),
        const SizedBox(height: 8),
        const _TariffRow(title: 'VIP', price: '990 ₽/мес', description: 'Все Premium + личные консультации, ранний доступ к контенту'),
        const SizedBox(height: 16),
        _SheetButton(label: 'Подтвердить', filled: true, onTap: () => Navigator.pop(context)),
        const SizedBox(height: 8),
        _SheetButton(label: 'Отмена', filled: false, onTap: () => Navigator.pop(context)),
      ],
    );
  }
}

class _TariffRow extends StatelessWidget {
  const _TariffRow({
    required this.title,
    required this.price,
    required this.description,
    this.current = false,
  });

  final String title;
  final String price;
  final String description;
  final bool current;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: current ? const Color(0xFFFFF2E7) : colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: current ? const Color(0xFFFFB779) : colorScheme.onSurface.withValues(alpha: 0.07),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: current ? Colors.black : colorScheme.onSurface,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    if (current) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.black,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Text(
                          'Текущий',
                          style: TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w800),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: current ? Colors.black.withValues(alpha: 0.58) : colorScheme.onSurface.withValues(alpha: 0.54),
                    fontWeight: FontWeight.w500,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            price,
            style: theme.textTheme.titleSmall?.copyWith(
              color: current ? Colors.black : colorScheme.onSurface,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _CancelSheetContent extends StatelessWidget {
  const _CancelSheetContent();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const _SheetTitle(title: 'Отменить подписку?', subtitle: 'Доступ сохранится до 27.06.2026'),
        const SizedBox(height: 14),
        const _ReasonChip(label: 'Слишком дорого'),
        const SizedBox(height: 8),
        const _ReasonChip(label: 'Не нравится контент'),
        const SizedBox(height: 8),
        const _ReasonChip(label: '⏰ Нет времени смотреть'),
        const SizedBox(height: 8),
        const _ReasonChip(label: 'Другое'),
        const SizedBox(height: 16),
        _SheetButton(label: 'Отменить подписку', filled: true, danger: true, onTap: () => Navigator.pop(context)),
        const SizedBox(height: 8),
        _SheetButton(label: 'Передумал(а)', filled: false, onTap: () => Navigator.pop(context)),
      ],
    );
  }
}

class _ReasonChip extends StatelessWidget {
  const _ReasonChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colorScheme.onSurface.withValues(alpha: 0.07)),
      ),
      child: Text(
        label,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: colorScheme.onSurface,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _ReviewsSheetContent extends StatelessWidget {
  const _ReviewsSheetContent();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const _SheetTitle(title: 'Отзывы · 4.9 ★', subtitle: '247 отзывов'),
        const SizedBox(height: 14),
        _SheetButton(label: 'Оставить отзыв', filled: false, onTap: () {}),
        const SizedBox(height: 12),
        _ReviewCard(initials: 'АИ', name: 'Анна И.', text: 'Лучшие материалы по UX, которые я видела!'),
        const SizedBox(height: 8),
        _ReviewCard(initials: 'ДМ', name: 'Дмитрий М.', text: 'Уже год подписан, контент только улучшается.'),
        const SizedBox(height: 8),
        _ReviewCard(initials: 'ОЛ', name: 'Ольга Л.', text: 'Хорошие статьи, но хотелось бы больше видео.'),
        const SizedBox(height: 14),
        _SheetButton(label: 'Закрыть', filled: true, onTap: () => Navigator.pop(context)),
      ],
    );
  }
}

class _ArticleSheetContent extends StatelessWidget {
  const _ArticleSheetContent();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '10 принципов современного UI',
          style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 6),
        Text(
          'Мария Дизайнова · 2 дня назад · 8 мин чтения',
          style: theme.textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurface.withValues(alpha: 0.52),
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Современный UI-дизайн прошёл огромный путь от плоских интерфейсов до сложных систем с микроанимациями и адаптивной типографикой.\n\n1. Glassmorphism — эффект матового стекла, который добавляет глубину без отвлечения от контента.\n\n2. Адаптивная типографика — шрифты, которые меняются в зависимости от устройства и контекста.\n\n3. Микроанимации — небольшие движения, которые делают интерфейс живым...',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurface.withValues(alpha: 0.72),
            height: 1.42,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 14),
        _StatsText(text: '342   28'),
        const SizedBox(height: 16),
        _SheetButton(label: 'Закрыть', filled: true, onTap: () => Navigator.pop(context)),
      ],
    );
  }
}

class _VideoSheetContent extends StatelessWidget {
  const _VideoSheetContent();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 154,
          alignment: Alignment.bottomLeft,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Text(
            '8:30 / 24:18',
            style: theme.textTheme.labelLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
          ),
        ),
        const SizedBox(height: 14),
        _SheetTitle(
          title: 'Делаем мобильное приложение в Figma',
          subtitle: 'Продолжаем с 8:30 · Синхронизировано между устройствами',
          center: true,
        ),
        const SizedBox(height: 12),
        _StatsText(text: '412   67'),
        const SizedBox(height: 16),
        _SheetButton(label: 'Закрыть', filled: true, onTap: () => Navigator.pop(context)),
      ],
    );
  }
}

class _AudioSheetContent extends StatelessWidget {
  const _AudioSheetContent();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 88,
          height: 88,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFFFFEEE1),
            borderRadius: BorderRadius.circular(30),
          ),
          child: const Icon(Icons.graphic_eq_rounded, color: Color(0xFFE8652A), size: 38),
        ),
        const SizedBox(height: 14),
        const _SheetTitle(title: 'Эпизод 24: Как нанять дизайнера', subtitle: 'Мария Дизайнова', center: true),
        const SizedBox(height: 16),
        LinearProgressIndicator(
          value: 25.18 / 42.15,
          backgroundColor: colorScheme.onSurface.withValues(alpha: 0.08),
          valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFE8652A)),
          borderRadius: BorderRadius.circular(999),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Text('25:18', style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurface.withValues(alpha: 0.5))),
            const Spacer(),
            Text('42:15', style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurface.withValues(alpha: 0.5))),
          ],
        ),
        const SizedBox(height: 16),
        _SheetButton(label: 'Закрыть', filled: true, onTap: () => Navigator.pop(context)),
      ],
    );
  }
}

class _PurchaseSheetContent extends StatelessWidget {
  const _PurchaseSheetContent();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const _SheetTitle(title: 'Купить материал', subtitle: 'Секретный гайд: Figma + AI'),
        const SizedBox(height: 14),
        const _PaymentRow(title: 'Стоимость', value: '299 ₽'),
        const SizedBox(height: 8),
        const _PaymentRow(title: 'Способ оплаты', value: 'Apple Pay'),
        const SizedBox(height: 8),
        const _PaymentRow(title: 'Итого', value: '299 ₽', strong: true),
        const SizedBox(height: 16),
        _SheetButton(label: 'Оплатить через Apple Pay', filled: true, onTap: () => Navigator.pop(context)),
        const SizedBox(height: 8),
        _SheetButton(label: 'Отмена', filled: false, onTap: () => Navigator.pop(context)),
      ],
    );
  }
}

class _PaymentRow extends StatelessWidget {
  const _PaymentRow({required this.title, required this.value, this.strong = false});

  final String title;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.58),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            value,
            style: theme.textTheme.titleSmall?.copyWith(fontWeight: strong ? FontWeight.w900 : FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _ChatSheetContent extends StatelessWidget {
  const _ChatSheetContent();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      children: [
        const SizedBox(height: 12),
        Container(
          width: 42,
          height: 5,
          decoration: BoxDecoration(
            color: colorScheme.onSurface.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        const SizedBox(height: 22),
        Text(
          'Чат с Марией',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.25,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 9,
              height: 9,
              decoration: const BoxDecoration(
                color: Color(0xFF20C77A),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 7),
            Text(
              'онлайн',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.45),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 26),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: const [
                _ChatBubble(
                  text: 'Привет! Когда выйдет\nследующий выпуск подкаста?\n🎧',
                  isMe: false,
                ),
                SizedBox(height: 14),
                _ChatBubble(
                  text: 'Привет! На этой неделе в\nпятницу 💜',
                  isMe: true,
                ),
                SizedBox(height: 12),
                _ChatBubble(
                  text: 'Гость будет очень крутой!',
                  isMe: true,
                  compact: true,
                ),
                SizedBox(height: 16),
                _ChatBubble(
                  text: 'Жду! 🔥',
                  isMe: false,
                  compact: true,
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  height: 52,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  alignment: Alignment.centerLeft,
                  decoration: BoxDecoration(
                    color: colorScheme.onSurface.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'Сообщение...',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurface.withValues(alpha: 0.34),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: Color(0xFF7C3AED),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.send_rounded,
                  color: Colors.white,
                  size: 21,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({
    required this.text,
    required this.isMe,
    this.compact = false,
  });

  final String text;
  final bool isMe;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * (compact ? 0.56 : 0.68),
        ),
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 22 : 24,
          vertical: compact ? 13 : 16,
        ),
        decoration: BoxDecoration(
          color: isMe ? const Color(0xFF7C3AED) : colorScheme.onSurface.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(compact ? 15 : 16),
        ),
        child: Text(
          text,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: isMe ? Colors.white : colorScheme.onSurface,
            height: 1.18,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _ActionsSheetContent extends StatelessWidget {
  const _ActionsSheetContent();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const _ReasonChip(label: 'Уведомления'),
        const SizedBox(height: 8),
        const _ReasonChip(label: 'Скачать офлайн'),
        const SizedBox(height: 8),
        const _ReasonChip(label: 'Поделиться'),
        const SizedBox(height: 8),
        const _ReasonChip(label: 'Пожаловаться'),
        const SizedBox(height: 14),
        _SheetButton(label: 'Отмена', filled: true, onTap: () => Navigator.pop(context)),
      ],
    );
  }
}

class _LiveSheetContent extends StatelessWidget {
  const _LiveSheetContent();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const _SheetTitle(title: 'Прямой эфир: Q&A', subtitle: '28 мая · 19:00'),
        const SizedBox(height: 14),
        Text(
          'Мария ответит на ваши вопросы о карьере в дизайне, фрилансе и работе с клиентами. Задавайте вопросы заранее или в чате эфира!',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurface.withValues(alpha: 0.68),
            height: 1.38,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 12),
        const _PaymentRow(title: 'Длительность', value: '~1 час'),
        const SizedBox(height: 8),
        const _PaymentRow(title: '89 человек', value: 'собираются'),
        const SizedBox(height: 8),
        const _PaymentRow(title: 'Доступно', value: 'Premium'),
        const SizedBox(height: 16),
        _SheetButton(label: 'Напомнить', filled: true, onTap: () => Navigator.pop(context)),
        const SizedBox(height: 8),
        _SheetButton(label: 'Закрыть', filled: false, onTap: () => Navigator.pop(context)),
      ],
    );
  }
}

class _SheetTitle extends StatelessWidget {
  const _SheetTitle({required this.title, this.subtitle, this.center = false});

  final String title;
  final String? subtitle;
  final bool center;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: center ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        Text(
          title,
          textAlign: center ? TextAlign.center : TextAlign.left,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w900,
            letterSpacing: -0.35,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(
            subtitle!,
            textAlign: center ? TextAlign.center : TextAlign.left,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurface.withValues(alpha: 0.54),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ],
    );
  }
}

class _SheetButton extends StatelessWidget {
  const _SheetButton({
    required this.label,
    required this.filled,
    required this.onTap,
    this.danger = false,
  });

  final String label;
  final bool filled;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(17),
      child: Container(
        height: 50,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: filled ? (danger ? const Color(0xFFE54839) : Colors.black) : colorScheme.surface,
          borderRadius: BorderRadius.circular(17),
          border: filled ? null : Border.all(color: colorScheme.onSurface.withValues(alpha: 0.08)),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: theme.textTheme.labelLarge?.copyWith(
            color: filled ? Colors.white : colorScheme.onSurface,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}
