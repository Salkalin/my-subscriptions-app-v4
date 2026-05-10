import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../data/models/app_models.dart';
import '../../providers/app_state_scope.dart';
import '../dashboard/category_manager_screen.dart';
import 'theme_settings_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final TextEditingController _nameController = TextEditingController();
  bool _isEditingName = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final settings = app.settings;
    final displayName = app.displayName?.trim();
    final profileName = displayName == null || displayName.isEmpty
        ? 'Пользователь'
        : displayName;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(
          'Настройки',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SectionHeader(title: 'Профиль'),
          _isEditingName
              ? AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: _nameController,
                        textInputAction: TextInputAction.done,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Как к Вам обращаться',
                          hintText: 'Укажите новое имя',
                        ),
                        onSubmitted: (_) => _saveName(context),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: _cancelNameEditing,
                              child: const Text('Отмена'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: FilledButton(
                              onPressed: () => _saveName(context),
                              child: const Text('Сохранить'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                )
              : AppCard(
                  padding: EdgeInsets.zero,
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      child: const Icon(Icons.person, color: Colors.white),
                    ),
                    title: Text(
                      profileName,
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                    subtitle: const Text('Имя отображается на главной странице'),
                    trailing: const Icon(Icons.edit_outlined),
                    onTap: () {
                      _nameController.text = displayName ?? '';
                      setState(() => _isEditingName = true);
                    },
                  ),
                ),
          const SectionHeader(title: 'Внешний вид'),
          AppCard(
            child: _ThemeModeSelector(
              value: app.themeMode,
              onChanged: (mode) {
                app.updateThemeMode(mode);
              },
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            padding: EdgeInsets.zero,
            child: ListTile(
              leading: const Icon(Icons.palette_outlined),
              title: const Text(
                'Настройка темы',
                style: TextStyle(fontWeight: FontWeight.w900),
              ),
              subtitle: const Text('Цвет иконок, кнопок и переключателей'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const ThemeSettingsScreen(),
                ),
              ),
            ),
          ),
          const SectionHeader(title: 'Категории'),
          AppCard(
            padding: EdgeInsets.zero,
            child: ListTile(
              leading: const Icon(Icons.folder_rounded),
              title: const Text(
                'Категории подписок',
                style: TextStyle(fontWeight: FontWeight.w900),
              ),
              subtitle: Text('${app.categories.length} категорий'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const CategoryManagerScreen(),
                ),
              ),
            ),
          ),
          const SectionHeader(title: 'Уведомления'),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                SwitchListTile(
                  value: settings.notify7Days,
                  onChanged: (value) => _update(
                    context,
                    settings.copyWith(notify7Days: value),
                  ),
                  title: const Text('За 7 дней'),
                ),
                SwitchListTile(
                  value: settings.notify3Days,
                  onChanged: (value) => _update(
                    context,
                    settings.copyWith(notify3Days: value),
                  ),
                  title: const Text('За 3 дня'),
                ),
                SwitchListTile(
                  value: settings.notify1Day,
                  onChanged: (value) => _update(
                    context,
                    settings.copyWith(notify1Day: value),
                  ),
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
              onChanged: (value) => _update(
                context,
                settings.copyWith(faceIdEnabled: value),
              ),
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
                DropdownMenuItem(
                  value: 'Europe/Moscow',
                  child: Text('Europe/Moscow'),
                ),
                DropdownMenuItem(
                  value: 'Europe/Berlin',
                  child: Text('Europe/Berlin'),
                ),
                DropdownMenuItem(
                  value: 'Asia/Almaty',
                  child: Text('Asia/Almaty'),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  _update(context, settings.copyWith(timezone: value));
                }
              },
            ),
          ),
          const SectionHeader(title: 'Настоящие уведомления'),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Приложение будет планировать системные уведомления о будущих списаниях по выбранным срокам выше.',
                  style: TextStyle(color: AppColors.muted),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: AppButton(
                    text: 'Включить и запланировать',
                    icon: Icons.notifications_active_outlined,
                    onPressed: () => _enableNotifications(context),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: AppButton(
                    text: 'Отправить тест',
                    icon: Icons.send_outlined,
                    isSecondary: true,
                    onPressed: () => _sendTestNotification(context),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: AppButton(
                    text: 'Показать запланированные',
                    icon: Icons.schedule_outlined,
                    isSecondary: true,
                    onPressed: () => _showPendingCount(context),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _update(BuildContext context, UserSettings settings) async {
    await AppStateScope.of(context, listen: false).updateSettings(settings);
  }

  void _cancelNameEditing() {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _isEditingName = false);
  }

  void _saveName(BuildContext context) {
    final newName = _nameController.text;

    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _isEditingName = false);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final app = AppStateScope.of(context, listen: false);
      app.updateDisplayName(newName);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Имя обновлено.')),
      );
    });
  }

  Future<void> _enableNotifications(BuildContext context) async {
    final app = AppStateScope.of(context, listen: false);
    final granted = await app.enableNotificationsAndReschedule();
    final count = granted ? await app.pendingNotificationCount() : 0;

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          granted
              ? 'Уведомления включены. Запланировано: $count.'
              : 'Уведомления не разрешены в системе.',
        ),
      ),
    );
  }

  Future<void> _sendTestNotification(BuildContext context) async {
    final app = AppStateScope.of(context, listen: false);
    final granted = await app.enableNotificationsAndReschedule();

    if (!granted) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Сначала разрешите уведомления в системе.')),
      );

      return;
    }

    await app.showTestNotification();

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Тестовое уведомление отправлено.')),
    );
  }

  Future<void> _showPendingCount(BuildContext context) async {
    final app = AppStateScope.of(context, listen: false);
    final count = await app.pendingNotificationCount();

    if (!context.mounted) return;

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Запланированные уведомления'),
        content: Text(
          count == 0
              ? 'Сейчас нет запланированных уведомлений. Проверьте, что уведомления включены и у активных подписок есть будущие даты списаний.'
              : 'Сейчас запланировано уведомлений: $count.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('ОК'),
          ),
        ],
      ),
    );
  }
}

class _ThemeModeSelector extends StatelessWidget {
  const _ThemeModeSelector({
    required this.value,
    required this.onChanged,
  });

  final ThemeMode value;
  final ValueChanged<ThemeMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _ThemeModeOption(
          title: 'Как в системе',
          subtitle: 'Приложение будет повторять тему устройства',
          icon: Icons.phone_iphone_rounded,
          selected: value == ThemeMode.system,
          onTap: () => onChanged(ThemeMode.system),
        ),
        const SizedBox(height: 10),
        _ThemeModeOption(
          title: 'Светлая',
          subtitle: 'Всегда использовать светлый интерфейс',
          icon: Icons.light_mode_rounded,
          selected: value == ThemeMode.light,
          onTap: () => onChanged(ThemeMode.light),
        ),
        const SizedBox(height: 10),
        _ThemeModeOption(
          title: 'Тёмная',
          subtitle: 'Всегда использовать тёмный интерфейс',
          icon: Icons.dark_mode_rounded,
          selected: value == ThemeMode.dark,
          onTap: () => onChanged(ThemeMode.dark),
        ),
      ],
    );
  }
}

class _ThemeModeOption extends StatelessWidget {
  const _ThemeModeOption({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final accentColor = theme.colorScheme.primary;

    final selectedBackground = accentColor.withValues(
      alpha: isDark ? 0.22 : 0.12,
    );

    final normalBackground = theme.colorScheme.surface;

    final borderColor = selected
        ? accentColor
        : theme.colorScheme.onSurface.withValues(alpha: isDark ? 0.16 : 0.10);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? selectedBackground : normalBackground,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: selected
                    ? accentColor
                    : theme.colorScheme.onSurface.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                icon,
                color: selected ? Colors.white : theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.58),
                    ),
                  ),
                ],
              ),
            ),
            AnimatedOpacity(
              duration: const Duration(milliseconds: 180),
              opacity: selected ? 1 : 0,
              child: Icon(
                Icons.check_circle_rounded,
                color: accentColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
