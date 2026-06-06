part of 'profile_screen.dart';

class _ReferralProgramScreen extends StatelessWidget {
  const _ReferralProgramScreen();

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final referral = _buildReferralProgramStats(app);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final muted = colorScheme.onSurface.withValues(alpha: 0.66);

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
                    'Реферальная программа',
                    maxLines: 2,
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
            const SizedBox(height: 18),
            AppCard(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 18),
              borderRadius: 22,
              shadowBlurRadius: 18,
              shadowOffset: const Offset(0, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(
                    Icons.card_giftcard_rounded,
                    color: colorScheme.primary,
                    size: 64,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Приглашайте друзей',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: colorScheme.onSurface,
                      fontSize: 22,
                      height: 1.08,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.35,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Получайте 100 баллов за каждого друга, который установит SubHub и оформит подписку',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: muted,
                      fontSize: 15,
                      height: 1.35,
                      fontWeight: FontWeight.w400,
                      letterSpacing: -0.12,
                    ),
                  ),
                  const SizedBox(height: 22),
                  _ReferralCodeBox(code: referral.code, onTap: () => _copyReferralCode(context, referral.code)),
                  const SizedBox(height: 16),
                  _ReferralShareButton(onTap: () => _copyReferralInvite(context, referral.inviteText)),
                ],
              ),
            ),
            const SizedBox(height: 14),
            AppCard(
              padding: const EdgeInsets.fromLTRB(16, 15, 16, 16),
              borderRadius: 22,
              shadowBlurRadius: 18,
              shadowOffset: const Offset(0, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Статистика',
                    style: TextStyle(
                      fontSize: 17.5,
                      height: 1.08,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.35,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: _SmallStat(value: referral.invitedCount.toString(), label: 'приглашено')),
                      const SizedBox(width: 9),
                      Expanded(child: _SmallStat(value: referral.paidCount.toString(), label: 'платящих')),
                      const SizedBox(width: 9),
                      Expanded(child: _SmallStat(value: referral.bonusPoints.toString(), label: 'бонусов')),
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

class _ReferralShareButton extends StatelessWidget {
  const _ReferralShareButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = isDark ? Colors.white : const Color(0xFF14120F);
    final foreground = isDark ? const Color(0xFF14120F) : Colors.white;

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: SizedBox(
          width: double.infinity,
          height: 46,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.share_rounded, color: foreground, size: 18),
              const SizedBox(width: 10),
              Text(
                'Поделиться ссылкой',
                style: TextStyle(
                  color: foreground,
                  fontSize: 14.5,
                  height: 1,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

