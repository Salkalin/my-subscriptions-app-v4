import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../providers/app_controller.dart';
import '../../providers/app_state_scope.dart';

class ThemeSettingsScreen extends StatefulWidget {
  const ThemeSettingsScreen({super.key});

  @override
  State<ThemeSettingsScreen> createState() => _ThemeSettingsScreenState();
}

class _ThemeSettingsScreenState extends State<ThemeSettingsScreen> {
  Color? _localAccentColor;
  double? _localBackgroundHue;
  Color? _previousAccentColor;
  Color? _previousBackgroundColor;

  static const List<_ThemeAccentPreset> _accentPresets = [
    _ThemeAccentPreset('Оранжевый', AppColors.orange),
    _ThemeAccentPreset('Фиолетовый', Color(0xFF7C5CFF)),
    _ThemeAccentPreset('Синий', Color(0xFF2F80ED)),
    _ThemeAccentPreset('Бирюзовый', Color(0xFF00B894)),
    _ThemeAccentPreset('Розовый', Color(0xFFE84393)),
    _ThemeAccentPreset('Красный', Color(0xFFE53935)),
    _ThemeAccentPreset('Лайм', Color(0xFF8BC34A)),
    _ThemeAccentPreset('Графит', Color(0xFF111111)),
  ];

  static const List<_ThemeBackgroundPreset> _backgroundPresets = [
    _ThemeBackgroundPreset(
      'Стандартный',
      Color(AppColors.defaultBackgroundColorValue),
      Color(0xFFFFFFFF),
    ),
    _ThemeBackgroundPreset('Молочный', Color(0xFFFFF4DE), Color(0xFFFFFCF4)),
    _ThemeBackgroundPreset('Голубой', Color(0xFFEFF7FF), Color(0xFFFFFFFF)),
    _ThemeBackgroundPreset('Зелёный', Color(0xFFEFFAF3), Color(0xFFFFFFFF)),
    _ThemeBackgroundPreset('Сиреневый', Color(0xFFF6EFFF), Color(0xFFFFFFFF)),
    _ThemeBackgroundPreset('Розовый', Color(0xFFFFF0F3), Color(0xFFFFFFFF)),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final app = AppStateScope.of(context);
    _localAccentColor ??= app.accentColor;
    _localBackgroundHue ??= HSVColor.fromColor(app.backgroundColor).hue;
  }

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final backgroundHue =
        _localBackgroundHue ?? HSVColor.fromColor(app.backgroundColor).hue;
    final previewAccentColor = _localAccentColor ?? app.accentColor;
    final previewBackgroundColor = _backgroundColorFromHue(backgroundHue);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            Row(
              children: [
                _ThemeSettingsBackButton(
                  onTap: () => Navigator.of(context).maybePop(),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    'Настройка темы',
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
            _TelegramThemePreview(
              accentColor: previewAccentColor,
              backgroundColor: previewBackgroundColor,
            ),
            const SizedBox(height: 14),
            _ThemeSettingsCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _ThemeSettingsSectionTitle(
                    title: 'Цвет приложения',
                    subtitle: 'Кнопки, иконки, активные вкладки и акценты',
                  ),
                  const SizedBox(height: 16),
                  _AccentGradientPalette(
                    selectedColor: previewAccentColor,
                    onChanged: (color) {
                      setState(() {
                        _localAccentColor = color;
                      });
                    },
                  ),
                  const SizedBox(height: 14),
                  _SelectedAccentPreview(color: previewAccentColor),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _ThemeSettingsCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _ThemeSettingsSectionTitle(
                    title: 'Фон приложения',
                    subtitle: 'Фон экранов, карточки и мягкие подложки',
                  ),
                  const SizedBox(height: 16),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    child: Row(
                      children: [
                        for (var index = 0;
                            index < _backgroundPresets.length;
                            index++) ...[
                          _BackgroundPresetTile(
                            preset: _backgroundPresets[index],
                            accentColor: previewAccentColor,
                            isSelected: _isSameHue(
                              _backgroundPresets[index].backgroundColor,
                              previewBackgroundColor,
                            ),
                            onTap: () {
                              setState(() {
                                _localBackgroundHue = HSVColor.fromColor(
                                  _backgroundPresets[index].backgroundColor,
                                ).hue;
                              });
                            },
                          ),
                          if (index != _backgroundPresets.length - 1)
                            const SizedBox(width: 12),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _ThemeSettingsCard(
              child: _ThemeActionButtons(
                onSave: () => _saveTheme(app),
                onReset: () => _resetTheme(app),
                onUndo: _previousAccentColor == null &&
                        _previousBackgroundColor == null
                    ? null
                    : () => _undoTheme(app),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveTheme(AppController app) async {
    final nextAccentColor = _localAccentColor ?? app.accentColor;
    final nextBackgroundColor = _backgroundColorFromHue(
      _localBackgroundHue ?? HSVColor.fromColor(app.backgroundColor).hue,
    );

    setState(() {
      _previousAccentColor = app.accentColor;
      _previousBackgroundColor = app.backgroundColor;
    });

    await app.updateAccentColor(nextAccentColor);
    await app.updateBackgroundColor(nextBackgroundColor);
  }

  Future<void> _resetTheme(AppController app) async {
    const defaultBackgroundColor = Color(AppColors.defaultBackgroundColorValue);

    setState(() {
      _previousAccentColor = app.accentColor;
      _previousBackgroundColor = app.backgroundColor;
      _localAccentColor = AppColors.orange;
      _localBackgroundHue = HSVColor.fromColor(defaultBackgroundColor).hue;
    });

    await app.resetAccentColor();
    await app.resetBackgroundColor();
  }

  Future<void> _undoTheme(AppController app) async {
    final previousAccentColor = _previousAccentColor;
    final previousBackgroundColor = _previousBackgroundColor;

    if (previousAccentColor == null && previousBackgroundColor == null) return;

    setState(() {
      if (previousAccentColor != null) {
        _localAccentColor = previousAccentColor;
        _previousAccentColor = app.accentColor;
      }
      if (previousBackgroundColor != null) {
        _localBackgroundHue = HSVColor.fromColor(previousBackgroundColor).hue;
        _previousBackgroundColor = app.backgroundColor;
      }
    });

    if (previousAccentColor != null) {
      await app.updateAccentColor(previousAccentColor);
    }
    if (previousBackgroundColor != null) {
      await app.updateBackgroundColor(previousBackgroundColor);
    }
  }

  Color _accentColorFromHue(double hue) {
    return HSVColor.fromAHSV(1, hue, 0.88, 0.98).toColor();
  }

  Color _backgroundColorFromHue(double hue) {
    if (hue.round() ==
        HSVColor.fromColor(const Color(AppColors.defaultBackgroundColorValue))
            .hue
            .round()) {
      return const Color(AppColors.defaultBackgroundColorValue);
    }

    return HSVColor.fromAHSV(1, hue, 0.18, 0.98).toColor();
  }

  bool _isSameHue(Color first, Color second) {
    final firstHue = HSVColor.fromColor(first).hue.round();
    final secondHue = HSVColor.fromColor(second).hue.round();
    return (firstHue - secondHue).abs() <= 3;
  }
}

class ThemeSettingsPanel extends StatefulWidget {
  const ThemeSettingsPanel({super.key});

  @override
  State<ThemeSettingsPanel> createState() => _ThemeSettingsPanelState();
}

class _ThemeSettingsPanelState extends State<ThemeSettingsPanel> {
  Color? _localAccentColor;
  double? _localBackgroundHue;
  Color? _previousAccentColor;
  Color? _previousBackgroundColor;

  static const List<_ThemeBackgroundPreset> _backgroundPresets = [
    _ThemeBackgroundPreset(
      'Стандартный',
      Color(AppColors.defaultBackgroundColorValue),
      Color(0xFFFFFFFF),
    ),
    _ThemeBackgroundPreset('Молочный', Color(0xFFFFF4DE), Color(0xFFFFFCF4)),
    _ThemeBackgroundPreset('Голубой', Color(0xFFEFF7FF), Color(0xFFFFFFFF)),
    _ThemeBackgroundPreset('Зелёный', Color(0xFFEFFAF3), Color(0xFFFFFFFF)),
    _ThemeBackgroundPreset('Сиреневый', Color(0xFFF6EFFF), Color(0xFFFFFFFF)),
    _ThemeBackgroundPreset('Розовый', Color(0xFFFFF0F3), Color(0xFFFFFFFF)),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final app = AppStateScope.of(context);
    _localAccentColor ??= app.accentColor;
    _localBackgroundHue ??= HSVColor.fromColor(app.backgroundColor).hue;
  }

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final backgroundHue =
        _localBackgroundHue ?? HSVColor.fromColor(app.backgroundColor).hue;
    final previewAccentColor = _localAccentColor ?? app.accentColor;
    final previewBackgroundColor = _backgroundColorFromHue(backgroundHue);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TelegramThemePreview(
          accentColor: previewAccentColor,
          backgroundColor: previewBackgroundColor,
        ),
        const SizedBox(height: 14),
        _ThemeSettingsCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _ThemeSettingsSectionTitle(
                title: 'Цвет приложения',
                subtitle: 'Кнопки, иконки, активные вкладки и акценты',
              ),
              const SizedBox(height: 16),
              _AccentGradientPalette(
                selectedColor: previewAccentColor,
                onChanged: (color) {
                  setState(() {
                    _localAccentColor = color;
                  });
                },
              ),
              const SizedBox(height: 14),
              _SelectedAccentPreview(color: previewAccentColor),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _ThemeSettingsCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _ThemeSettingsSectionTitle(
                title: 'Фон приложения',
                subtitle: 'Фон экранов, карточки и мягкие подложки',
              ),
              const SizedBox(height: 16),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: [
                    for (var index = 0;
                        index < _backgroundPresets.length;
                        index++) ...[
                      _BackgroundPresetTile(
                        preset: _backgroundPresets[index],
                        accentColor: previewAccentColor,
                        isSelected: _isSameHue(
                          _backgroundPresets[index].backgroundColor,
                          previewBackgroundColor,
                        ),
                        onTap: () {
                          setState(() {
                            _localBackgroundHue = HSVColor.fromColor(
                              _backgroundPresets[index].backgroundColor,
                            ).hue;
                          });
                        },
                      ),
                      if (index != _backgroundPresets.length - 1)
                        const SizedBox(width: 12),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _ThemeSettingsCard(
          child: _ThemeActionButtons(
            onSave: () => _saveTheme(app),
            onReset: () => _resetTheme(app),
            onUndo: _previousAccentColor == null &&
                    _previousBackgroundColor == null
                ? null
                : () => _undoTheme(app),
          ),
        ),
      ],
    );
  }

  Future<void> _saveTheme(AppController app) async {
    final nextAccentColor = _localAccentColor ?? app.accentColor;
    final nextBackgroundColor = _backgroundColorFromHue(
      _localBackgroundHue ?? HSVColor.fromColor(app.backgroundColor).hue,
    );

    setState(() {
      _previousAccentColor = app.accentColor;
      _previousBackgroundColor = app.backgroundColor;
    });

    await app.updateAccentColor(nextAccentColor);
    await app.updateBackgroundColor(nextBackgroundColor);
  }

  Future<void> _resetTheme(AppController app) async {
    const defaultBackgroundColor = Color(AppColors.defaultBackgroundColorValue);

    setState(() {
      _previousAccentColor = app.accentColor;
      _previousBackgroundColor = app.backgroundColor;
      _localAccentColor = AppColors.orange;
      _localBackgroundHue = HSVColor.fromColor(defaultBackgroundColor).hue;
    });

    await app.resetAccentColor();
    await app.resetBackgroundColor();
  }

  Future<void> _undoTheme(AppController app) async {
    final previousAccentColor = _previousAccentColor;
    final previousBackgroundColor = _previousBackgroundColor;

    if (previousAccentColor == null && previousBackgroundColor == null) return;

    setState(() {
      if (previousAccentColor != null) {
        _localAccentColor = previousAccentColor;
        _previousAccentColor = app.accentColor;
      }
      if (previousBackgroundColor != null) {
        _localBackgroundHue = HSVColor.fromColor(previousBackgroundColor).hue;
        _previousBackgroundColor = app.backgroundColor;
      }
    });

    if (previousAccentColor != null) {
      await app.updateAccentColor(previousAccentColor);
    }
    if (previousBackgroundColor != null) {
      await app.updateBackgroundColor(previousBackgroundColor);
    }
  }

  Color _backgroundColorFromHue(double hue) {
    if (hue.round() ==
        HSVColor.fromColor(const Color(AppColors.defaultBackgroundColorValue))
            .hue
            .round()) {
      return const Color(AppColors.defaultBackgroundColorValue);
    }

    return HSVColor.fromAHSV(1, hue, 0.18, 0.98).toColor();
  }

  bool _isSameHue(Color first, Color second) {
    final firstHue = HSVColor.fromColor(first).hue.round();
    final secondHue = HSVColor.fromColor(second).hue.round();
    return (firstHue - secondHue).abs() <= 3;
  }
}

class _ThemeAccentPreset {
  const _ThemeAccentPreset(this.name, this.color);

  final String name;
  final Color color;
}

class _ThemeBackgroundPreset {
  const _ThemeBackgroundPreset(
    this.name,
    this.backgroundColor,
    this.cardColor,
  );

  final String name;
  final Color backgroundColor;
  final Color cardColor;
}

class _ThemeSettingsBackButton extends StatelessWidget {
  const _ThemeSettingsBackButton({required this.onTap});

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

class _ThemeSettingsCard extends StatelessWidget {
  const _ThemeSettingsCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      borderRadius: 28,
      shadowBlurRadius: 16,
      shadowOffset: const Offset(0, 8),
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
      child: child,
    );
  }
}

class _ThemeSettingsSectionTitle extends StatelessWidget {
  const _ThemeSettingsSectionTitle({
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: colorScheme.onSurface,
            fontSize: 18,
            height: 1.08,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.35,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: colorScheme.onSurface.withValues(alpha: isDark ? 0.68 : 0.52),
            fontSize: 13.4,
            height: 1.18,
            fontWeight: FontWeight.w400,
            letterSpacing: -0.08,
          ),
        ),
      ],
    );
  }
}

class _TelegramThemePreview extends StatelessWidget {
  const _TelegramThemePreview({
    required this.accentColor,
    required this.backgroundColor,
  });

  final Color accentColor;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final previewBackground = _previewBackgroundColor(isDark, backgroundColor);
    final previewSurface = _previewSurfaceColor(isDark, backgroundColor);
    final textColor = isDark ? const Color(0xFFF8F3EA) : const Color(0xFF17120F);
    final mutedColor = textColor.withValues(alpha: isDark ? 0.66 : 0.48);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: previewBackground,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: textColor.withValues(alpha: isDark ? 0.10 : 0.08),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.12 : 0.045),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
            decoration: BoxDecoration(
              color: previewSurface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: textColor.withValues(alpha: isDark ? 0.10 : 0.06),
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: accentColor,
                        shape: BoxShape.circle,
                      ),
                      child: const Text(
                        'П',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Предпросмотр',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: textColor,
                              fontSize: 16,
                              height: 1.08,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.2,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Цвета применятся после сохранения',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: mutedColor,
                              fontSize: 12.8,
                              height: 1.1,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: isDark ? 0.22 : 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.settings_rounded,
                        color: accentColor,
                        size: 18,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _PreviewSubscriptionCard(
                        accentColor: accentColor,
                        textColor: textColor,
                        mutedColor: mutedColor,
                        isDark: isDark,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _PreviewSubscriptionCard(
                        accentColor: accentColor,
                        textColor: textColor,
                        mutedColor: mutedColor,
                        isDark: isDark,
                        isSecond: true,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _PreviewBottomItem(
                icon: Icons.dashboard_rounded,
                label: 'Главная',
                color: accentColor,
                isActive: true,
              ),
              _PreviewBottomItem(
                icon: Icons.storefront_rounded,
                label: 'Маркет',
                color: mutedColor,
              ),
              _PreviewAddButton(color: accentColor),
              _PreviewBottomItem(
                icon: Icons.dynamic_feed_rounded,
                label: 'Лента',
                color: mutedColor,
              ),
              _PreviewBottomItem(
                icon: Icons.person_outline_rounded,
                label: 'Профиль',
                color: mutedColor,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _previewBackgroundColor(bool isDark, Color seedColor) {
    final hue = HSVColor.fromColor(seedColor).hue;

    if (seedColor.toARGB32() == AppColors.defaultBackgroundColorValue) {
      return isDark ? const Color(0xFF11100E) : const Color(0xFFF8F7F3);
    }

    return isDark
        ? HSVColor.fromAHSV(1, hue, 0.34, 0.08).toColor()
        : HSVColor.fromAHSV(1, hue, 0.18, 0.98).toColor();
  }

  Color _previewSurfaceColor(bool isDark, Color seedColor) {
    final hue = HSVColor.fromColor(seedColor).hue;

    if (seedColor.toARGB32() == AppColors.defaultBackgroundColorValue) {
      return isDark ? const Color(0xFF1B1815) : const Color(0xFFFFFFFF);
    }

    return isDark
        ? HSVColor.fromAHSV(1, hue, 0.24, 0.14).toColor()
        : HSVColor.fromAHSV(1, hue, 0.06, 1).toColor();
  }
}

class _PreviewSubscriptionCard extends StatelessWidget {
  const _PreviewSubscriptionCard({
    required this.accentColor,
    required this.textColor,
    required this.mutedColor,
    required this.isDark,
    this.isSecond = false,
  });

  final Color accentColor;
  final Color textColor;
  final Color mutedColor;
  final bool isDark;
  final bool isSecond;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 86,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.05)
            : Colors.white.withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: textColor.withValues(alpha: isDark ? 0.08 : 0.06),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: isSecond
                  ? accentColor.withValues(alpha: 0.14)
                  : accentColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              isSecond ? Icons.insights_rounded : Icons.analytics_rounded,
              color: isSecond ? accentColor : Colors.white,
              size: 16,
            ),
          ),
          const Spacer(),
          Text(
            isSecond ? 'Инсайды' : 'Аналитика',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: textColor,
              fontSize: 13.2,
              height: 1.08,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.1,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            isSecond ? '3 новых' : '12 400 ₽',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: mutedColor,
              fontSize: 11.6,
              height: 1.08,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _PreviewBottomItem extends StatelessWidget {
  const _PreviewBottomItem({
    required this.icon,
    required this.label,
    required this.color,
    this.isActive = false,
  });

  final IconData icon;
  final String label;
  final Color color;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 34,
            height: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isActive ? color.withValues(alpha: 0.12) : Colors.transparent,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: color, size: 17),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: color,
              fontSize: 9.4,
              height: 1.05,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _PreviewAddButton extends StatelessWidget {
  const _PreviewAddButton({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      alignment: Alignment.center,
      margin: const EdgeInsets.symmetric(horizontal: 5),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Icon(Icons.add_rounded, color: Colors.white, size: 26),
    );
  }
}


class _AccentGradientPalette extends StatelessWidget {
  const _AccentGradientPalette({
    required this.selectedColor,
    required this.onChanged,
  });

  final Color selectedColor;
  final ValueChanged<Color> onChanged;

  @override
  Widget build(BuildContext context) {
    final pointerPosition = _palettePositionFromColor(selectedColor);
    final pointerX = pointerPosition.dx;
    final pointerY = pointerPosition.dy;

    void handlePosition(Offset localPosition, Size size) {
      if (size.width <= 0 || size.height <= 0) return;
      final dx = localPosition.dx.clamp(0.0, size.width);
      final dy = localPosition.dy.clamp(0.0, size.height);
      final x = (dx / size.width).clamp(0.0, 1.0);
      final y = (dy / size.height).clamp(0.0, 1.0);
      onChanged(_colorFromPalettePosition(x, y));
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        const height = 172.0;

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (details) {
            handlePosition(details.localPosition, Size(width, height));
          },
          onPanStart: (details) {
            handlePosition(details.localPosition, Size(width, height));
          },
          onPanUpdate: (details) {
            handlePosition(details.localPosition, Size(width, height));
          },
          child: SizedBox(
            height: height,
            child: Stack(
              children: [
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: CustomPaint(
                      painter: const _AccentGradientPalettePainter(),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.10),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: (pointerX * width).clamp(0.0, width) - 13,
                  top: (pointerY * height).clamp(0.0, height) - 13,
                  child: _AccentPalettePointer(color: selectedColor),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _AccentPalettePointer extends StatelessWidget {
  const _AccentPalettePointer({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    final isLight =
        ThemeData.estimateBrightnessForColor(color) == Brightness.light;

    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 9,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Icon(
        Icons.circle,
        size: 7,
        color: isLight ? const Color(0xFF111111) : Colors.white,
      ),
    );
  }
}

class _AccentGradientPalettePainter extends CustomPainter {
  const _AccentGradientPalettePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    const step = 2.0;

    for (double y = 0; y < size.height; y += step) {
      final normalizedY = (y / size.height).clamp(0.0, 1.0);

      for (double x = 0; x < size.width; x += step) {
        final normalizedX = (x / size.width).clamp(0.0, 1.0);
        paint.color = _colorFromPalettePosition(normalizedX, normalizedY);
        canvas.drawRect(
          Rect.fromLTWH(x, y, step + 0.7, step + 0.7),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _AccentGradientPalettePainter oldDelegate) {
    return false;
  }
}

Color _colorFromPalettePosition(double x, double y) {
  final normalizedX = x.clamp(0.0, 1.0);
  final normalizedY = y.clamp(0.0, 1.0);

  final topColor = HSVColor.fromAHSV(
    1,
    normalizedX * 360,
    0.95,
    1,
  ).toColor();

  final bottomColor = Color.lerp(
    Colors.white,
    Colors.black,
    normalizedX,
  )!;

  return Color.lerp(topColor, bottomColor, normalizedY)!;
}

Offset _palettePositionFromColor(Color color) {
  var closestX = 0.0;
  var closestY = 0.0;
  var closestDistance = double.infinity;

  const xSteps = 72;
  const ySteps = 48;
  final targetR = color.r;
  final targetG = color.g;
  final targetB = color.b;

  for (var yIndex = 0; yIndex <= ySteps; yIndex++) {
    final y = yIndex / ySteps;
    for (var xIndex = 0; xIndex <= xSteps; xIndex++) {
      final x = xIndex / xSteps;
      final candidate = _colorFromPalettePosition(x, y);
      final dr = candidate.r - targetR;
      final dg = candidate.g - targetG;
      final db = candidate.b - targetB;
      final distance = dr * dr + dg * dg + db * db;

      if (distance < closestDistance) {
        closestDistance = distance;
        closestX = x;
        closestY = y;
      }
    }
  }

  return Offset(closestX, closestY);
}

class _SelectedAccentPreview extends StatelessWidget {
  const _SelectedAccentPreview({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: colorScheme.onSurface.withValues(alpha: 0.08),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            'Выбранный цвет будет применён к кнопкам, иконкам и активным элементам',
            style: TextStyle(
              color: colorScheme.onSurface.withValues(alpha: 0.58),
              fontSize: 13.2,
              height: 1.25,
              fontWeight: FontWeight.w500,
              letterSpacing: -0.05,
            ),
          ),
        ),
      ],
    );
  }
}

class _AccentPresetButton extends StatelessWidget {
  const _AccentPresetButton({
    required this.preset,
    required this.isSelected,
    required this.onTap,
  });

  final _ThemeAccentPreset preset;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isVeryLight =
        ThemeData.estimateBrightnessForColor(preset.color) == Brightness.light;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        padding: const EdgeInsets.fromLTRB(6, 7, 6, 7),
        decoration: BoxDecoration(
          color: isSelected
              ? preset.color.withValues(alpha: 0.10)
              : colorScheme.onSurface.withValues(alpha: 0.035),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? preset.color.withValues(alpha: 0.42)
                : colorScheme.onSurface.withValues(alpha: 0.08),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: preset.color,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: preset.color.withValues(alpha: 0.22),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: isSelected
                  ? Icon(
                      Icons.check_rounded,
                      color: isVeryLight ? const Color(0xFF161616) : Colors.white,
                      size: 18,
                    )
                  : null,
            ),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                preset.name,
                maxLines: 1,
                style: TextStyle(
                  color: colorScheme.onSurface,
                  fontSize: 10.8,
                  height: 1.05,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  letterSpacing: -0.08,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BackgroundPresetTile extends StatelessWidget {
  const _BackgroundPresetTile({
    required this.preset,
    required this.accentColor,
    required this.isSelected,
    required this.onTap,
  });

  final _ThemeBackgroundPreset preset;
  final Color accentColor;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        width: 148,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: preset.backgroundColor,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: isSelected
                ? accentColor
                : colorScheme.onSurface.withValues(alpha: 0.09),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 68,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: preset.cardColor,
                borderRadius: BorderRadius.circular(17),
                border: Border.all(
                  color: colorScheme.onSurface.withValues(alpha: 0.06),
                ),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: accentColor,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Container(
                          height: 8,
                          decoration: BoxDecoration(
                            color: const Color(0xFF111111).withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 9,
                          decoration: BoxDecoration(
                            color: const Color(0xFF111111).withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 30,
                        height: 9,
                        decoration: BoxDecoration(
                          color: accentColor.withValues(alpha: 0.28),
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 9),
            Row(
              children: [
                Expanded(
                  child: Text(
                    preset.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: const Color(0xFF161616),
                      fontSize: 12.4,
                      height: 1.05,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.08,
                    ),
                  ),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 23,
                  height: 23,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isSelected ? accentColor : Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected
                          ? accentColor
                          : colorScheme.onSurface.withValues(alpha: 0.12),
                    ),
                  ),
                  child: isSelected
                      ? const Icon(
                          Icons.check_rounded,
                          color: Colors.white,
                          size: 16,
                        )
                      : null,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ThemeActionButtons extends StatelessWidget {
  const _ThemeActionButtons({
    required this.onSave,
    required this.onReset,
    required this.onUndo,
  });

  final VoidCallback onSave;
  final VoidCallback onReset;
  final VoidCallback? onUndo;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Применение темы',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: colorScheme.onSurface,
            fontSize: 18,
            height: 1.08,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.35,
          ),
        ),
        const SizedBox(height: 14),
        _ThemePrimaryButton(
          text: 'Сохранить',
          icon: Icons.check_rounded,
          onPressed: onSave,
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _ThemeSecondaryButton(
                text: 'Сброс',
                icon: Icons.restart_alt_rounded,
                onPressed: onReset,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ThemeSecondaryButton(
                text: 'Вернуть назад',
                icon: Icons.undo_rounded,
                onPressed: onUndo,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ThemePrimaryButton extends StatelessWidget {
  const _ThemePrimaryButton({
    required this.text,
    required this.icon,
    required this.onPressed,
  });

  final String text;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      width: double.infinity,
      height: 50,
      child: FilledButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 19),
        label: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 15.2,
            height: 1.08,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.18,
          ),
        ),
        style: FilledButton.styleFrom(
          backgroundColor: colorScheme.onSurface,
          foregroundColor: colorScheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }
}

class _ThemeSecondaryButton extends StatelessWidget {
  const _ThemeSecondaryButton({
    required this.text,
    required this.icon,
    required this.onPressed,
  });

  final String text;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      height: 44,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 18),
        label: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 13.2,
            height: 1.08,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.12,
          ),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: colorScheme.onSurface,
          side: BorderSide(
            color: colorScheme.onSurface.withValues(alpha: 0.12),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }
}
