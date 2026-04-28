import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:my_subscriptions_app/presentation/providers/app_state_scope.dart';
import 'package:my_subscriptions_app/core/constants/app_colors.dart';
import 'package:my_subscriptions_app/core/widgets/app_widgets.dart';
import 'package:my_subscriptions_app/presentation/screens/history/history_screen.dart';
import 'package:my_subscriptions_app/presentation/screens/merchant/merchant_screen.dart';
import 'package:my_subscriptions_app/presentation/screens/settings/settings_screen.dart';
import 'package:my_subscriptions_app/presentation/screens/wallet/wallet_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Профиль', style: TextStyle(fontWeight: FontWeight.w900)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard(
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 28,
                  backgroundColor: AppColors.primary,
                  child: Icon(Icons.person, color: Colors.white),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Пользователь', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
                      Text(app.phone ?? 'Телефон не указан', style: const TextStyle(color: AppColors.muted)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _ProfileItem(
            icon: Icons.storefront_outlined,
            title: 'Свои подписки',
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MerchantScreen())),
          ),
          _ProfileItem(
            icon: Icons.account_balance_wallet_outlined,
            title: 'Кошелёк',
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WalletScreen())),
          ),
          _ProfileItem(
            icon: Icons.history,
            title: 'История',
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoryScreen())),
          ),
          _ProfileItem(
            icon: Icons.ios_share,
            title: 'Экспорт CSV',
            onTap: () {
              Clipboard.setData(ClipboardData(text: app.exportCsv()));
              showDialog<void>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('CSV скопирован'),
                  content: const Text('Файл CSV сейчас копируется в буфер обмена. Его можно вставить в заметки, таблицу или документ.'),
                  actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('ОК'))],
                ),
              );
            },
          ),
          _ProfileItem(
            icon: Icons.settings_outlined,
            title: 'Настройки',
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
          ),
          const SizedBox(height: 18),
          AppButton(
            text: 'Выйти',
            icon: Icons.logout,
            isSecondary: true,
            isDanger: true,
            onPressed: () => _confirmLogout(context),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Выйти?'),
        content: const Text('Локальные данные будут очищены.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Отмена')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Выйти')),
        ],
      ),
    );

    if (ok == true && context.mounted) {
      await AppStateScope.of(context).logout();
    }
  }
}

class _ProfileItem extends StatelessWidget {
  const _ProfileItem({required this.icon, required this.title, required this.onTap});

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: EdgeInsets.zero,
      child: ListTile(
        leading: Icon(icon, color: AppColors.primary),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
