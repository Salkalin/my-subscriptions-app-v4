part of 'profile_screen.dart';

String _rewardPriceText(AppController app, _RewardShopItem reward) {
  final purchasedCount = app.purchasedRewardCount(reward.id);
  if (purchasedCount == 0) return reward.priceText;
  return '${reward.priceText} · куплено $purchasedCount';
}

class _RewardsShopScreen extends StatelessWidget {
  const _RewardsShopScreen();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final muted = colorScheme.onSurface.withValues(alpha: 0.48);
    final app = AppStateScope.of(context);
    final stats = _buildProfileStats(app);
    final rewards = _buildRewardShopItems();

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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Магазин наград',
                        style: TextStyle(
                          color: colorScheme.onSurface,
                          fontSize: 22,
                          height: 1.05,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.35,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Доступно: ${_formatProfileNumber(stats.points)} баллов',
                        style: TextStyle(
                          color: muted,
                          fontSize: 15,
                          height: 1.1,
                          fontWeight: FontWeight.w400,
                          letterSpacing: -0.1,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            for (var index = 0; index < rewards.length; index++) ...[
              _RewardCard(
                title: rewards[index].title,
                price: _rewardPriceText(app, rewards[index]),
                icon: rewards[index].icon,
                gradientColors: rewards[index].gradientColors,
                onTap: () => _handleRewardPurchase(
                  context,
                  reward: rewards[index],
                  stats: stats,
                  app: app,
                ),
              ),
              if (index != rewards.length - 1) const SizedBox(height: 14),
            ],
          ],
        ),
      ),
    );
  }
}
