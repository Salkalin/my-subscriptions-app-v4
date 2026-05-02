import 'package:flutter/material.dart';

import 'package:my_subscriptions_app/presentation/providers/app_state_scope.dart';
import 'package:my_subscriptions_app/core/constants/app_colors.dart';
import 'package:my_subscriptions_app/data/models/app_models.dart';
import 'package:my_subscriptions_app/core/widgets/app_widgets.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final settings = app.settings;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Настройки', style: TextStyle(fontWeight: FontWeight.w900)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SectionHeader(title: 'Уведомления'),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                SwitchListTile(
                  value: settings.notify7Days,
                  onChanged: (value) => _update(context, settings.copyWith(notify7Days: value)),
                  title: const Text('За 7 дней'),
                ),
                SwitchListTile(
                  value: settings.notify3Days,
                  onChanged: (value) => _update(context, settings.copyWith(notify3Days: value)),
                  title: const Text('За 3 дня'),
                ),
                SwitchListTile(
                  value: settings.notify1Day,
                  onChanged: (value) => _update(context, settings.copyWith(notify1Day: value)),
                  title: const Text('За 1 день'),
                ),
              ],
            ),
          ),
          const SectionHeader(title: 'Безопасность'),
          AppCard(
            padding: EdgeInsets.zero,
            child: SwitchListTile(
              value: settings.faceIdEnabled,
              onChanged: (value) => _update(context, settings.copyWith(faceIdEnabled: value)),
              title: const Text('Face ID'),
              subtitle: const Text('Заглушка для MVP'),
            ),
          ),
          const SectionHeader(title: 'Часовой пояс'),
          AppCard(
            child: DropdownButtonFormField<String>(
              initialValue: settings.timezone,
              decoration: const InputDecoration(labelText: 'Часовой пояс'),
              items: const [
                DropdownMenuItem(value: 'Europe/Moscow', child: Text('Europe/Moscow')),
                DropdownMenuItem(value: 'Europe/Berlin', child: Text('Europe/Berlin')),
                DropdownMenuItem(value: 'Asia/Almaty', child: Text('Asia/Almaty')),
              ],
              onChanged: (value) {
                if (value != null) _update(context, settings.copyWith(timezone: value));
              },
            ),
          ),
          const SectionHeader(title: 'Проверка уведомлений'),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'В MVP это имитация: приложение проверит, какие списания подходят под включённые сроки уведомлений.',
                  style: TextStyle(color: AppColors.muted),
                ),
                const SizedBox(height: 14),
                AppButton(
                  text: 'Проверить',
                  icon: Icons.notifications_active_outlined,
                  onPressed: () {
                    final notifications = app.notificationPreview();
                    showDialog<void>(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text('Уведомления'),
                        content: Text(
                          notifications.isEmpty
                              ? 'На сегодня нет уведомлений по выбранным срокам.'
                              : notifications.join('\n'),
                        ),
                        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('ОК'))],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _update(BuildContext context, UserSettings settings) async {
    await AppStateScope.of(context).updateSettings(settings);
  }
}
