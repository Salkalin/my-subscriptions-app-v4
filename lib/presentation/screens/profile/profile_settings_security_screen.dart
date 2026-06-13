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
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
              child: Column(
                children: [
                  _ProfileSettingsActionRow(
                    icon: Icons.person_rounded,
                    iconBackgroundColor: const Color(0xFF2F6BFF),
                    iconColor: Colors.white,
                    title: 'Аккаунт',
                    subtitle: 'Номер, имя пользователя, профиль',
                    onTap: () => _open(context, const _ProfileAccountSettingsScreen()),
                  ),
                  const _ProfileSettingsDivider(),
                  _ProfileSettingsActionRow(
                    icon: Icons.notifications_rounded,
                    iconBackgroundColor: const Color(0xFFFF4F5F),
                    iconColor: Colors.white,
                    title: 'Уведомления',
                    subtitle: 'Push, email и напоминания о списаниях',
                    onTap: () => _openSettingsSection(
                      context,
                      title: 'Уведомления',
                      children: [_notificationsCard(context, settings)],
                    ),
                  ),
                  const _ProfileSettingsDivider(),
                  _ProfileSettingsActionRow(
                    icon: Icons.credit_card_rounded,
                    iconBackgroundColor: const Color(0xFF34C759),
                    iconColor: Colors.white,
                    title: 'Способы оплаты',
                    subtitle: 'Карты и будущие платежные методы',
                    onTap: () => _openSettingsSection(
                      context,
                      title: 'Способы оплаты',
                      children: [_paymentCard(context)],
                    ),
                  ),
                  const _ProfileSettingsDivider(),
                  _ProfileSettingsActionRow(
                    icon: Icons.palette_rounded,
                    iconBackgroundColor: const Color(0xFFAF52DE),
                    iconColor: Colors.white,
                    title: 'Внешний вид',
                    subtitle: 'Тема, оформление, цвет кнопок',
                    onTap: () => _openSettingsSection(
                      context,
                      title: 'Внешний вид',
                      children: [_appearanceCard(context, app)],
                    ),
                  ),
                  const _ProfileSettingsDivider(),
                  _ProfileSettingsActionRow(
                    icon: Icons.diamond_rounded,
                    iconBackgroundColor: const Color(0xFFFF9500),
                    iconColor: Colors.white,
                    title: 'Тарифы',
                    subtitle: _tariffTitle(settings.tariffPlan),
                    onTap: () => _open(context, const _TariffsScreen()),
                  ),
                  const _ProfileSettingsDivider(),
                  _ProfileSettingsActionRow(
                    icon: Icons.groups_rounded,
                    iconBackgroundColor: const Color(0xFF00BCD4),
                    iconColor: Colors.white,
                    title: 'Профили и семья',
                    subtitle: 'Профили, семья и совместные расходы',
                    onTap: () => _openSettingsSection(
                      context,
                      title: 'Профили и семья',
                      children: [_familyCard(context)],
                    ),
                  ),
                  const _ProfileSettingsDivider(),
                  _ProfileSettingsActionRow(
                    icon: Icons.visibility_rounded,
                    iconBackgroundColor: const Color(0xFF5E5CE6),
                    iconColor: Colors.white,
                    title: 'Приватность',
                    subtitle: 'Кто видит подписки, достижения и баллы',
                    onTap: () => _openSettingsSection(
                      context,
                      title: 'Приватность',
                      children: const [_PrivacyCard()],
                    ),
                  ),
                  const _ProfileSettingsDivider(),
                  _ProfileSettingsActionRow(
                    icon: Icons.lock_rounded,
                    iconBackgroundColor: const Color(0xFF30B7C8),
                    iconColor: Colors.white,
                    title: 'Безопасность',
                    subtitle: 'Пароль, вход и двухфакторная защита',
                    onTap: () => _openSettingsSection(
                      context,
                      title: 'Безопасность',
                      children: [_securityCard(context, app, settings)],
                    ),
                  ),
                  const _ProfileSettingsDivider(),
                  _ProfileSettingsActionRow(
                    icon: Icons.language_rounded,
                    iconBackgroundColor: const Color(0xFF8E8E93),
                    iconColor: Colors.white,
                    title: 'Язык',
                    subtitle: 'Русский',
                    onTap: () => _openSettingsSection(
                      context,
                      title: 'Язык',
                      children: [_languageCard(context)],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _ProfileSettingsCard(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
              child: _ProfileSettingsActionRow(
                icon: Icons.logout_rounded,
                iconBackgroundColor: const Color(0xFFFF4F5F),
                iconColor: Colors.white,
                title: 'Выйти из аккаунта',
                subtitle: '',
                danger: true,
                onTap: () => _confirmLogout(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openSettingsSection(
    BuildContext context, {
    required String title,
    required List<Widget> children,
  }) {
    _open(
      context,
      _ProfileSettingsSectionScreen(
        title: title,
        children: children,
      ),
    );
  }

  Widget _notificationsCard(BuildContext context, UserSettings settings) {
    return _ProfileSettingsCard(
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
          const _ProfileSettingsDivider(),
          _ProfileSettingsSwitchRow(
            title: 'Звук',
            subtitle: 'Звуковые уведомления от сервиса',
            value: settings.soundNotifications,
            onChanged: (value) => _updateSettings(
              context,
              settings.copyWith(soundNotifications: value),
            ),
          ),
        ],
      ),
    );
  }

  Widget _paymentCard(BuildContext context) {
    return _ProfileSettingsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _ProfileSettingsSectionTitle('Способы оплаты'),
          const SizedBox(height: 14),
          _ProfileSettingsActionRow(
            icon: Icons.credit_card_rounded,
            iconBackgroundColor: const Color(0xFF34C759),
            iconColor: Colors.white,
            title: 'Visa •• 4271',
            subtitle: 'Основная',
            onTap: () => _showPaymentInfo(context),
          ),
          const _ProfileSettingsDivider(),
          _ProfileSettingsActionRow(
            icon: Icons.add_rounded,
            iconBackgroundColor: const Color(0xFF2F6BFF),
            iconColor: Colors.white,
            title: 'Добавить способ',
            subtitle: 'Добавить карту для оплаты тарифов',
            onTap: () => _showAddPaymentMethod(context),
          ),
        ],
      ),
    );
  }

  Widget _appearanceCard(BuildContext context, AppController app) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ProfileSettingsCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _ProfileSettingsSectionTitle('Внешний вид'),
              const SizedBox(height: 14),
              _ProfileThemeModeRow(
                title: 'Светлая',
                subtitle: 'Всегда использовать светлую тему',
                icon: Icons.light_mode_rounded,
                iconBackgroundColor: const Color(0xFFFFCC00),
                iconColor: Colors.white,
                selected: app.themeMode != ThemeMode.dark,
                onTap: () => app.updateThemeMode(ThemeMode.light),
              ),
              const _ProfileSettingsDivider(),
              _ProfileThemeModeRow(
                title: 'Тёмная',
                subtitle: 'Всегда использовать тёмную тему',
                icon: Icons.dark_mode_rounded,
                iconBackgroundColor: const Color(0xFF5E5CE6),
                iconColor: Colors.white,
                selected: app.themeMode == ThemeMode.dark,
                onTap: () => app.updateThemeMode(ThemeMode.dark),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        const ThemeSettingsPanel(),
      ],
    );
  }

  Widget _tariffCard(BuildContext context, UserSettings settings) {
    return _ProfileSettingsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _ProfileSettingsSectionTitle('Тарифы'),
          const SizedBox(height: 14),
          _ProfileSettingsActionRow(
            icon: Icons.diamond_rounded,
            iconBackgroundColor: const Color(0xFFFF9500),
            iconColor: Colors.white,
            title: _tariffTitle(settings.tariffPlan),
            subtitle: 'Открыть тарифы и возможности',
            onTap: () => _open(context, const _TariffsScreen()),
          ),
        ],
      ),
    );
  }

  Widget _familyCard(BuildContext context) {
    return _ProfileSettingsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _ProfileSettingsSectionTitle('Профили и семья'),
          const SizedBox(height: 14),
          _ProfileSettingsActionRow(
            icon: Icons.person_rounded,
            iconBackgroundColor: const Color(0xFF2F6BFF),
            iconColor: Colors.white,
            title: 'Профили',
            subtitle: 'Добавление нескольких профилей',
            onTap: () => _open(context, const _MyProfilesSettingsScreen()),
          ),
          const _ProfileSettingsDivider(),
          _ProfileSettingsActionRow(
            icon: Icons.groups_rounded,
            iconBackgroundColor: const Color(0xFF00BCD4),
            iconColor: Colors.white,
            title: 'Семейный аккаунт',
            subtitle: 'Управление семьёй и тратами',
            onTap: () => _open(context, const _FamilyAccountSettingsScreen()),
          ),
        ],
      ),
    );
  }

  Widget _securityCard(
    BuildContext context,
    AppController app,
    UserSettings settings,
  ) {
    return _ProfileSettingsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _ProfileSettingsSectionTitle('Безопасность'),
          const SizedBox(height: 14),
          _ProfileSettingsActionRow(
            icon: Icons.key_rounded,
            iconBackgroundColor: const Color(0xFF30B7C8),
            iconColor: Colors.white,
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
          const _ProfileSettingsDivider(),
          _ProfileSettingsSwitchRow(
            title: 'Биометрия',
            subtitle: 'Вход по Face ID или отпечатку',
            value: settings.biometricEnabled,
            onChanged: (value) => app.updateBiometricEnabled(value),
            contentPadding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }

  Widget _languageCard(BuildContext context) {
    return _ProfileSettingsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _ProfileSettingsSectionTitle('Язык'),
          const SizedBox(height: 14),
          _ProfileSettingsActionRow(
            icon: Icons.language_rounded,
            iconBackgroundColor: const Color(0xFF8E8E93),
            iconColor: Colors.white,
            title: 'Русский',
            subtitle: 'Текущий язык приложения',
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Смена языка будет добавлена позже.')),
              );
            },
          ),
        ],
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
        return 'Author';
      case 'basic':
      default:
        return 'Базовый';
    }
  }
}


class _MyProfilesSettingsScreen extends StatefulWidget {
  const _MyProfilesSettingsScreen();

  @override
  State<_MyProfilesSettingsScreen> createState() => _MyProfilesSettingsScreenState();
}

class _MyProfilesSettingsScreenState extends State<_MyProfilesSettingsScreen> {
  bool _isProfilePickerExpanded = false;
  String _selectedProfileId = 'user';
  final List<_EditableProfileData> _customProfiles = [];
  final Set<String> _deletedBuiltInProfileIds = <String>{};
  final Map<String, bool> _pinProtectedProfiles = <String, bool>{
    'user': true,
    'kids': true,
  };

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final displayName = app.displayName?.trim();
    final profileName = displayName == null || displayName.isEmpty
        ? 'Пользователь'
        : displayName;
    final activeSubscriptions = app.subscriptions.where((item) => item.isActive).toList();
    final profiles = _allProfiles(profileName, activeSubscriptions);
    final profileData = profiles.firstWhere(
      (item) => item.id == _selectedProfileId,
      orElse: () => profiles.first,
    );
    final visibleSubscriptions = profileData.subscriptions;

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
                    'Мои профили',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: colorScheme.onSurface,
                      fontSize: 21,
                      height: 1.08,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.35,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _buildProfilePickerCard(context, profileData, profiles, colorScheme),
            const SizedBox(height: 8),
            _buildMonthSummaryCard(
              context,
              profileData,
              colorScheme,
            ),
            const SizedBox(height: 12),
            if (visibleSubscriptions.isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _buildEmptySubscriptionsCard(context, colorScheme),
              )
            else
              ...visibleSubscriptions.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _buildSubscriptionCard(context, item, colorScheme),
                ),
              ),
            const SizedBox(height: 14),
            Text(
              'УПРАВЛЕНИЕ ПРОФИЛЯМИ',
              style: TextStyle(
                color: colorScheme.onSurface.withValues(alpha: 0.46),
                fontSize: 12.5,
                height: 1.1,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 10),
            ...profiles.map((profile) {
              final isUser = profile.id == 'user';
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _buildManageProfileCard(
                  context,
                  profile: profile,
                  selected: _selectedProfileId == profile.id,
                  badge: isUser ? 'ОСНОВНОЙ' : null,
                ),
              );
            }),
            const SizedBox(height: 2),
            _buildAddProfileButton(context, colorScheme),
          ],
        ),
      ),
    );
  }

  Widget _buildProfilePickerCard(
    BuildContext context,
    _EditableProfileData currentProfile,
    List<_EditableProfileData> profiles,
    ColorScheme colorScheme,
  ) {
    final borderRadius = BorderRadius.circular(22);

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: borderRadius,
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.035),
            blurRadius: 14,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: () {
              setState(() {
                _isProfilePickerExpanded = !_isProfilePickerExpanded;
              });
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  _buildProfileSquareIcon(
                    icon: currentProfile.icon,
                    color: currentProfile.color,
                    size: 42,
                    radius: 13,
                    iconSize: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                currentProfile.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: colorScheme.onSurface,
                                  fontSize: 15.7,
                                  height: 1.06,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.25,
                                ),
                              ),
                            ),
                            if (_isPinProtected(currentProfile.id)) ...[
                              const SizedBox(width: 7),
                              _buildProfileBadge(
                                context,
                                'PIN',
                                icon: Icons.lock_rounded,
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          currentProfile.subtitle,
                          style: TextStyle(
                            color: colorScheme.onSurface.withValues(alpha: 0.46),
                            fontSize: 13.2,
                            height: 1.08,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    _isProfilePickerExpanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: colorScheme.onSurface.withValues(alpha: 0.45),
                    size: 27,
                  ),
                ],
              ),
            ),
          ),
          if (_isProfilePickerExpanded) ...[
            for (final profile in profiles) ...[
              _buildProfilePickerDivider(colorScheme),
              _buildExpandedProfilePickerRow(context, profile: profile),
            ],
            _buildProfilePickerDivider(colorScheme),
            InkWell(
              onTap: () {
                setState(() => _isProfilePickerExpanded = false);
                _showProfileMessage(context, 'Выберите нужный профиль ниже.');
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    Icon(
                      Icons.tune_rounded,
                      color: colorScheme.primary,
                      size: 24,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        'Управление профилями',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: colorScheme.primary,
                          fontSize: 15.5,
                          height: 1.05,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildExpandedProfilePickerRow(
    BuildContext context, {
    required _EditableProfileData profile,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final selected = _selectedProfileId == profile.id;

    return InkWell(
      onTap: () => _selectProfile(profile.id),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          children: [
            _buildProfileSquareIcon(
              icon: profile.icon,
              color: profile.color,
              size: 42,
              radius: 13,
              iconSize: 23,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      profile.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colorScheme.onSurface,
                        fontSize: 15.5,
                        height: 1.05,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.22,
                      ),
                    ),
                  ),
                  if (_isPinProtected(profile.id)) ...[
                    const SizedBox(width: 7),
                    _buildProfileBadge(
                      context,
                      'PIN',
                      icon: Icons.lock_rounded,
                    ),
                  ],
                ],
              ),
            ),
            if (selected)
              Icon(
                Icons.check_rounded,
                color: colorScheme.primary,
                size: 25,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfilePickerDivider(ColorScheme colorScheme) {
    return Container(
      height: 0.8,
      margin: const EdgeInsets.only(left: 68),
      color: colorScheme.outline.withValues(alpha: 0.12),
    );
  }

  Widget _buildProfileSquareIcon({
    required IconData icon,
    required Color color,
    double size = 44,
    double radius = 14,
    double iconSize = 24,
  }) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Icon(icon, color: Colors.white, size: iconSize),
    );
  }

  Widget _buildMonthSummaryCard(
    BuildContext context,
    _EditableProfileData profile,
    ColorScheme colorScheme,
  ) {
    return _ProfileSettingsCard(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 17),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Всего за месяц · ${profile.title}',
            style: TextStyle(
              color: colorScheme.onSurface.withValues(alpha: 0.50),
              fontSize: 13.2,
              height: 1.05,
              fontWeight: FontWeight.w500,
              letterSpacing: -0.08,
            ),
          ),
          const SizedBox(height: 9),
          Text(
            _formatMoney(profile.monthTotal),
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: 31,
              height: 0.95,
              fontWeight: FontWeight.w800,
              letterSpacing: -1.0,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildSmallSummaryValue(
                  colorScheme,
                  title: 'Подписок',
                  value: profile.subscriptions.length.toString(),
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                flex: 2,
                child: _buildSmallSummaryValue(
                  colorScheme,
                  title: 'Достижения',
                  value: profile.achievement,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSmallSummaryValue(
    ColorScheme colorScheme, {
    required String title,
    required String value,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: colorScheme.onSurface.withValues(alpha: 0.48),
            fontSize: 13.2,
            height: 1.05,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: colorScheme.onSurface,
            fontSize: 17.5,
            height: 1.04,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.25,
          ),
        ),
      ],
    );
  }

  Widget _buildSubscriptionCard(
    BuildContext context,
    Subscription item,
    ColorScheme colorScheme,
  ) {
    final iconData = _subscriptionIcon(item.category, item.title);
    final tileColor = Color(item.colorValue).withValues(alpha: 0.96);

    return _ProfileSettingsCard(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: tileColor,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(iconData, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              item.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: colorScheme.onSurface,
                fontSize: 15.5,
                height: 1.1,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.22,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            _formatMoney(item.price),
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: 15.5,
              height: 1,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.18,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptySubscriptionsCard(BuildContext context, ColorScheme colorScheme) {
    return _ProfileSettingsCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colorScheme.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              Icons.subscriptions_rounded,
              color: colorScheme.primary,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              'В этом профиле пока нет подписок',
              style: TextStyle(
                color: colorScheme.onSurface.withValues(alpha: 0.56),
                fontSize: 13.5,
                height: 1.12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildManageProfileCard(
    BuildContext context, {
    required _EditableProfileData profile,
    bool selected = false,
    String? badge,
    IconData? badgeIcon,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final accent = colorScheme.primary;

    return InkWell(
      onTap: () => _showManageProfileSheet(profile),
      borderRadius: BorderRadius.circular(22),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: selected ? accent : colorScheme.outline.withValues(alpha: 0.10),
            width: selected ? 1.2 : 0.8,
          ),
          boxShadow: [
            BoxShadow(
              color: colorScheme.shadow.withValues(alpha: 0.035),
              blurRadius: 14,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: profile.color,
                borderRadius: BorderRadius.circular(17),
              ),
              child: Icon(profile.icon, color: Colors.white, size: 26),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          profile.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: colorScheme.onSurface,
                            fontSize: 16.2,
                            height: 1.05,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.28,
                          ),
                        ),
                      ),
                      if (badge != null) ...[
                        const SizedBox(width: 7),
                        _buildProfileBadge(
                          context,
                          badge,
                          icon: badgeIcon,
                          filled: selected,
                        ),
                      ],
                      if (_isPinProtected(profile.id)) ...[
                        const SizedBox(width: 7),
                        _buildProfileBadge(
                          context,
                          'PIN',
                          icon: Icons.lock_rounded,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${profile.subscriptions.length} ${_subscriptionWord(profile.subscriptions.length)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: colorScheme.onSurface.withValues(alpha: 0.48),
                      fontSize: 13.5,
                      height: 1.08,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  _formatMoney(profile.monthTotal),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colorScheme.onSurface,
                    fontSize: 16.5,
                    height: 1.04,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.25,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'в месяц',
                  style: TextStyle(
                    color: colorScheme.onSurface.withValues(alpha: 0.46),
                    fontSize: 12.4,
                    height: 1,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileBadge(
    BuildContext context,
    String label, {
    IconData? icon,
    bool filled = false,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final color = filled ? colorScheme.primary : const Color(0xFF8B5CF6);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 10, color: color),
            const SizedBox(width: 3),
          ],
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 9.5,
              height: 1,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddProfileButton(BuildContext context, ColorScheme colorScheme) {
    return InkWell(
      onTap: _showAddProfileSheet,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 50,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: colorScheme.primary.withValues(alpha: 0.22),
            width: 1.1,
            strokeAlign: BorderSide.strokeAlignInside,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.add_rounded, color: colorScheme.primary, size: 21),
            const SizedBox(width: 9),
            Text(
              'Добавить профиль',
              style: TextStyle(
                color: colorScheme.primary,
                fontSize: 15.4,
                height: 1,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.18,
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<_EditableProfileData> _allProfiles(
    String profileName,
    List<Subscription> activeSubscriptions,
  ) {
    final profiles = <_EditableProfileData>[
      _profileDataFor('user', profileName, activeSubscriptions),
      _profileDataFor('family', profileName, activeSubscriptions),
      _profileDataFor('work', profileName, activeSubscriptions),
      _profileDataFor('kids', profileName, activeSubscriptions),
    ].where((profile) => !_deletedBuiltInProfileIds.contains(profile.id)).toList();

    profiles.addAll(_customProfiles);
    return profiles;
  }

  _EditableProfileData _profileDataFor(
    String id,
    String profileName,
    List<Subscription> activeSubscriptions,
  ) {
    final now = DateTime.now();
    Subscription demoSubscription({
      required String id,
      required String title,
      required String category,
      required double price,
      required int colorValue,
    }) {
      return Subscription(
        id: id,
        title: title,
        description: '',
        category: category,
        price: price,
        period: 'месяц',
        nextPaymentDate: now,
        isActive: true,
        colorValue: colorValue,
      );
    }

    switch (id) {
      case 'family':
        return _EditableProfileData(
          id: 'family',
          title: 'Семья',
          subtitle: 'Семейный профиль',
          icon: Icons.home_rounded,
          color: const Color(0xFF22B573),
          achievement: 'Общий бюджет',
          subscriptions: [
            demoSubscription(
              id: 'family-yandex',
              title: 'Яндекс Плюс',
              category: 'Развлечения',
              price: 399,
              colorValue: 0xFFFF3B30,
            ),
            demoSubscription(
              id: 'family-ivi',
              title: 'Иви',
              category: 'Кино',
              price: 599,
              colorValue: 0xFF7C3AED,
            ),
            demoSubscription(
              id: 'family-kinopoisk',
              title: 'Кинопоиск',
              category: 'Кино',
              price: 299,
              colorValue: 0xFFFF7A00,
            ),
            demoSubscription(
              id: 'family-music',
              title: 'Музыка',
              category: 'Музыка',
              price: 299,
              colorValue: 0xFF22B573,
            ),
            demoSubscription(
              id: 'family-cloud',
              title: 'Облако',
              category: 'Сервисы',
              price: 854,
              colorValue: 0xFF316BFF,
            ),
          ],
        );
      case 'work':
        return _EditableProfileData(
          id: 'work',
          title: 'Работа',
          subtitle: 'Отдельные подписки для работы',
          icon: Icons.work_rounded,
          color: const Color(0xFF6B7280),
          achievement: 'Фокус',
          subscriptions: [
            demoSubscription(
              id: 'work-chatgpt',
              title: 'ChatGPT Plus',
              category: 'AI и Софт',
              price: 990,
              colorValue: 0xFF10A37F,
            ),
            demoSubscription(
              id: 'work-figma',
              title: 'Figma',
              category: 'Софт',
              price: 260,
              colorValue: 0xFF6B7280,
            ),
          ],
        );
      case 'kids':
        return _EditableProfileData(
          id: 'kids',
          title: 'Дети',
          subtitle: 'Детский профиль с PIN',
          icon: Icons.child_care_rounded,
          color: const Color(0xFFE5900A),
          achievement: 'Безопасный режим',
          subscriptions: [
            demoSubscription(
              id: 'kids-education',
              title: 'Обучение для детей',
              category: 'Образование',
              price: 399,
              colorValue: 0xFFE5900A,
            ),
          ],
        );
      case 'user':
      default:
        final subscriptions = activeSubscriptions.isEmpty
            ? [
                demoSubscription(
                  id: 'user-spotify',
                  title: 'Spotify',
                  category: 'Музыка',
                  price: 199,
                  colorValue: 0xFF22B573,
                ),
                demoSubscription(
                  id: 'user-chatgpt',
                  title: 'ChatGPT Plus',
                  category: 'AI и Софт',
                  price: 1990,
                  colorValue: 0xFF10A37F,
                ),
                demoSubscription(
                  id: 'user-fitness',
                  title: 'Фитнес-Клуб',
                  category: 'Спорт',
                  price: 700,
                  colorValue: 0xFFE85D75,
                ),
              ]
            : activeSubscriptions;
        return _EditableProfileData(
          id: 'user',
          title: '$profileName (вы)',
          subtitle: 'Текущий профиль',
          icon: Icons.person_rounded,
          color: const Color(0xFF316BFF),
          achievement: 'Маг экономии',
          subscriptions: subscriptions,
        );
    }
  }

  Future<void> _selectProfile(String id) async {
    if (id != _selectedProfileId && _isPinProtected(id)) {
      final profile = _currentProfiles().firstWhere(
        (item) => item.id == id,
        orElse: () => _currentProfiles().first,
      );
      final unlocked = await _showPinUnlockSheet(profile);
      if (!unlocked || !mounted) return;
    }

    setState(() {
      _selectedProfileId = id;
      _isProfilePickerExpanded = false;
    });
  }

  Future<void> _showAddProfileSheet() async {
    final result = await showModalBottomSheet<_NewProfileDraft>(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const _AddProfileBottomSheet(),
    );

    if (result == null || !mounted) return;

    final profile = _EditableProfileData(
      id: 'custom-${DateTime.now().microsecondsSinceEpoch}',
      title: result.name,
      subtitle: result.pin.isEmpty ? 'Отдельный профиль' : 'Профиль с PIN',
      icon: result.icon,
      color: result.color,
      achievement: result.budget.isEmpty ? 'Новый профиль' : 'Лимит ${result.budget} ₽',
      subscriptions: const <Subscription>[],
    );

    setState(() {
      _customProfiles.add(profile);
      _pinProtectedProfiles[profile.id] = result.pin.isNotEmpty;
      _selectedProfileId = profile.id;
      _isProfilePickerExpanded = false;
    });
  }

  List<_EditableProfileData> _currentProfiles() {
    final app = AppStateScope.of(context, listen: false);
    final displayName = app.displayName?.trim();
    final profileName = displayName == null || displayName.isEmpty
        ? 'Пользователь'
        : displayName;
    final activeSubscriptions = app.subscriptions.where((item) => item.isActive).toList();
    return _allProfiles(profileName, activeSubscriptions);
  }

  bool _isPinProtected(String profileId) {
    return _pinProtectedProfiles[profileId] ?? false;
  }

  bool _isBuiltInProfile(String profileId) {
    return profileId == 'family' || profileId == 'work' || profileId == 'kids';
  }

  Future<void> _showManageProfileSheet(_EditableProfileData profile) async {
    final isMainProfile = profile.id == 'user';
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        bool pinEnabled = _isPinProtected(profile.id);
        return StatefulBuilder(
          builder: (context, setModalState) {
            final colorScheme = Theme.of(context).colorScheme;
            final bottomPadding = MediaQuery.of(context).viewInsets.bottom;
            return Padding(
              padding: EdgeInsets.only(bottom: bottomPadding),
              child: Container(
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
                ),
                padding: const EdgeInsets.fromLTRB(22, 10, 22, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: colorScheme.onSurface.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    const SizedBox(height: 13),
                    _buildProfileSquareIcon(
                      icon: profile.icon,
                      color: profile.color,
                      size: 76,
                      radius: 22,
                      iconSize: 42,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      profile.title,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colorScheme.onSurface,
                        fontSize: 22,
                        height: 1.05,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.45,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      isMainProfile
                          ? 'Основной профиль · нельзя удалить'
                          : 'Личный профиль',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: colorScheme.onSurface.withValues(alpha: 0.48),
                        fontSize: 14.5,
                        height: 1.1,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 13),
                    _buildProfileInfoRow(
                      context,
                      title: 'Подписок',
                      value: '${profile.subscriptions.length}',
                    ),
                    _buildProfileInfoRow(
                      context,
                      title: 'Траты за месяц',
                      value: _formatMoney(profile.monthTotal),
                    ),
                    _buildProfileInfoRow(
                      context,
                      title: 'Достижения',
                      value: profile.achievement,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Защита PIN-кодом',
                              style: TextStyle(
                                color: colorScheme.onSurface.withValues(alpha: 0.52),
                                fontSize: 15.5,
                                height: 1.1,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Transform.scale(
                            scale: 0.9,
                            child: Switch(
                              value: pinEnabled,
                              activeColor: Colors.white,
                              activeTrackColor: colorScheme.primary,
                              inactiveThumbColor: colorScheme.surface,
                              inactiveTrackColor: colorScheme.onSurface.withValues(alpha: 0.14),
                              onChanged: (value) async {
                                if (!value && pinEnabled) {
                                  final unlocked = await _showPinUnlockSheet(profile);
                                  if (!unlocked || !mounted) return;
                                }

                                if (!context.mounted) return;
                                setState(() => _pinProtectedProfiles[profile.id] = value);
                                setModalState(() => pinEnabled = value);
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (profile.id == _selectedProfileId)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.check_circle_rounded,
                            color: Color(0xFF22B573),
                            size: 18,
                          ),
                          const SizedBox(width: 7),
                          Text(
                            'Активный профиль',
                            style: TextStyle(
                              color: const Color(0xFF22B573),
                              fontSize: 15.5,
                              height: 1,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.16,
                            ),
                          ),
                        ],
                      )
                    else
                      _buildProfileSheetButton(
                        context,
                        title: 'Переключиться на этот профиль',
                        backgroundColor: colorScheme.primary,
                        foregroundColor: Colors.white,
                        icon: null,
                        onTap: () async {
                          Navigator.of(context).pop();
                          await _selectProfile(profile.id);
                        },
                      ),
                    if (!isMainProfile) ...[
                      const SizedBox(height: 10),
                      _buildProfileSheetButton(
                        context,
                        title: 'Удалить профиль',
                        backgroundColor: const Color(0xFFE85D75).withValues(alpha: 0.14),
                        foregroundColor: const Color(0xFFE85D75),
                        icon: Icons.delete_rounded,
                        onTap: () {
                          Navigator.of(context).pop();
                          _deleteProfile(profile.id);
                        },
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildProfileInfoRow(
    BuildContext context, {
    required String title,
    required String value,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 13),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: colorScheme.outline.withValues(alpha: 0.12),
            width: 0.8,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: colorScheme.onSurface.withValues(alpha: 0.50),
                fontSize: 15.5,
                height: 1.1,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: colorScheme.onSurface,
                fontSize: 15.5,
                height: 1.1,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.18,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileSheetButton(
    BuildContext context, {
    required String title,
    required Color backgroundColor,
    required Color foregroundColor,
    required VoidCallback onTap,
    IconData? icon,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 54,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, color: foregroundColor, size: 20),
              const SizedBox(width: 7),
            ],
            Text(
              title,
              style: TextStyle(
                color: foregroundColor,
                fontSize: 16,
                height: 1,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<bool> _showPinUnlockSheet(_EditableProfileData profile) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _ProfilePinUnlockSheet(profile: profile),
    );
    return result ?? false;
  }

  void _deleteProfile(String profileId) {
    if (profileId == 'user') return;
    setState(() {
      if (_isBuiltInProfile(profileId)) {
        _deletedBuiltInProfileIds.add(profileId);
      } else {
        _customProfiles.removeWhere((profile) => profile.id == profileId);
      }
      _pinProtectedProfiles.remove(profileId);
      if (_selectedProfileId == profileId) {
        _selectedProfileId = 'user';
      }
      _isProfilePickerExpanded = false;
    });
  }

  String _subscriptionWord(int count) {
    final mod10 = count % 10;
    final mod100 = count % 100;
    if (mod10 == 1 && mod100 != 11) return 'подписка';
    if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) {
      return 'подписки';
    }
    return 'подписок';
  }

  IconData _subscriptionIcon(String category, String title) {
    final value = '${category.toLowerCase()} ${title.toLowerCase()}';
    if (value.contains('спорт') || value.contains('фитнес')) return Icons.fitness_center_rounded;
    if (value.contains('музык') || value.contains('spotify')) return Icons.music_note_rounded;
    if (value.contains('ai') || value.contains('софт') || value.contains('chatgpt')) return Icons.smart_toy_rounded;
    if (value.contains('кино') || value.contains('видео') || value.contains('netflix')) return Icons.movie_rounded;
    return Icons.subscriptions_rounded;
  }

  static String _profileInitials(String value) {
    final parts = value.trim().split(RegExp(r'\s+')).where((item) => item.isNotEmpty).toList();
    if (parts.isEmpty) return 'П';
    return parts.take(2).map((item) => item.characters.first.toUpperCase()).join();
  }

  static String _formatMoney(double value) {
    final rounded = value.round();
    return '${rounded.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (match) => '${match[1]} ')} ₽';
  }

  void _showProfileMessage(BuildContext context, String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }
}

class _EditableProfileData {
  const _EditableProfileData({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.achievement,
    required this.subscriptions,
  });

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String achievement;
  final List<Subscription> subscriptions;

  double get monthTotal => subscriptions.fold<double>(
        0,
        (sum, item) => sum + item.price,
      );
}

class _NewProfileDraft {
  const _NewProfileDraft({
    required this.name,
    required this.icon,
    required this.color,
    required this.pin,
    required this.budget,
  });

  final String name;
  final IconData icon;
  final Color color;
  final String pin;
  final String budget;
}

class _ProfileIconOption {
  const _ProfileIconOption({
    required this.icon,
    required this.color,
  });

  final IconData icon;
  final Color color;
}

class _ProfilePinUnlockSheet extends StatefulWidget {
  const _ProfilePinUnlockSheet({required this.profile});

  final _EditableProfileData profile;

  @override
  State<_ProfilePinUnlockSheet> createState() => _ProfilePinUnlockSheetState();
}

class _ProfilePinUnlockSheetState extends State<_ProfilePinUnlockSheet> {
  final TextEditingController _pinController = TextEditingController();
  bool _hasError = false;

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomPadding),
      child: Container(
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        ),
        padding: const EdgeInsets.fromLTRB(22, 10, 22, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: colorScheme.onSurface.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            const SizedBox(height: 13),
            Container(
              width: 76,
              height: 76,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colorScheme.primary,
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Icon(Icons.lock_rounded, color: Colors.white, size: 42),
            ),
            const SizedBox(height: 16),
            Text(
              'Профиль защищён',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colorScheme.onSurface,
                fontSize: 22,
                height: 1.05,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.45,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Введите PIN-код для входа в «${widget.profile.title}»',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colorScheme.onSurface.withValues(alpha: 0.48),
                fontSize: 14.5,
                height: 1.12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 22),
            TextField(
              controller: _pinController,
              autofocus: true,
              textAlign: TextAlign.center,
              keyboardType: TextInputType.number,
              obscureText: true,
              maxLength: 4,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (_) {
                if (_hasError) setState(() => _hasError = false);
              },
              decoration: InputDecoration(
                counterText: '',
                hintText: '••••',
                filled: true,
                fillColor: colorScheme.surface,
                contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(
                    color: _hasError ? const Color(0xFFE85D75) : colorScheme.primary,
                    width: 1.2,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(
                    color: _hasError ? const Color(0xFFE85D75) : colorScheme.primary,
                    width: 1.2,
                  ),
                ),
              ),
              style: TextStyle(
                color: colorScheme.onSurface,
                fontSize: 24,
                height: 1,
                fontWeight: FontWeight.w700,
                letterSpacing: 8,
              ),
              onSubmitted: (_) => _tryUnlock(),
            ),
            if (_hasError) ...[
              const SizedBox(height: 8),
              const Text(
                'Неверный PIN-код',
                style: TextStyle(
                  color: Color(0xFFE85D75),
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
            const SizedBox(height: 13),
            InkWell(
              onTap: _tryUnlock,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                height: 50,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colorScheme.primary,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Text(
                  'Войти',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    height: 1,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _tryUnlock() {
    if (_pinController.text == '1234') {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() => _hasError = true);
  }
}

class _AddProfileBottomSheet extends StatefulWidget {
  const _AddProfileBottomSheet();

  @override
  State<_AddProfileBottomSheet> createState() => _AddProfileBottomSheetState();
}

class _AddProfileBottomSheetState extends State<_AddProfileBottomSheet> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _pinController = TextEditingController();
  final TextEditingController _budgetController = TextEditingController();
  int _selectedIconIndex = 0;

  static const List<_ProfileIconOption> _iconOptions = [
    _ProfileIconOption(icon: Icons.home_rounded, color: Color(0xFF316BFF)),
    _ProfileIconOption(icon: Icons.work_rounded, color: Color(0xFF6B7280)),
    _ProfileIconOption(icon: Icons.child_care_rounded, color: Color(0xFFE5900A)),
    _ProfileIconOption(icon: Icons.star_rounded, color: Color(0xFFE85D75)),
    _ProfileIconOption(icon: Icons.science_rounded, color: Color(0xFF8B3FE8)),
    _ProfileIconOption(icon: Icons.music_note_rounded, color: Color(0xFF22B573)),
  ];

  @override
  void initState() {
    super.initState();
    _nameController.addListener(_onInputChanged);
  }

  @override
  void dispose() {
    _nameController.removeListener(_onInputChanged);
    _nameController.dispose();
    _pinController.dispose();
    _budgetController.dispose();
    super.dispose();
  }

  void _onInputChanged() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final canCreate = _nameController.text.trim().isNotEmpty;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Material(
        color: Colors.transparent,
        child: Container(
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: colorScheme.onSurface.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 13),
                Text(
                  'Новый профиль',
                  style: TextStyle(
                    color: colorScheme.onSurface,
                    fontSize: 23,
                    height: 1.02,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.55,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Отдельное пространство для подписок',
                  style: TextStyle(
                    color: colorScheme.onSurface.withValues(alpha: 0.50),
                    fontSize: 14.0,
                    height: 1.08,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 22),
                _buildLabel(context, 'Название профиля'),
                const SizedBox(height: 8),
                _buildSheetTextField(
                  context,
                  controller: _nameController,
                  hintText: 'Например: Для мамы, Тест, Фитнес',
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 22),
                _buildLabel(context, 'Иконка и цвет'),
                const SizedBox(height: 11),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (var i = 0; i < _iconOptions.length; i++)
                        Padding(
                          padding: EdgeInsets.only(right: i == _iconOptions.length - 1 ? 0 : 10),
                          child: _buildIconOption(context, i),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 13),
                _buildLabel(context, 'PIN-код (опционально)'),
                const SizedBox(height: 8),
                _buildSheetTextField(
                  context,
                  controller: _pinController,
                  hintText: 'Защитить профиль',
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 22),
                _buildLabel(context, 'Лимит бюджета (опционально)'),
                const SizedBox(height: 8),
                _buildSheetTextField(
                  context,
                  controller: _budgetController,
                  hintText: 'Например: 500 ₽ / мес',
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: canCreate ? _createProfile : null,
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      backgroundColor: colorScheme.primary,
                      disabledBackgroundColor: colorScheme.primary.withValues(alpha: 0.38),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(17),
                      ),
                    ),
                    child: const Text(
                      'Создать профиль',
                      style: TextStyle(
                        fontSize: 16,
                        height: 1,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.25,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(BuildContext context, String text) {
    final colorScheme = Theme.of(context).colorScheme;
    return Text(
      text,
      style: TextStyle(
        color: colorScheme.onSurface,
        fontSize: 14.5,
        height: 1.1,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.18,
      ),
    );
  }

  Widget _buildSheetTextField(
    BuildContext context, {
    required TextEditingController controller,
    required String hintText,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      style: TextStyle(
        color: colorScheme.onSurface,
        fontSize: 15.6,
        fontWeight: FontWeight.w700,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(
          color: colorScheme.onSurface.withValues(alpha: 0.30),
          fontSize: 15.6,
          fontWeight: FontWeight.w700,
        ),
        filled: true,
        fillColor: colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(17),
          borderSide: BorderSide(
            color: colorScheme.outline.withValues(alpha: 0.12),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(17),
          borderSide: BorderSide(
            color: colorScheme.primary,
            width: 1.2,
          ),
        ),
      ),
    );
  }

  Widget _buildIconOption(BuildContext context, int index) {
    final option = _iconOptions[index];
    final selected = _selectedIconIndex == index;
    return InkWell(
      onTap: () => setState(() => _selectedIconIndex = index),
      borderRadius: BorderRadius.circular(17),
      child: Container(
        width: 54,
        height: 54,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: option.color,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(
            color: selected ? Theme.of(context).colorScheme.onSurface : Colors.transparent,
            width: selected ? 2.4 : 0,
          ),
        ),
        child: Icon(option.icon, color: Colors.white, size: 28),
      ),
    );
  }

  void _createProfile() {
    final option = _iconOptions[_selectedIconIndex];
    Navigator.of(context).pop(
      _NewProfileDraft(
        name: _nameController.text.trim(),
        icon: option.icon,
        color: option.color,
        pin: _pinController.text.trim(),
        budget: _budgetController.text.trim(),
      ),
    );
  }
}


class _FamilyAccountSettingsScreen extends StatefulWidget {
  const _FamilyAccountSettingsScreen();

  @override
  State<_FamilyAccountSettingsScreen> createState() => _FamilyAccountSettingsScreenState();
}

class _FamilyAccountSettingsScreenState extends State<_FamilyAccountSettingsScreen> {
  bool _anyoneCanInvite = false;
  bool _showEachOtherExpenses = true;
  bool _autoSplitPayments = true;
  String _familyLimit = '';

  late final List<_FamilyMemberData> _members = [
    const _FamilyMemberData(
      name: 'Иван',
      role: 'ВЛАДЕЛЕЦ',
      subtitle: '5 личных · 2 общих подписки',
      initials: 'И',
      color: Color(0xFF2F6BFF),
      email: 'ivan@example.com',
      personalSubscriptions: 5,
      sharedSubscriptions: 2,
      budgetContribution: '0 ₽',
      isOwner: true,
    ),
    const _FamilyMemberData(
      name: 'Мария',
      role: '',
      subtitle: '3 личных · 2 общих подписки',
      initials: 'М',
      color: Color(0xFFE95B78),
      email: 'maria@example.com',
      personalSubscriptions: 3,
      sharedSubscriptions: 2,
      budgetContribution: '0 ₽',
    ),
    const _FamilyMemberData(
      name: 'Алексей',
      role: 'МОДЕРАТОР',
      subtitle: '2 личных · 2 общих подписки',
      initials: 'А',
      color: Color(0xFF22AD72),
      email: 'alex@example.com',
      personalSubscriptions: 2,
      sharedSubscriptions: 2,
      budgetContribution: '0 ₽',
    ),
    const _FamilyMemberData(
      name: 'Елена',
      role: '',
      subtitle: '1 личных · 2 общих подписки',
      initials: 'Е',
      color: Color(0xFF8938E8),
      email: 'elena@example.com',
      personalSubscriptions: 1,
      sharedSubscriptions: 2,
      budgetContribution: '0 ₽',
    ),
  ];

  static const _sharedSubscriptions = [
    _FamilySubscriptionData(
      title: 'Netflix Premium',
      subtitle: 'Делится поровну · 324,75 ₽/чел',
      price: '1 299 ₽',
      icon: Icons.movie_creation_rounded,
      color: Color(0xFFF0081B),
    ),
    _FamilySubscriptionData(
      title: 'Spotify Family',
      subtitle: 'Оплачивает Иван',
      price: '399 ₽',
      icon: Icons.music_note_rounded,
      color: Color(0xFF20AD70),
    ),
    _FamilySubscriptionData(
      title: 'Яндекс.Плюс',
      subtitle: 'Оплачивает Мария',
      price: '449 ₽',
      icon: Icons.yard_rounded,
      color: Color(0xFFFF3131),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 28),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 0),
              child: Row(
                children: [
                  _RewardsBackButton(onTap: () => Navigator.of(context).maybePop()),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      'Семейный аккаунт',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colorScheme.onSurface,
                        fontSize: 21,
                        height: 1.05,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.55,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const _FamilyHeroCard(),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _FamilyActionButton(
                    title: 'Пригласить',
                    icon: Icons.person_add_alt_1_rounded,
                    filled: true,
                    onTap: _showFamilyInviteSheet,
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: _FamilyActionButton(
                    title: 'Настройки',
                    icon: Icons.settings_rounded,
                    filled: false,
                    onTap: _showFamilySettingsSheet,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const _FamilySectionLabel('УЧАСТНИКИ'),
            const SizedBox(height: 13),
            for (final member in _members) ...[
              _FamilyMemberCard(
                member: member,
                onTap: () => _showFamilyMemberSheet(member),
              ),
              const SizedBox(height: 12),
            ],
            const SizedBox(height: 16),
            const _FamilySectionLabel('ОБЩИЕ ПОДПИСКИ'),
            const SizedBox(height: 13),
            for (final subscription in _sharedSubscriptions) ...[
              _FamilySubscriptionCard(subscription: subscription),
              const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _showFamilyMemberSheet(_FamilyMemberData member) async {
    final result = await showModalBottomSheet<_FamilyMemberSheetResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.38),
      builder: (context) => _FamilyMemberSheet(member: member),
    );

    if (result == null || !mounted) return;

    if (result.removeMember) {
      if (member.isOwner) return;
      setState(() {
        _members.removeWhere((item) => item.name == member.name);
      });
      _showFamilyMessage(context, '${member.name} исключён из семьи.');
      return;
    }

    if (result.newRole != null) {
      setState(() {
        final index = _members.indexWhere((item) => item.name == member.name);
        if (index == -1) return;
        final updated = _members[index].copyWith(role: result.newRole);
        _members[index] = updated;
      });
      final isModerator = result.newRole == 'МОДЕРАТОР';
      _showFamilyMessage(
        context,
        isModerator
            ? '${member.name} теперь модератор.'
            : 'Права модератора сняты.',
      );
    }
  }

  Future<void> _showFamilyInviteSheet() async {
    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.38),
      builder: (context) => const _FamilyInviteSheet(),
    );

    if (result == null || !mounted) return;
    _showFamilyMessage(context, result);
  }

  Future<void> _showFamilySettingsSheet() async {
    final result = await showModalBottomSheet<_FamilySettingsResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.38),
      builder: (context) {
        return _FamilySettingsSheet(
          anyoneCanInvite: _anyoneCanInvite,
          showEachOtherExpenses: _showEachOtherExpenses,
          autoSplitPayments: _autoSplitPayments,
          limit: _familyLimit,
        );
      },
    );

    if (result == null) return;

    if (result.dissolveFamily) {
      if (!mounted) return;
      _showFamilyMessage(context, 'Семья распущена.');
      return;
    }

    setState(() {
      _anyoneCanInvite = result.anyoneCanInvite;
      _showEachOtherExpenses = result.showEachOtherExpenses;
      _autoSplitPayments = result.autoSplitPayments;
      _familyLimit = result.limit;
    });

    if (!mounted) return;
    _showFamilyMessage(context, 'Настройки семьи сохранены.');
  }

  void _showFamilyMessage(BuildContext context, String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }
}

class _FamilyInviteSheet extends StatefulWidget {
  const _FamilyInviteSheet();

  @override
  State<_FamilyInviteSheet> createState() => _FamilyInviteSheetState();
}

class _FamilyInviteSheetState extends State<_FamilyInviteSheet> {
  static const _inviteLink = 'subly.app/join/ivanovy-4f2a';
  final TextEditingController _emailController = TextEditingController();
  String? _errorText;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return AnimatedPadding(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: bottomInset),
      child: DraggableScrollableSheet(
        initialChildSize: 0.47,
        minChildSize: 0.34,
        maxChildSize: 0.70,
        expand: false,
        builder: (context, scrollController) {
          return Container(
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
            ),
            child: ListView(
              controller: scrollController,
              padding: const EdgeInsets.fromLTRB(22, 10, 22, 22),
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 5,
                    decoration: BoxDecoration(
                      color: colorScheme.onSurface.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(100),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  'Пригласить участника',
                  style: TextStyle(
                    color: colorScheme.onSurface,
                    fontSize: 22,
                    height: 1,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.7,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Добавьте члена семьи по email или ссылке',
                  style: TextStyle(
                    color: colorScheme.onSurface.withValues(alpha: 0.50),
                    fontSize: 13.5,
                    height: 1.12,
                    fontWeight: FontWeight.w500,
                    letterSpacing: -0.18,
                  ),
                ),
                const SizedBox(height: 22),
                _FamilyInviteLabel('Email участника'),
                const SizedBox(height: 10),
                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.done,
                  onChanged: (_) {
                    if (_errorText != null) setState(() => _errorText = null);
                  },
                  style: TextStyle(
                    color: colorScheme.onSurface,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.25,
                  ),
                  decoration: _familyInviteInputDecoration(
                    colorScheme,
                    hintText: 'name@example.com',
                    errorText: _errorText,
                  ),
                ),
                const SizedBox(height: 20),
                _FamilyInviteLabel('Или поделитесь ссылкой'),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 54,
                        alignment: Alignment.centerLeft,
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        decoration: BoxDecoration(
                          color: colorScheme.onSurface.withValues(alpha: 0.035),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: colorScheme.outline.withValues(alpha: 0.10)),
                        ),
                        child: Text(
                          _inviteLink,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: colorScheme.onSurface,
                            fontSize: 15.5,
                            height: 1,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.25,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    InkWell(
                      onTap: _copyLink,
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        width: 54,
                        height: 54,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFF2F6BFF),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.copy_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                _FamilyInvitePrimaryButton(
                  title: 'Отправить приглашение',
                  icon: Icons.send_rounded,
                  onTap: _sendInvite,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  InputDecoration _familyInviteInputDecoration(
    ColorScheme colorScheme, {
    required String hintText,
    String? errorText,
  }) {
    return InputDecoration(
      hintText: hintText,
      errorText: errorText,
      hintStyle: TextStyle(
        color: colorScheme.onSurface.withValues(alpha: 0.34),
        fontSize: 15.5,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.25,
      ),
      filled: true,
      fillColor: colorScheme.onSurface.withValues(alpha: 0.035),
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: colorScheme.outline.withValues(alpha: 0.10)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: colorScheme.outline.withValues(alpha: 0.10)),
      ),
      focusedBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
        borderSide: BorderSide(color: Color(0xFF2F6BFF), width: 1.3),
      ),
    );
  }

  void _copyLink() {
    Clipboard.setData(const ClipboardData(text: _inviteLink));
    Navigator.of(context).pop('Ссылка приглашения скопирована.');
  }

  void _sendInvite() {
    final email = _emailController.text.trim();

    if (email.isEmpty) {
      Navigator.of(context).pop('Ссылка приглашения готова к отправке.');
      return;
    }

    final isValidEmail = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
    if (!isValidEmail) {
      setState(() => _errorText = 'Введите корректный email');
      return;
    }

    Navigator.of(context).pop('Приглашение отправлено на $email.');
  }
}

class _FamilyInviteLabel extends StatelessWidget {
  const _FamilyInviteLabel(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: TextStyle(
        color: Theme.of(context).colorScheme.onSurface,
        fontSize: 15,
        height: 1.05,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.22,
      ),
    );
  }
}

class _FamilyInvitePrimaryButton extends StatelessWidget {
  const _FamilyInvitePrimaryButton({
    required this.title,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 50,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFF2F6BFF),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15.5,
                height: 1,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.25,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FamilySettingsResult {
  const _FamilySettingsResult({
    required this.anyoneCanInvite,
    required this.showEachOtherExpenses,
    required this.autoSplitPayments,
    required this.limit,
    this.dissolveFamily = false,
  });

  final bool anyoneCanInvite;
  final bool showEachOtherExpenses;
  final bool autoSplitPayments;
  final String limit;
  final bool dissolveFamily;
}

class _FamilySettingsSheet extends StatefulWidget {
  const _FamilySettingsSheet({
    required this.anyoneCanInvite,
    required this.showEachOtherExpenses,
    required this.autoSplitPayments,
    required this.limit,
  });

  final bool anyoneCanInvite;
  final bool showEachOtherExpenses;
  final bool autoSplitPayments;
  final String limit;

  @override
  State<_FamilySettingsSheet> createState() => _FamilySettingsSheetState();
}

class _FamilySettingsSheetState extends State<_FamilySettingsSheet> {
  late bool _anyoneCanInvite;
  late bool _showEachOtherExpenses;
  late bool _autoSplitPayments;
  late final TextEditingController _limitController;

  @override
  void initState() {
    super.initState();
    _anyoneCanInvite = widget.anyoneCanInvite;
    _showEachOtherExpenses = widget.showEachOtherExpenses;
    _autoSplitPayments = widget.autoSplitPayments;
    _limitController = TextEditingController(text: widget.limit);
  }

  @override
  void dispose() {
    _limitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return AnimatedPadding(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: bottomInset),
      child: DraggableScrollableSheet(
        initialChildSize: 0.62,
        minChildSize: 0.40,
        maxChildSize: 0.74,
        expand: false,
        builder: (context, scrollController) {
          return Container(
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
            ),
            child: ListView(
              controller: scrollController,
              padding: const EdgeInsets.fromLTRB(22, 10, 22, 22),
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 5,
                    decoration: BoxDecoration(
                      color: colorScheme.onSurface.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(100),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  'Настройки семьи',
                  style: TextStyle(
                    color: colorScheme.onSurface,
                    fontSize: 22,
                    height: 1,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.7,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Семья «Ивановы» · 4 участника',
                  style: TextStyle(
                    color: colorScheme.onSurface.withValues(alpha: 0.50),
                    fontSize: 13.5,
                    height: 1.12,
                    fontWeight: FontWeight.w500,
                    letterSpacing: -0.18,
                  ),
                ),
                const SizedBox(height: 20),
                _FamilySettingsSwitchTile(
                  title: 'Любой может приглашать',
                  subtitle: 'Не только владелец',
                  value: _anyoneCanInvite,
                  onChanged: (value) => setState(() => _anyoneCanInvite = value),
                ),
                _FamilySettingsDivider(colorScheme: colorScheme),
                _FamilySettingsSwitchTile(
                  title: 'Видеть траты друг друга',
                  subtitle: 'Суммы личных подписок',
                  value: _showEachOtherExpenses,
                  onChanged: (value) => setState(() => _showEachOtherExpenses = value),
                ),
                _FamilySettingsDivider(colorScheme: colorScheme),
                _FamilySettingsSwitchTile(
                  title: 'Авто-разделение платежей',
                  subtitle: 'Списывать долю автоматически',
                  value: _autoSplitPayments,
                  onChanged: (value) => setState(() => _autoSplitPayments = value),
                ),
                _FamilySettingsDivider(colorScheme: colorScheme),
                const SizedBox(height: 12),
                Text(
                  'Лимит на подписки (опционально)',
                  style: TextStyle(
                    color: colorScheme.onSurface,
                    fontSize: 15,
                    height: 1.05,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.22,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _limitController,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  style: TextStyle(
                    color: colorScheme.onSurface,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.25,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Например: 5 000 ₽ / мес',
                    hintStyle: TextStyle(
                      color: colorScheme.onSurface.withValues(alpha: 0.34),
                      fontSize: 15.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.25,
                    ),
                    filled: true,
                    fillColor: colorScheme.onSurface.withValues(alpha: 0.035),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: colorScheme.outline.withValues(alpha: 0.10)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: colorScheme.outline.withValues(alpha: 0.10)),
                    ),
                    focusedBorder: const OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(16)),
                      borderSide: BorderSide(color: Color(0xFF2F6BFF), width: 1.3),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                _FamilySettingsPrimaryButton(
                  title: 'Сохранить',
                  onTap: _save,
                ),
                const SizedBox(height: 12),
                _FamilySettingsDangerButton(
                  title: 'Распустить семью',
                  onTap: _dissolveFamily,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _save() {
    Navigator.of(context).pop(
      _FamilySettingsResult(
        anyoneCanInvite: _anyoneCanInvite,
        showEachOtherExpenses: _showEachOtherExpenses,
        autoSplitPayments: _autoSplitPayments,
        limit: _limitController.text.trim(),
      ),
    );
  }

  void _dissolveFamily() {
    Navigator.of(context).pop(
      _FamilySettingsResult(
        anyoneCanInvite: _anyoneCanInvite,
        showEachOtherExpenses: _showEachOtherExpenses,
        autoSplitPayments: _autoSplitPayments,
        limit: _limitController.text.trim(),
        dissolveFamily: true,
      ),
    );
  }
}

class _FamilySettingsSwitchTile extends StatelessWidget {
  const _FamilySettingsSwitchTile({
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

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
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
                    fontSize: 15,
                    height: 1.04,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.25,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colorScheme.onSurface.withValues(alpha: 0.50),
                    fontSize: 13,
                    height: 1.06,
                    fontWeight: FontWeight.w500,
                    letterSpacing: -0.12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Transform.scale(
            scale: 0.84,
            child: Switch(
              value: value,
              activeThumbColor: Colors.white,
              activeTrackColor: const Color(0xFF2F6BFF),
              inactiveThumbColor: Colors.white,
              inactiveTrackColor: colorScheme.onSurface.withValues(alpha: 0.16),
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}

class _FamilySettingsDivider extends StatelessWidget {
  const _FamilySettingsDivider({required this.colorScheme});

  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Divider(
        height: 1,
        thickness: 1,
        color: colorScheme.outline.withValues(alpha: 0.11),
      ),
    );
  }
}

class _FamilySettingsPrimaryButton extends StatelessWidget {
  const _FamilySettingsPrimaryButton({
    required this.title,
    required this.onTap,
  });

  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 50,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFF2F6BFF),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15.5,
            height: 1,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.25,
          ),
        ),
      ),
    );
  }
}

class _FamilySettingsDangerButton extends StatelessWidget {
  const _FamilySettingsDangerButton({
    required this.title,
    required this.onTap,
  });

  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 50,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFFE95B78).withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.groups_rounded, color: Color(0xFFE95B78), size: 18),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(
                color: Color(0xFFE95B78),
                fontSize: 15,
                height: 1,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.22,
              ),
            ),
          ],
        ),
      ),
    );
  }
}


class _FamilyMemberSheetResult {
  const _FamilyMemberSheetResult({
    this.newRole,
    this.removeMember = false,
  });

  final String? newRole;
  final bool removeMember;
}

class _FamilyMemberSheet extends StatelessWidget {
  const _FamilyMemberSheet({required this.member});

  final _FamilyMemberData member;

  bool get _isModerator => member.role == 'МОДЕРАТОР';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final titleRole = member.role.isEmpty ? 'участник' : member.role.toLowerCase();

    return DraggableScrollableSheet(
      initialChildSize: member.isOwner ? 0.40 : 0.52,
      minChildSize: 0.30,
      maxChildSize: 0.60,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: ListView(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 16),
            children: [
              Center(
                child: Container(
                  width: 46,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colorScheme.onSurface.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Center(
                child: Container(
                  width: 60,
                  height: 60,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: member.color,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(
                    member.initials,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 27,
                      height: 1,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                member.name,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: colorScheme.onSurface,
                  fontSize: 20.2,
                  height: 1.05,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.35,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                member.email,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: colorScheme.onSurface.withValues(alpha: 0.48),
                  fontSize: 13.5,
                  height: 1.1,
                  fontWeight: FontWeight.w500,
                  letterSpacing: -0.22,
                ),
              ),
              const SizedBox(height: 16),
              _FamilyMemberInfoRow(label: 'Роль', value: titleRole),
              _FamilyMemberInfoDivider(colorScheme: colorScheme),
              _FamilyMemberInfoRow(
                label: 'Личные подписки',
                value: '${member.personalSubscriptions} (скрыты)',
              ),
              _FamilyMemberInfoDivider(colorScheme: colorScheme),
              _FamilyMemberInfoRow(
                label: 'Общие подписки',
                value: '${member.sharedSubscriptions}',
              ),
              _FamilyMemberInfoDivider(colorScheme: colorScheme),
              _FamilyMemberInfoRow(
                label: 'Внесено в бюджет',
                value: member.budgetContribution,
              ),
              const SizedBox(height: 16),
              if (member.isOwner)
                const _FamilyOwnerStatus()
              else ...[
                _FamilyMemberPrimaryAction(
                  title: _isModerator ? 'Снять права модератора' : 'Назначить модератором',
                  onTap: () {
                    Navigator.of(context).pop(
                      _FamilyMemberSheetResult(
                        newRole: _isModerator ? '' : 'МОДЕРАТОР',
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),
                _FamilyMemberDangerAction(
                  title: 'Исключить из семьи',
                  onTap: () {
                    Navigator.of(context).pop(
                      const _FamilyMemberSheetResult(removeMember: true),
                    );
                  },
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _FamilyMemberInfoRow extends StatelessWidget {
  const _FamilyMemberInfoRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.2),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: colorScheme.onSurface.withValues(alpha: 0.48),
                fontSize: 13.7,
                height: 1.1,
                fontWeight: FontWeight.w400,
                letterSpacing: -0.25,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Flexible(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: colorScheme.onSurface,
                fontSize: 14.0,
                height: 1.1,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.22,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FamilyMemberInfoDivider extends StatelessWidget {
  const _FamilyMemberInfoDivider({required this.colorScheme});

  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 1,
      color: colorScheme.outline.withValues(alpha: 0.12),
    );
  }
}

class _FamilyOwnerStatus extends StatelessWidget {
  const _FamilyOwnerStatus();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: const [
        Icon(Icons.workspace_premium_rounded, color: Color(0xFF2F6BFF), size: 16),
        SizedBox(width: 6),
        Text(
          'Владелец семьи',
          style: TextStyle(
            color: Color(0xFF2F6BFF),
            fontSize: 14.4,
            height: 1,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
          ),
        ),
      ],
    );
  }
}

class _FamilyMemberPrimaryAction extends StatelessWidget {
  const _FamilyMemberPrimaryAction({
    required this.title,
    required this.onTap,
  });

  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFF2F6BFF),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14.0,
            height: 1,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.25,
          ),
        ),
      ),
    );
  }
}

class _FamilyMemberDangerAction extends StatelessWidget {
  const _FamilyMemberDangerAction({
    required this.title,
    required this.onTap,
  });

  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFFE95B78).withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.person_remove_rounded, color: Color(0xFFE95B78), size: 18),
            const SizedBox(width: 7),
            Flexible(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFFE95B78),
                  fontSize: 15.0,
                  height: 1,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.22,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FamilyHeroCard extends StatelessWidget {
  const _FamilyHeroCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2F6BFF), Color(0xFF5A87FF)],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Семья «Ивановы»',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              height: 1,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.55,
            ),
          ),
          const SizedBox(height: 9),
          Text(
            '4 участника · 3 общих подписки',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.88),
              fontSize: 13.2,
              height: 1.05,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.25,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Flexible(
                child: Text(
                  '3 240 ₽',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    height: 0.95,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -1.0,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '/ мес',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.88),
                    fontSize: 13.5,
                    height: 1,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.25,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          SizedBox(
            height: 36,
            child: Stack(
              clipBehavior: Clip.none,
              children: const [
                Positioned(left: 0, child: _FamilyAvatarCircle(initials: 'И', color: Color(0xFF2F6BFF))),
                Positioned(left: 27, child: _FamilyAvatarCircle(initials: 'М', color: Color(0xFFE95B78))),
                Positioned(left: 54, child: _FamilyAvatarCircle(initials: 'А', color: Color(0xFF22AD72))),
                Positioned(left: 81, child: _FamilyAvatarCircle(initials: 'Е', color: Color(0xFF8938E8))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FamilyAvatarCircle extends StatelessWidget {
  const _FamilyAvatarCircle({
    required this.initials,
    required this.color,
  });

  final String initials;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 1.8),
      ),
      child: Text(
        initials,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          height: 1,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _FamilyActionButton extends StatelessWidget {
  const _FamilyActionButton({
    required this.title,
    required this.icon,
    required this.filled,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final background = filled ? const Color(0xFF2F6BFF) : colorScheme.surface;
    final foreground = filled ? Colors.white : colorScheme.onSurface;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 50,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: filled ? Colors.transparent : colorScheme.outline.withValues(alpha: 0.09),
          ),
          boxShadow: [
            if (!filled)
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: foreground, size: 18),
            const SizedBox(width: 7),
            Flexible(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: foreground,
                  fontSize: 13.7,
                  height: 1,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.22,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FamilySectionLabel extends StatelessWidget {
  const _FamilySectionLabel(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(left: 12),
      child: Text(
        title,
        style: TextStyle(
          color: colorScheme.onSurface.withValues(alpha: 0.48),
          fontSize: 13.4,
          height: 1,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.35,
        ),
      ),
    );
  }
}

class _FamilyMemberData {
  const _FamilyMemberData({
    required this.name,
    required this.role,
    required this.subtitle,
    required this.initials,
    required this.color,
    required this.email,
    required this.personalSubscriptions,
    required this.sharedSubscriptions,
    required this.budgetContribution,
    this.isOwner = false,
  });

  final String name;
  final String role;
  final String subtitle;
  final String initials;
  final Color color;
  final String email;
  final int personalSubscriptions;
  final int sharedSubscriptions;
  final String budgetContribution;
  final bool isOwner;

  _FamilyMemberData copyWith({String? role}) {
    return _FamilyMemberData(
      name: name,
      role: role ?? this.role,
      subtitle: subtitle,
      initials: initials,
      color: color,
      email: email,
      personalSubscriptions: personalSubscriptions,
      sharedSubscriptions: sharedSubscriptions,
      budgetContribution: budgetContribution,
      isOwner: isOwner,
    );
  }
}

class _FamilySubscriptionData {
  const _FamilySubscriptionData({
    required this.title,
    required this.subtitle,
    required this.price,
    required this.icon,
    required this.color,
  });

  final String title;
  final String subtitle;
  final String price;
  final IconData icon;
  final Color color;
}

class _FamilyMemberCard extends StatelessWidget {
  const _FamilyMemberCard({
    required this.member,
    required this.onTap,
  });

  final _FamilyMemberData member;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: colorScheme.outline.withValues(alpha: 0.10), width: 0.8),
          boxShadow: [
            BoxShadow(
              color: colorScheme.shadow.withValues(alpha: 0.035),
              blurRadius: 14,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: member.color,
                borderRadius: BorderRadius.circular(17),
              ),
              child: Text(
                member.initials,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  height: 1,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          member.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: colorScheme.onSurface,
                            fontSize: 16.2,
                            height: 1.05,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.28,
                          ),
                        ),
                      ),
                      if (member.role.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        _FamilyRoleBadge(member.role),
                      ],
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    member.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: colorScheme.onSurface.withValues(alpha: 0.48),
                      fontSize: 13.5,
                      height: 1.08,
                      fontWeight: FontWeight.w500,
                      letterSpacing: -0.08,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Icon(
              Icons.chevron_right_rounded,
              color: colorScheme.onSurface.withValues(alpha: 0.24),
              size: 28,
            ),
          ],
        ),
      ),
    );
  }
}

class _FamilyRoleBadge extends StatelessWidget {
  const _FamilyRoleBadge(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: colorScheme.onSurface.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        title,
        style: TextStyle(
          color: colorScheme.onSurface.withValues(alpha: 0.48),
          fontSize: 9.5,
          height: 1,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.1,
        ),
      ),
    );
  }
}

class _FamilySubscriptionCard extends StatelessWidget {
  const _FamilySubscriptionCard({required this.subscription});

  final _FamilySubscriptionData subscription;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: colorScheme.outline.withValues(alpha: 0.10), width: 0.8),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.035),
            blurRadius: 14,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: subscription.color,
              borderRadius: BorderRadius.circular(17),
            ),
            child: Icon(subscription.icon, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  subscription.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colorScheme.onSurface,
                    fontSize: 16.2,
                    height: 1.05,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.28,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  subscription.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colorScheme.onSurface.withValues(alpha: 0.48),
                    fontSize: 13.5,
                    height: 1.08,
                    fontWeight: FontWeight.w500,
                    letterSpacing: -0.08,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            subscription.price,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: 16.5,
              height: 1.04,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.25,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileAccountTile extends StatelessWidget {
  const _ProfileAccountTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.selected = false,
    this.iconBackgroundColor,
    this.iconColor,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool selected;
  final Color? iconBackgroundColor;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: iconBackgroundColor ??
                    (selected
                        ? colorScheme.onSurface
                        : colorScheme.onSurface.withValues(alpha: 0.045)),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                icon,
                size: 21,
                color: iconColor ?? (selected ? colorScheme.surface : colorScheme.onSurface),
              ),
            ),
            const SizedBox(width: 13),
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
                      fontWeight: FontWeight.w600,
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
                      fontSize: 13,
                      height: 1.1,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              selected ? Icons.check_circle_rounded : Icons.chevron_right_rounded,
              color: colorScheme.onSurface.withValues(alpha: selected ? 1 : 0.36),
              size: selected ? 22 : 24,
            ),
          ],
        ),
      ),
    );
  }
}

class _FamilyFilledButton extends StatelessWidget {
  const _FamilyFilledButton({
    required this.title,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 46,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: colorScheme.onSurface,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: colorScheme.surface, size: 18),
            const SizedBox(width: 7),
            Text(
              title,
              style: TextStyle(
                color: colorScheme.surface,
                fontSize: 13.5,
                height: 1,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FamilyOutlineButton extends StatelessWidget {
  const _FamilyOutlineButton({
    required this.title,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 46,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: colorScheme.onSurface.withValues(alpha: 0.055),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: colorScheme.onSurface.withValues(alpha: 0.08),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: colorScheme.onSurface, size: 18),
            const SizedBox(width: 7),
            Text(
              title,
              style: TextStyle(
                color: colorScheme.onSurface,
                fontSize: 13.5,
                height: 1,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FamilyMemberTile extends StatelessWidget {
  const _FamilyMemberTile({
    required this.name,
    required this.role,
    required this.initials,
  });

  final String name;
  final String role;
  final String initials;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colorScheme.onSurface.withValues(alpha: 0.055),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              initials,
              style: TextStyle(
                color: colorScheme.onSurface,
                fontSize: 15,
                height: 1,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colorScheme.onSurface,
                    fontSize: 15.8,
                    height: 1.08,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.18,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  role,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colorScheme.onSurface.withValues(alpha: 0.50),
                    fontSize: 13,
                    height: 1.1,
                    fontWeight: FontWeight.w400,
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

class _SharedSubscriptionTile extends StatelessWidget {
  const _SharedSubscriptionTile({
    required this.title,
    required this.subtitle,
    required this.price,
  });

  final String title;
  final String subtitle;
  final String price;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colorScheme.onSurface.withValues(alpha: 0.055),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              Icons.subscriptions_rounded,
              color: colorScheme.onSurface,
              size: 20,
            ),
          ),
          const SizedBox(width: 13),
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
                    fontWeight: FontWeight.w600,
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
                    fontSize: 13,
                    height: 1.1,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            price,
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: 13.4,
              height: 1,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.1,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileSettingsSectionScreen extends StatelessWidget {
  const _ProfileSettingsSectionScreen({
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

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
              children: [
                _RewardsBackButton(onTap: () => Navigator.of(context).maybePop()),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    title,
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
            for (final child in children) ...[
              child,
              const SizedBox(height: 14),
            ],
          ],
        ),
      ),
    );
  }
}

class _ProfileSettingsCard extends StatelessWidget {
  const _ProfileSettingsCard({
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(20, 22, 20, 18),
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      borderRadius: 28,
      shadowBlurRadius: 18,
      shadowOffset: const Offset(0, 8),
      padding: padding,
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
    this.iconBackgroundColor,
    this.iconColor,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool danger;
  final Color? iconBackgroundColor;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final dangerColor = const Color(0xFFE53E3E);
    final textColor = danger ? dangerColor : colorScheme.onSurface;
    final resolvedIconColor = danger ? dangerColor : (iconColor ?? colorScheme.onSurface);
    final iconBackground = danger
        ? dangerColor.withValues(alpha: 0.14)
        : (iconBackgroundColor ?? colorScheme.onSurface.withValues(alpha: 0.045));
    final muted = colorScheme.onSurface.withValues(alpha: 0.50);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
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
              child: Icon(icon, color: resolvedIconColor, size: 20),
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
    this.iconBackgroundColor,
    this.iconColor,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  final Color? iconBackgroundColor;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: iconBackgroundColor ??
                    (selected
                        ? colorScheme.onSurface
                        : colorScheme.onSurface.withValues(alpha: 0.045)),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(
                icon,
                color: iconColor ?? (selected ? colorScheme.surface : colorScheme.onSurface),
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
        title: 'Author',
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
            const SizedBox(height: 13),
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
