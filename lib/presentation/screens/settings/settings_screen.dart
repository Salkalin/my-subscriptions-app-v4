import 'package:flutter/material.dart';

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

enum _SettingsSection {
  account,
  appearance,
  categories,
  notifications,
  security,
  timezone,
  systemNotifications,
  language,
}

class _SettingsScreenState extends State<SettingsScreen> {
  final TextEditingController _nameController = TextEditingController();
  bool _isEditingName = false;
  _SettingsSection? _activeSection;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final settings = app.settings;

    if (_activeSection != null) {
      return _buildSectionScaffold(context, app, settings, _activeSection!);
    }

    return _buildMainSettingsScreen(context, app, settings);
  }

  Widget _buildMainSettingsScreen(
    BuildContext context,
    dynamic app,
    UserSettings settings,
  ) {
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
                _SettingsBackButton(onTap: () => Navigator.of(context).maybePop()),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    'Настройки',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: colorScheme.onSurface,
                      fontSize: 28,
                      height: 1.08,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.65,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            _SettingsCard(
              child: Column(
                children: [
                  _SettingsActionRow(
                    icon: Icons.person_rounded,
                    title: 'Аккаунт',
                    subtitle: 'Имя пользователя, профиль',
                    onTap: () => _openSection(_SettingsSection.account),
                  ),
                  const _SettingsDivider(),
                  _SettingsActionRow(
                    icon: Icons.palette_outlined,
                    title: 'Внешний вид',
                    subtitle: 'Тема, цвет, оформление',
                    onTap: () => _openSection(_SettingsSection.appearance),
                  ),
                  const _SettingsDivider(),
                  _SettingsActionRow(
                    icon: Icons.folder_rounded,
                    title: 'Категории',
                    subtitle: 'Управление категориями подписок',
                    onTap: () => _openSection(_SettingsSection.categories),
                  ),
                  const _SettingsDivider(),
                  _SettingsActionRow(
                    icon: Icons.notifications_rounded,
                    title: 'Уведомления',
                    subtitle: 'Напоминания о списаниях',
                    onTap: () => _openSection(_SettingsSection.notifications),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _SettingsCard(
              child: Column(
                children: [
                  _SettingsActionRow(
                    icon: Icons.lock_rounded,
                    title: 'Безопасность',
                    subtitle: 'Face ID и защита входа',
                    onTap: () => _openSection(_SettingsSection.security),
                  ),
                  const _SettingsDivider(),
                  _SettingsActionRow(
                    icon: Icons.public_rounded,
                    title: 'Часовой пояс',
                    subtitle: settings.timezone,
                    onTap: () => _openSection(_SettingsSection.timezone),
                  ),
                  const _SettingsDivider(),
                  _SettingsActionRow(
                    icon: Icons.notifications_active_outlined,
                    title: 'Системные уведомления',
                    subtitle: 'Планирование, тест и список',
                    onTap: () => _openSection(_SettingsSection.systemNotifications),
                  ),
                  const _SettingsDivider(),
                  _SettingsActionRow(
                    icon: Icons.language_rounded,
                    title: 'Язык',
                    subtitle: 'Русский',
                    onTap: () => _openSection(_SettingsSection.language),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionScaffold(
    BuildContext context,
    dynamic app,
    UserSettings settings,
    _SettingsSection section,
  ) {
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
                _SettingsBackButton(onTap: _closeSection),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    _sectionTitle(section),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: colorScheme.onSurface,
                      fontSize: 24,
                      height: 1.08,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.55,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            ..._sectionChildren(context, app, settings, section),
          ],
        ),
      ),
    );
  }

  List<Widget> _sectionChildren(
    BuildContext context,
    dynamic app,
    UserSettings settings,
    _SettingsSection section,
  ) {
    switch (section) {
      case _SettingsSection.account:
        return _accountSection(context, app);
      case _SettingsSection.appearance:
        return _appearanceSection(context, app);
      case _SettingsSection.categories:
        return _categoriesSection(context, app);
      case _SettingsSection.notifications:
        return _notificationsSection(context, settings);
      case _SettingsSection.security:
        return _securitySection(context, settings);
      case _SettingsSection.timezone:
        return _timezoneSection(context, settings);
      case _SettingsSection.systemNotifications:
        return _systemNotificationsSection(context);
      case _SettingsSection.language:
        return _languageSection(context);
    }
  }

  List<Widget> _accountSection(BuildContext context, dynamic app) {
    final displayName = app.displayName?.trim();
    final profileName = displayName == null || displayName.isEmpty
        ? 'Пользователь'
        : displayName;

    return [
      _SettingsCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SettingsSectionTitle('Профиль'),
            const SizedBox(height: 14),
            if (_isEditingName)
              _NameEditContent(
                controller: _nameController,
                onCancel: _cancelNameEditing,
                onSave: () => _saveName(context),
              )
            else
              _SettingsActionRow(
                icon: Icons.person_rounded,
                title: profileName,
                subtitle: 'Имя отображается на главной странице',
                trailingIcon: Icons.edit_rounded,
                onTap: () {
                  _nameController.text = displayName ?? '';
                  setState(() => _isEditingName = true);
                },
              ),
          ],
        ),
      ),
    ];
  }

  List<Widget> _appearanceSection(BuildContext context, dynamic app) {
    return [
      _SettingsCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SettingsSectionTitle('Тема приложения'),
            const SizedBox(height: 14),
            _ThemeModeSelector(
              value: app.themeMode,
              onChanged: app.updateThemeMode,
            ),
            const _SettingsDivider(),
            _SettingsActionRow(
              icon: Icons.palette_outlined,
              title: 'Настройка темы',
              subtitle: 'Цвет иконок, кнопок и переключателей',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const ThemeSettingsScreen(),
                ),
              ),
            ),
          ],
        ),
      ),
    ];
  }

  List<Widget> _categoriesSection(BuildContext context, dynamic app) {
    return [
      _SettingsCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SettingsSectionTitle('Категории подписок'),
            const SizedBox(height: 14),
            _SettingsActionRow(
              icon: Icons.folder_rounded,
              title: 'Категории подписок',
              subtitle: '${app.categories.length} категорий',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const CategoryManagerScreen(),
                ),
              ),
            ),
          ],
        ),
      ),
    ];
  }

  List<Widget> _notificationsSection(
    BuildContext context,
    UserSettings settings,
  ) {
    return [
      _SettingsCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SettingsSectionTitle('Напоминания о списаниях'),
            const SizedBox(height: 14),
            _SettingsSwitchRow(
              title: 'За 7 дней',
              subtitle: '',
              value: settings.notify7Days,
              onChanged: (value) => _update(
                context,
                settings.copyWith(notify7Days: value),
              ),
            ),
            const _SettingsDivider(),
            _SettingsSwitchRow(
              title: 'За 3 дня',
              subtitle: '',
              value: settings.notify3Days,
              onChanged: (value) => _update(
                context,
                settings.copyWith(notify3Days: value),
              ),
            ),
            const _SettingsDivider(),
            _SettingsSwitchRow(
              title: 'За 1 день',
              subtitle: '',
              value: settings.notify1Day,
              onChanged: (value) => _update(
                context,
                settings.copyWith(notify1Day: value),
              ),
            ),
          ],
        ),
      ),
    ];
  }

  List<Widget> _securitySection(BuildContext context, UserSettings settings) {
    return [
      _SettingsCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SettingsSectionTitle('Защита входа'),
            const SizedBox(height: 14),
            _SettingsSwitchRow(
              title: 'Face ID',
              subtitle: 'Заглушка для MVP',
              value: settings.faceIdEnabled,
              onChanged: (value) => _update(
                context,
                settings.copyWith(faceIdEnabled: value),
              ),
            ),
          ],
        ),
      ),
    ];
  }

  List<Widget> _timezoneSection(BuildContext context, UserSettings settings) {
    return [
      _SettingsCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SettingsSectionTitle('Регион и время'),
            const SizedBox(height: 14),
            _TimezoneSelector(
              value: settings.timezone,
              onChanged: (value) {
                if (value != null) {
                  _update(context, settings.copyWith(timezone: value));
                }
              },
            ),
          ],
        ),
      ),
    ];
  }

  List<Widget> _systemNotificationsSection(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return [
      _SettingsCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SettingsSectionTitle('Настоящие уведомления'),
            const SizedBox(height: 12),
            Text(
              'Приложение будет планировать системные уведомления о будущих списаниях по выбранным срокам выше.',
              style: TextStyle(
                color: colorScheme.onSurface.withValues(alpha: 0.50),
                fontSize: 13.2,
                height: 1.24,
                fontWeight: FontWeight.w400,
                letterSpacing: -0.05,
              ),
            ),
            const SizedBox(height: 16),
            _SettingsPrimaryButton(
              text: 'Включить и запланировать',
              icon: Icons.notifications_active_outlined,
              onPressed: () => _enableNotifications(context),
            ),
            const SizedBox(height: 10),
            _SettingsSecondaryButton(
              text: 'Отправить тест',
              icon: Icons.send_outlined,
              onPressed: () => _sendTestNotification(context),
            ),
            const SizedBox(height: 10),
            _SettingsSecondaryButton(
              text: 'Показать запланированные',
              icon: Icons.schedule_outlined,
              onPressed: () => _showPendingCount(context),
            ),
          ],
        ),
      ),
    ];
  }

  List<Widget> _languageSection(BuildContext context) {
    return [
      _SettingsCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            _SettingsSectionTitle('Язык приложения'),
            SizedBox(height: 14),
            _SettingsInfoRow(
              icon: Icons.language_rounded,
              title: 'Русский',
              subtitle: 'Текущий язык интерфейса',
            ),
          ],
        ),
      ),
    ];
  }

  String _sectionTitle(_SettingsSection section) {
    switch (section) {
      case _SettingsSection.account:
        return 'Аккаунт';
      case _SettingsSection.appearance:
        return 'Внешний вид';
      case _SettingsSection.categories:
        return 'Категории';
      case _SettingsSection.notifications:
        return 'Уведомления';
      case _SettingsSection.security:
        return 'Безопасность';
      case _SettingsSection.timezone:
        return 'Часовой пояс';
      case _SettingsSection.systemNotifications:
        return 'Системные уведомления';
      case _SettingsSection.language:
        return 'Язык';
    }
  }

  void _openSection(_SettingsSection section) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _activeSection = section);
  }

  void _closeSection() {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _activeSection = null;
      _isEditingName = false;
    });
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

class _SettingsBackButton extends StatelessWidget {
  const _SettingsBackButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 52,
        height: 52,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: colorScheme.surface,
          shape: BoxShape.circle,
          border: Border.all(
            color: colorScheme.onSurface.withValues(alpha: 0.10),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.035),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Icon(
          Icons.arrow_back_rounded,
          color: colorScheme.onSurface,
          size: 26,
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      borderRadius: 28,
      shadowBlurRadius: 18,
      shadowOffset: const Offset(0, 8),
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
      child: child,
    );
  }
}

class _SettingsSectionTitle extends StatelessWidget {
  const _SettingsSectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Text(
      title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        color: colorScheme.onSurface,
        fontSize: 17.5,
        height: 1.08,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.35,
      ),
    );
  }
}

class _SettingsActionRow extends StatelessWidget {
  const _SettingsActionRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailingIcon = Icons.chevron_right_rounded,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final IconData trailingIcon;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final muted = colorScheme.onSurface.withValues(alpha: 0.50);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colorScheme.onSurface.withValues(alpha: 0.045),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, color: colorScheme.onSurface, size: 20),
            ),
            const SizedBox(width: 14),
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
                      fontSize: 15.8,
                      height: 1.08,
                      fontWeight: FontWeight.w500,
                      letterSpacing: -0.18,
                    ),
                  ),
                  if (subtitle.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: muted,
                        fontSize: 13.2,
                        height: 1.1,
                        fontWeight: FontWeight.w400,
                        letterSpacing: -0.05,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Icon(
              trailingIcon,
              color: colorScheme.onSurface.withValues(alpha: 0.40),
              size: 24,
            ),
          ],
        ),
      ),
    );
  }
}


class _SettingsInfoRow extends StatelessWidget {
  const _SettingsInfoRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final muted = colorScheme.onSurface.withValues(alpha: 0.50);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colorScheme.onSurface.withValues(alpha: 0.045),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: colorScheme.onSurface, size: 20),
          ),
          const SizedBox(width: 14),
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
                    fontSize: 15.8,
                    height: 1.08,
                    fontWeight: FontWeight.w500,
                    letterSpacing: -0.18,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: muted,
                    fontSize: 13.2,
                    height: 1.1,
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

class _SettingsSwitchRow extends StatelessWidget {
  const _SettingsSwitchRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final muted = colorScheme.onSurface.withValues(alpha: 0.50);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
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
                    fontSize: 15.8,
                    height: 1.1,
                    fontWeight: FontWeight.w500,
                    letterSpacing: -0.18,
                  ),
                ),
                if (subtitle.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: muted,
                      fontSize: 13.2,
                      height: 1.1,
                      fontWeight: FontWeight.w400,
                      letterSpacing: -0.05,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          Transform.scale(
            scale: 0.88,
            child: Switch(
              value: value,
              activeColor: colorScheme.surface,
              activeTrackColor: colorScheme.onSurface,
              inactiveThumbColor: colorScheme.surface,
              inactiveTrackColor: colorScheme.onSurface.withValues(alpha: 0.12),
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsDivider extends StatelessWidget {
  const _SettingsDivider();

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 1,
      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.10),
    );
  }
}

class _NameEditContent extends StatelessWidget {
  const _NameEditContent({
    required this.controller,
    required this.onCancel,
    required this.onSave,
  });

  final TextEditingController controller;
  final VoidCallback onCancel;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: controller,
          textInputAction: TextInputAction.done,
          textCapitalization: TextCapitalization.words,
          style: TextStyle(
            color: colorScheme.onSurface,
            fontSize: 15.8,
            fontWeight: FontWeight.w500,
            letterSpacing: -0.18,
          ),
          decoration: InputDecoration(
            labelText: 'Как к Вам обращаться',
            hintText: 'Укажите новое имя',
            filled: true,
            fillColor: colorScheme.onSurface.withValues(alpha: 0.045),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide(
                color: colorScheme.onSurface.withValues(alpha: 0.10),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide(
                color: colorScheme.onSurface.withValues(alpha: 0.10),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide(
                color: colorScheme.primary.withValues(alpha: 0.75),
              ),
            ),
          ),
          onSubmitted: (_) => onSave(),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _SettingsSecondaryButton(
                text: 'Отмена',
                icon: Icons.close_rounded,
                onPressed: onCancel,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _SettingsPrimaryButton(
                text: 'Сохранить',
                icon: Icons.check_rounded,
                onPressed: onSave,
              ),
            ),
          ],
        ),
      ],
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
        const _SettingsDivider(),
        _ThemeModeOption(
          title: 'Светлая',
          subtitle: 'Всегда использовать светлый интерфейс',
          icon: Icons.light_mode_rounded,
          selected: value == ThemeMode.light,
          onTap: () => onChanged(ThemeMode.light),
        ),
        const _SettingsDivider(),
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
    final colorScheme = Theme.of(context).colorScheme;
    final muted = colorScheme.onSurface.withValues(alpha: 0.50);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected
                    ? colorScheme.onSurface
                    : colorScheme.onSurface.withValues(alpha: 0.045),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(
                icon,
                color: selected ? colorScheme.surface : colorScheme.onSurface,
                size: 20,
              ),
            ),
            const SizedBox(width: 14),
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
                      fontSize: 15.8,
                      height: 1.08,
                      fontWeight: FontWeight.w500,
                      letterSpacing: -0.18,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: muted,
                      fontSize: 13.2,
                      height: 1.1,
                      fontWeight: FontWeight.w400,
                      letterSpacing: -0.05,
                    ),
                  ),
                ],
              ),
            ),
            AnimatedScale(
              scale: selected ? 1 : 0.72,
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutBack,
              child: AnimatedOpacity(
                opacity: selected ? 1 : 0,
                duration: const Duration(milliseconds: 180),
                child: Icon(
                  Icons.check_circle_rounded,
                  color: colorScheme.onSurface,
                  size: 22,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimezoneSelector extends StatelessWidget {
  const _TimezoneSelector({
    required this.value,
    required this.onChanged,
  });

  final String value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return DropdownButtonFormField<String>(
      initialValue: value,
      decoration: InputDecoration(
        labelText: 'Часовой пояс',
        filled: true,
        fillColor: colorScheme.onSurface.withValues(alpha: 0.045),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(
            color: colorScheme.onSurface.withValues(alpha: 0.10),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(
            color: colorScheme.onSurface.withValues(alpha: 0.10),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(
            color: colorScheme.primary.withValues(alpha: 0.75),
          ),
        ),
      ),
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
      onChanged: onChanged,
    );
  }
}

class _SettingsPrimaryButton extends StatelessWidget {
  const _SettingsPrimaryButton({
    required this.text,
    required this.icon,
    required this.onPressed,
  });

  final String text;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      height: 46,
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: colorScheme.onSurface,
          foregroundColor: colorScheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontSize: 14.4,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.18,
          ),
        ),
        icon: Icon(icon, size: 18),
        label: Text(text),
      ),
    );
  }
}

class _SettingsSecondaryButton extends StatelessWidget {
  const _SettingsSecondaryButton({
    required this.text,
    required this.icon,
    required this.onPressed,
  });

  final String text;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      height: 46,
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: colorScheme.onSurface,
          side: BorderSide(
            color: colorScheme.onSurface.withValues(alpha: 0.12),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontSize: 14.4,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.18,
          ),
        ),
        icon: Icon(icon, size: 18),
        label: Text(text),
      ),
    );
  }
}
