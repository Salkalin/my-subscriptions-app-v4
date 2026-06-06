part of 'profile_screen.dart';

class _FriendsScreen extends StatefulWidget {
  const _FriendsScreen({this.initialTab = 0, this.showSearch = false});

  final int initialTab;
  final bool showSearch;

  @override
  State<_FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<_FriendsScreen> {
  late int _tab;
  late bool _searchActive;
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab;
    _searchActive = widget.showSearch;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final app = AppStateScope.of(context);
    final tabs = _buildFriendsTabs(app);
    final friends = _filterFriends(_friendsForTab(app, _tab), _query);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            Row(
              children: [
                _RewardsBackButton(
                  onTap: () => Navigator.of(context).maybePop(),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    'Друзья',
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
                _FriendsRoundActionButton(
                  icon: _searchActive ? Icons.close_rounded : Icons.search_rounded,
                  onTap: _toggleSearch,
                ),
              ],
            ),
            const SizedBox(height: 14),
            _FriendsLargeTabs(
              selectedIndex: _tab,
              tabs: tabs,
              onChanged: (index) => setState(() => _tab = index),
            ),
            if (_searchActive) ...[
              const SizedBox(height: 14),
              _FriendsSearchField(
                controller: _searchController,
                onChanged: (value) => setState(() => _query = value),
                onClose: _closeSearch,
              ),
            ],
            const SizedBox(height: 14),
            ...friends.map((friend) {
              return _FriendsListCard(
                friend: friend,
                isRequest: friend.relation == _FriendRelation.request,
                onTap: () => _open(context, _FriendProfileScreen(friend: friend.toFriend())),
              );
            }),
          ],
        ),
      ),
    );
  }

  void _toggleSearch() {
    if (_searchActive) {
      _closeSearch();
      return;
    }

    setState(() => _searchActive = true);
  }

  void _closeSearch() {
    _searchController.clear();
    setState(() {
      _searchActive = false;
      _query = '';
    });
  }
}

class _FriendsLargeTabs extends StatelessWidget {
  const _FriendsLargeTabs({
    required this.selectedIndex,
    required this.tabs,
    required this.onChanged,
  });

  final int selectedIndex;
  final List<_FriendsTabData> tabs;
  final ValueChanged<int> onChanged;

  Alignment get _thumbAlignment {
    switch (selectedIndex) {
      case 1:
        return Alignment.center;
      case 2:
        return Alignment.centerRight;
      case 0:
      default:
        return Alignment.centerLeft;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeTextColor = isDark ? const Color(0xFF10100D) : Colors.white;
    final inactiveTextColor = colorScheme.onSurface.withValues(alpha: 0.68);
    return Container(
      height: 50,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: colorScheme.onSurface.withValues(alpha: isDark ? 0.10 : 0.04),
        ),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            alignment: _thumbAlignment,
            child: FractionallySizedBox(
              widthFactor: 1 / 3,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: isDark ? Colors.white : const Color(0xFF14120F),
                  borderRadius: BorderRadius.circular(17),
                ),
              ),
            ),
          ),
          Row(
            children: List.generate(tabs.length, (index) {
              final tab = tabs[index];
              final selected = selectedIndex == index;

              return Expanded(
                child: _FriendsLargeTabButton(
                  label: tab.label,
                  count: tab.count,
                  selected: selected,
                  activeTextColor: activeTextColor,
                  inactiveTextColor: inactiveTextColor,
                  onTap: () => onChanged(index),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _FriendsLargeTabButton extends StatelessWidget {
  const _FriendsLargeTabButton({
    required this.label,
    required this.count,
    required this.selected,
    required this.activeTextColor,
    required this.inactiveTextColor,
    required this.onTap,
  });

  final String label;
  final String count;
  final bool selected;
  final Color activeTextColor;
  final Color inactiveTextColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(17),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutCubic,
                style: TextStyle(
                  color: selected ? activeTextColor : inactiveTextColor,
                  fontSize: 13.6,
                  height: 1,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.18,
                ),
                child: Text(label),
              ),
              const SizedBox(width: 6),
              _FriendsCountBadge(value: count),
            ],
          ),
        ),
      ),
    );
  }
}

class _FriendsCountBadge extends StatelessWidget {
  const _FriendsCountBadge({required this.value});

  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 24),
      height: 21,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 7),
      decoration: BoxDecoration(
        color: const Color(0xFFFF5A36),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        value,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12.2,
          height: 1,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.15,
        ),
      ),
    );
  }
}

class _FriendsListCard extends StatelessWidget {
  const _FriendsListCard({required this.friend, required this.isRequest, required this.onTap});

  final _FriendsScreenFriend friend;
  final bool isRequest;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: colorScheme.onSurface.withValues(alpha: isDark ? 0.10 : 0.035),
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: Row(
            children: [
              _FriendsColorAvatar(
                initials: friend.initials,
                color: friend.color,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      friend.fullName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colorScheme.onSurface,
                        fontSize: 16,
                        height: 1.08,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.32,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      isRequest ? 'Заявка в друзья' : friend.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colorScheme.onSurface.withValues(alpha: 0.48),
                        fontSize: 13.2,
                        height: 1.08,
                        fontWeight: FontWeight.w400,
                        letterSpacing: -0.12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              _FriendsMoreButton(onTap: onTap),
            ],
          ),
        ),
      ),
    );
  }
}

class _FriendsColorAvatar extends StatelessWidget {
  const _FriendsColorAvatar({required this.initials, required this.color});

  final String initials;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
      child: Text(
        initials,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 19,
          height: 1,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.45,
        ),
      ),
    );
  }
}

class _FriendsMoreButton extends StatelessWidget {
  const _FriendsMoreButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: colorScheme.surface,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: Container(
          width: 50,
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17),
            border: Border.all(
              color: colorScheme.outline.withValues(alpha: 0.18),
            ),
          ),
          child: Icon(
            Icons.more_horiz_rounded,
            color: colorScheme.onSurface,
            size: 22,
          ),
        ),
      ),
    );
  }
}

class _FriendsRoundActionButton extends StatelessWidget {
  const _FriendsRoundActionButton({required this.icon, required this.onTap});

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
          child: Icon(
            icon,
            color: colorScheme.onSurface,
            size: 26,
          ),
        ),
      ),
    );
  }
}

class _FriendsSearchField extends StatelessWidget {
  const _FriendsSearchField({
    required this.controller,
    required this.onChanged,
    required this.onClose,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return TextField(
      controller: controller,
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: 'Поиск друзей',
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: IconButton(
          onPressed: onClose,
          icon: const Icon(Icons.close_rounded),
        ),
        filled: true,
        fillColor: colorScheme.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(
            color: colorScheme.outline.withValues(alpha: 0.16),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(
            color: colorScheme.outline.withValues(alpha: 0.16),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(
            color: colorScheme.primary.withValues(alpha: 0.34),
          ),
        ),
      ),
    );
  }
}


