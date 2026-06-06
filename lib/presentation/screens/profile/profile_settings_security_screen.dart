part of 'profile_screen.dart';

class _ProfileSettingsSecurityScreen extends StatelessWidget {
  const _ProfileSettingsSecurityScreen();

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final settings = app.settings;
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
                _RewardsBackButton(onTap: () => Navigator.of(context).maybePop()),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    'Настройки',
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
            const SizedBox(height: 22),
            _ProfileSettingsCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _ProfileSettingsSectionTitle('Уведомления'),
                  const SizedBox(height: 14),
                  _ProfileSettingsSwitchRow(
                    title: 'Push-уведомления',
                    subtitle: 'На устройство',
                    value: settings.notify7Days,
                    onChanged: (value) => _updateSettings(
                      context,
                      settings.copyWith(notify7Days: value),
                    ),
                  ),
                  const _ProfileSettingsDivider(),
                  _ProfileSettingsSwitchRow(
                    title: 'Email-рассылка',
                    subtitle: 'Раз в неделю',
                    value: settings.notify3Days,
                    onChanged: (value) => _updateSettings(
                      context,
                      settings.copyWith(notify3Days: value),
                    ),
                  ),
                  const _ProfileSettingsDivider(),
                  _ProfileSettingsSwitchRow(
                    title: 'Напоминания о списании',
                    subtitle: 'За 2 дня',
                    value: settings.notify1Day,
                    onChanged: (value) => _updateSettings(
                      context,
                      settings.copyWith(notify1Day: value),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _ProfileSettingsCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _ProfileSettingsSectionTitle('Способы оплаты'),
                  const SizedBox(height: 14),
                  _ProfileSettingsActionRow(
                    icon: Icons.credit_card_rounded,
                    title: 'Visa •• 4271',
                    subtitle: 'Основная',
                    onTap: () => _showPaymentInfo(context),
                  ),
                  const _ProfileSettingsDivider(),
                  _ProfileSettingsActionRow(
                    icon: Icons.add_rounded,
                    title: 'Добавить способ',
                    subtitle: 'Добавить карту для оплаты тарифов',
                    onTap: () => _showAddPaymentMethod(context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _ProfileSettingsCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _ProfileSettingsSectionTitle('Внешний вид'),
                  const SizedBox(height: 14),
                  _ProfileThemeModeRow(
                    title: 'Как в системе',
                    subtitle: 'Приложение повторяет тему устройства',
                    icon: Icons.phone_iphone_rounded,
                    selected: app.themeMode == ThemeMode.system,
                    onTap: () => app.updateThemeMode(ThemeMode.system),
                  ),
                  const _ProfileSettingsDivider(),
                  _ProfileThemeModeRow(
                    title: 'Светлая',
                    subtitle: 'Всегда использовать светлую тему',
                    icon: Icons.light_mode_rounded,
                    selected: app.themeMode == ThemeMode.light,
                    onTap: () => app.updateThemeMode(ThemeMode.light),
                  ),
                  const _ProfileSettingsDivider(),
                  _ProfileThemeModeRow(
                    title: 'Тёмная',
                    subtitle: 'Всегда использовать тёмную тему',
                    icon: Icons.dark_mode_rounded,
                    selected: app.themeMode == ThemeMode.dark,
                    onTap: () => app.updateThemeMode(ThemeMode.dark),
                  ),
                  const _ProfileSettingsDivider(),
                  _ProfileSettingsActionRow(
                    icon: Icons.palette_outlined,
                    title: 'Настройка темы',
                    subtitle: 'Цвет кнопок, иконок и фона',
                    onTap: () => _open(context, const ThemeSettingsScreen()),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _ProfileSettingsCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _ProfileSettingsSectionTitle('Тарифы'),
                  const SizedBox(height: 14),
                  _ProfileSettingsActionRow(
                    icon: Icons.workspace_premium_rounded,
                    title: _tariffTitle(settings.tariffPlan),
                    subtitle: 'Открыть тарифы и возможности',
                    onTap: () => _open(context, const _TariffsScreen()),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _ProfileSettingsCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _ProfileSettingsSectionTitle('Профили и семья'),
                  const SizedBox(height: 14),
                  _ProfileSettingsActionRow(
                    icon: Icons.badge_rounded,
                    title: 'Профили',
                    subtitle: 'Добавление нескольких профилей',
                    onTap: () => _showProfilesStub(context),
                  ),
                  const _ProfileSettingsDivider(),
                  _ProfileSettingsActionRow(
                    icon: Icons.family_restroom_rounded,
                    title: 'Семейный аккаунт',
                    subtitle: 'Управление семьёй и тратами',
                    onTap: () => _showFamilyStub(context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _ProfileSettingsCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _ProfileSettingsSectionTitle('Безопасность'),
                  const SizedBox(height: 14),
                  _ProfileSettingsActionRow(
                    icon: Icons.key_rounded,
                    title: 'Сменить пароль',
                    subtitle: 'Код входа из 6 цифр',
                    onTap: () => _showChangePasscodeDialog(context),
                  ),
                  const SizedBox(height: 4),
                  _ProfileSettingsSwitchRow(
                    title: 'Двухфакторная аутентификация',
                    subtitle: 'Через SMS',
                    value: settings.faceIdEnabled,
                    onChanged: (value) => app.updateTwoFactorEnabled(value),
                    contentPadding: EdgeInsets.zero,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _ProfileSettingsCard(
              child: Column(
                children: [
                  _ProfileSettingsActionRow(
                    icon: Icons.logout_rounded,
                    title: 'Выйти из аккаунта',
                    subtitle: '',
                    onTap: () => _confirmLogout(context),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _updateSettings(BuildContext context, UserSettings settings) async {
    await AppStateScope.of(context, listen: false).updateSettings(settings);
  }

  void _showPaymentInfo(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Основной способ оплаты выбран.')),
    );
  }

  void _showAddPaymentMethod(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Добавление карты будет подключено к платёжному шлюзу.')),
    );
  }

  void _showProfilesStub(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Несколько профилей будут доступны на Premium.')),
    );
  }

  void _showFamilyStub(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Семейный аккаунт будет доступен на Premium.')),
    );
  }

  Future<void> _showChangePasscodeDialog(BuildContext context) async {
    final result = await showDialog<_PasscodeChangeData>(
      context: context,
      builder: (_) => const _ChangePasscodeDialog(),
    );
    if (result == null || !context.mounted) return;

    final ok = await AppStateScope.of(context, listen: false).changeAuthPasscode(
      currentPasscode: result.currentPasscode,
      newPasscode: result.newPasscode,
    );
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok ? 'Код входа обновлён.' : 'Проверьте текущий код и новый код из 6 цифр.',
        ),
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Выйти из аккаунта?'),
        content: const Text('Локальные данные будут очищены.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Выйти'),
          ),
        ],
      ),
    );

    if (ok == true && context.mounted) {
      final app = AppStateScope.of(context, listen: false);
      final navigator = Navigator.of(context, rootNavigator: true);

      navigator.popUntil((route) => route.isFirst);
      await app.logout();
    }
  }

  String _tariffTitle(String plan) {
    switch (plan) {
      case 'pro':
        return 'PRO';
      case 'premium':
        return 'Premium';
      case 'business':
        return 'Business';
      case 'basic':
      default:
        return 'Базовый';
    }
  }
}

class _ProfileSettingsCard extends StatelessWidget {
  const _ProfileSettingsCard({required this.child});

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

class _ProfileSettingsSectionTitle extends StatelessWidget {
  const _ProfileSettingsSectionTitle(this.title);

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

class _ProfileSettingsSwitchRow extends StatelessWidget {
  const _ProfileSettingsSwitchRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    this.contentPadding = const EdgeInsets.symmetric(vertical: 8),
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final EdgeInsets contentPadding;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final muted = colorScheme.onSurface.withValues(alpha: 0.50);

    return Padding(
      padding: contentPadding,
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

class _ProfileSettingsActionRow extends StatelessWidget {
  const _ProfileSettingsActionRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final dangerColor = const Color(0xFFE53E3E);
    final textColor = danger ? dangerColor : colorScheme.onSurface;
    final iconColor = danger ? dangerColor : colorScheme.onSurface;
    final iconBackground = danger
        ? dangerColor.withValues(alpha: 0.14)
        : colorScheme.onSurface.withValues(alpha: 0.045);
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
                color: iconBackground,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, color: iconColor, size: 20),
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
                      color: textColor,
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
              Icons.chevron_right_rounded,
              color: colorScheme.onSurface.withValues(alpha: 0.40),
              size: 24,
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileSettingsDivider extends StatelessWidget {
  const _ProfileSettingsDivider();

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 1,
      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.10),
    );
  }
}


class _ProfileThemeModeRow extends StatelessWidget {
  const _ProfileThemeModeRow({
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
                      color: colorScheme.onSurface.withValues(alpha: 0.50),
                      fontSize: 13.2,
                      height: 1.1,
                      fontWeight: FontWeight.w400,
                      letterSpacing: -0.05,
                    ),
                  ),
                ],
              ),
            ),
            if (selected)
              Icon(
                Icons.check_circle_rounded,
                color: colorScheme.onSurface,
                size: 22,
              ),
          ],
        ),
      ),
    );
  }
}

class _PasscodeChangeData {
  const _PasscodeChangeData({
    required this.currentPasscode,
    required this.newPasscode,
  });

  final String currentPasscode;
  final String newPasscode;
}

class _ChangePasscodeDialog extends StatefulWidget {
  const _ChangePasscodeDialog();

  @override
  State<_ChangePasscodeDialog> createState() => _ChangePasscodeDialogState();
}

class _ChangePasscodeDialogState extends State<_ChangePasscodeDialog> {
  final TextEditingController _currentController = TextEditingController();
  final TextEditingController _newController = TextEditingController();

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Сменить пароль'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _currentController,
            keyboardType: TextInputType.number,
            maxLength: 6,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Текущий код',
              counterText: '',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _newController,
            keyboardType: TextInputType.number,
            maxLength: 6,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Новый код',
              counterText: '',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Отмена'),
        ),
        TextButton(
          onPressed: () {
            Navigator.pop(
              context,
              _PasscodeChangeData(
                currentPasscode: _currentController.text,
                newPasscode: _newController.text,
              ),
            );
          },
          child: const Text('Сохранить'),
        ),
      ],
    );
  }
}

class _TariffsScreen extends StatelessWidget {
  const _TariffsScreen();

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final theme = Theme.of(context);

    final tariffs = const [
      _TariffData(
        id: 'basic',
        title: 'Базовый',
        price: 'Бесплатно',
        subtitle: 'Для тех, кто любит контролировать бюджет',
        features: [
          'Ручное добавление подписок',
          'Напоминания о списаниях',
          'Базовая статистика расходов',
          'Базовые достижения',
          'Светлая и тёмная темы',
          'Кэшбэк баллами за приглашённых друзей',
        ],
      ),
      _TariffData(
        id: 'pro',
        title: 'PRO',
        price: '199 ₽ / мес.',
        subtitle: 'Управление подписками без головной боли',
        features: [
          'Всё из тарифа «Базовый»',
          'Аналитика',
          'Кастомизация темы и иконок приложения',
          'Настройки приватности в профиле',
          'Создание челленджей по достижениям',
          'Экспорт данных',
          'Кэшбэк 3% реальными деньгами по реферальной ссылке',
        ],
      ),
      _TariffData(
        id: 'premium',
        title: 'Premium',
        price: '799 ₽ / мес.',
        subtitle: 'Для тех, кто привык к большему',
        features: [
          'Всё из тарифа «PRO»',
          'Семейный доступ — до 5 аккаунтов',
          'Эксклюзивные достижения',
          'Умные рекомендации по экономии',
          'Расширенная аналитика с AI инструментами',
          'Возможность добавлять несколько профилей',
          'Закрытый канал с создателями сервиса',
          'Кэшбэк 10% реальными деньгами по реферальной ссылке',
        ],
      ),
      _TariffData(
        id: 'business',
        title: 'Business',
        price: '1999 ₽ / мес.',
        subtitle: 'Инструмент, который приносит деньги',
        features: [
          'Доступно только ИП или самозанятым',
          'Всё из тарифа «Premium»',
          'Создание и продажа своих подписок',
          'Моментальный вывод денежных средств',
          'Публикации в общей ленте',
          'Рекламные инструменты для продвижения блога',
          'Уникальное оформление профиля блога',
          'Персональный менеджер',
          'Кэшбэк 20% реальными деньгами по реферальной ссылке',
        ],
      ),
    ];

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            Row(
              children: [
                _RewardsBackButton(onTap: () => Navigator.of(context).maybePop()),
                const SizedBox(width: 14),
                Text(
                  'Тарифы',
                  style: TextStyle(
                    color: theme.colorScheme.onSurface,
                    fontSize: 20,
                    height: 1.08,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.35,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            for (final tariff in tariffs) ...[
              _TariffCard(
                data: tariff,
                selected: app.settings.tariffPlan == tariff.id,
                onSelect: () => app.updateTariffPlan(tariff.id),
              ),
              const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );
  }
}

class _TariffData {
  const _TariffData({
    required this.id,
    required this.title,
    required this.price,
    required this.subtitle,
    required this.features,
  });

  final String id;
  final String title;
  final String price;
  final String subtitle;
  final List<String> features;
}

class _TariffCard extends StatelessWidget {
  const _TariffCard({
    required this.data,
    required this.selected,
    required this.onSelect,
  });

  final _TariffData data;
  final bool selected;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AppCard(
      borderRadius: 28,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.title,
                      style: TextStyle(
                        color: colorScheme.onSurface,
                        fontSize: 20,
                        height: 1.05,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.35,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      data.price,
                      style: TextStyle(
                        color: colorScheme.primary,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              if (selected)
                Icon(Icons.check_circle_rounded, color: colorScheme.primary),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            data.subtitle,
            style: TextStyle(
              color: colorScheme.onSurface.withValues(alpha: 0.58),
              fontSize: 14,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          ...data.features.map(
            (feature) => Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.check_rounded, size: 17, color: colorScheme.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      feature,
                      style: TextStyle(
                        color: colorScheme.onSurface.withValues(alpha: 0.78),
                        fontSize: 13.3,
                        height: 1.22,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: selected ? null : onSelect,
              child: Text(selected ? 'Текущий тариф' : 'Выбрать тариф'),
            ),
          ),
        ],
      ),
    );
  }
}
