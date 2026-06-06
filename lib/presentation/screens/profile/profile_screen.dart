import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/utils/dates.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../data/models/app_models.dart';
import '../../providers/app_controller.dart';
import '../../providers/app_state_scope.dart';
import '../auth/auth_screens.dart';
import '../settings/theme_settings_screen.dart';

part 'friends_screen.dart';
part 'friend_profile_screen.dart';
part 'achievements_screen.dart';
part 'challenge_screen.dart';
part 'rewards_shop_screen.dart';
part 'referral_program_screen.dart';
part 'profile_settings_security_screen.dart';
part 'gift_subscription_screen.dart';
part 'profile_notifications_screen.dart';
part 'profile_account_settings_screen.dart';
part 'profile_logic.dart';
part 'profile_overview_sections.dart';
part 'profile_shared.dart';
part 'profile_data.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final displayName = app.displayName?.trim();
    final profileName = displayName == null || displayName.isEmpty
        ? 'Пользователь'
        : displayName;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        centerTitle: false,
        titleSpacing: 20,
        title: const Text(
          'Профиль',
          style: TextStyle(
            fontSize: 20,
            height: 1.08,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.35,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Уведомления',
            onPressed: () => _open(context, const _ProfileNotificationsScreen()),
            icon: const Icon(Icons.notifications_none_rounded),
          ),
          IconButton(
            tooltip: 'Настройки профиля',
            onPressed: () => _open(context, const _ProfileSettingsSecurityScreen()),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _ProfileHeaderCard(profileName: profileName),
          const SizedBox(height: 14),
          const _PrivacyCard(),
          const SizedBox(height: 14),
          const _AchievementsPreviewCard(),
          const SizedBox(height: 14),
          const _FriendsPreviewCard(),
          const SizedBox(height: 14),
          const _GiftSubscriptionPreviewCard(),
          const SizedBox(height: 14),
          const _ReferralPreviewCard(),
        ],
      ),
    );
  }
}
