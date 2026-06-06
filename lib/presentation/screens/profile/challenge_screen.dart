part of 'profile_screen.dart';

class _ChallengeScreen extends StatelessWidget {
  const _ChallengeScreen();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _RewardsBackButton(
                  onTap: () => Navigator.of(context).maybePop(),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    'Активный челлендж',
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
              ],
            ),
            const SizedBox(height: 18),
            const _ChallengeHeroCard(),
            const SizedBox(height: 16),
            const _ChallengeConditionsCard(),
          ],
        ),
      ),
    );
  }
}

class _ChallengeHeroCard extends StatelessWidget {
  const _ChallengeHeroCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final challenge = _buildProfileChallengeState(AppStateScope.of(context));
    const accent = Color(0xFFFF5A2E);
    const cardColor = Color(0xFF1A1814);
    const mutedOnDark = Color(0xFFC9C5BD);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          if (theme.brightness == Brightness.light)
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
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
              const Icon(
                Icons.local_fire_department_rounded,
                color: Color(0xFFFFAF8F),
                size: 17,
              ),
              const SizedBox(width: 7),
              Text(
                challenge.headerLabel.toUpperCase(),
                style: const TextStyle(
                  color: Color(0xFFFFAF8F),
                  fontSize: 14,
                  height: 1.1,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.3,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            challenge.title,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.visible,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22.8,
              height: 1.08,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.78,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Откажитесь от ненужных подписок и отслеживайте экономию. Награда — 500 баллов и достижение «Финансовый стратег».',
            style: TextStyle(
              color: mutedOnDark,
              fontSize: 15.5,
              height: 1.38,
              fontWeight: FontWeight.w400,
              letterSpacing: -0.16,
            ),
          ),
          const SizedBox(height: 24),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: Stack(
              children: [
                Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                FractionallySizedBox(
                  widthFactor: challenge.progress,
                  child: Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: accent,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: Text(
                  challenge.progressText,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15.5,
                    height: 1.1,
                    fontWeight: FontWeight.w500,
                    letterSpacing: -0.12,
                  ),
                ),
              ),
              Text(
                '${challenge.progressPercent}%',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15.5,
                  height: 1.1,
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

class _ChallengeConditionsCard extends StatelessWidget {
  const _ChallengeConditionsCard();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final challenge = _buildProfileChallengeState(AppStateScope.of(context));
    final cancelledIcon = challenge.hasCancelledSubscriptions
        ? Icons.check_rounded
        : Icons.hourglass_top_rounded;
    final cancelledIconColor = challenge.hasCancelledSubscriptions
        ? const Color(0xFF0D9B5D)
        : const Color(0xFF16140F);
    final cancelledIconBackground = challenge.hasCancelledSubscriptions
        ? const Color(0xFFE2F5E9)
        : const Color(0xFFF7F5F0);
    final savingsIcon = challenge.isSavingsCompleted
        ? Icons.check_rounded
        : Icons.hourglass_top_rounded;
    final savingsIconColor = challenge.isSavingsCompleted
        ? const Color(0xFF0D9B5D)
        : const Color(0xFF16140F);
    final savingsIconBackground = challenge.isSavingsCompleted
        ? const Color(0xFFE2F5E9)
        : const Color(0xFFF7F5F0);

    return AppCard(
      borderRadius: 28,
      shadowBlurRadius: 18,
      shadowOffset: const Offset(0, 8),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Условия',
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: 20,
              height: 1.08,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.35,
            ),
          ),
          const SizedBox(height: 18),
          _ChallengeConditionTile(
            title: 'Отменить ≥ 1 подписки',
            subtitle: challenge.completedSubscriptionText,
            icon: cancelledIcon,
            iconColor: cancelledIconColor,
            iconBackgroundColor: cancelledIconBackground,
          ),
          const _ChallengeConditionDivider(),
          _ChallengeConditionTile(
            title: 'Сэкономить ${_formatProfileMoney(challenge.targetSavings)}',
            subtitle: challenge.savingsSubtitle,
            icon: savingsIcon,
            iconColor: savingsIconColor,
            iconBackgroundColor: savingsIconBackground,
          ),
          const _ChallengeConditionDivider(),
          const _ChallengeConditionTile(
            title: 'Награда',
            subtitle: '500 баллов + ачивка «Стратег»',
            icon: Icons.card_giftcard_rounded,
            iconColor: Color(0xFF16140F),
            iconBackgroundColor: Color(0xFFF7F5F0),
          ),
        ],
      ),
    );
  }
}

class _ChallengeConditionTile extends StatelessWidget {
  const _ChallengeConditionTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.iconBackgroundColor,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final Color iconBackgroundColor;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final muted = colorScheme.onSurface.withValues(alpha: 0.52);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: iconBackgroundColor,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: iconColor, size: 24),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: colorScheme.onSurface,
                  fontSize: 15.5,
                  height: 1.1,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: TextStyle(
                  color: muted,
                  fontSize: 13.5,
                  height: 1.1,
                  fontWeight: FontWeight.w400,
                  letterSpacing: -0.12,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ChallengeConditionDivider extends StatelessWidget {
  const _ChallengeConditionDivider();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 56, top: 14, bottom: 14),
      child: Container(
        height: 1,
        color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.12),
      ),
    );
  }
}
