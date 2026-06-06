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
  double? _localAccentHue;
  double? _localBackgroundHue;
  Color? _previousAccentColor;
  Color? _previousBackgroundColor;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final app = AppStateScope.of(context);
    _localAccentHue ??= HSVColor.fromColor(app.accentColor).hue;
    _localBackgroundHue ??= HSVColor.fromColor(app.backgroundColor).hue;
  }

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final accentHue = _localAccentHue ?? HSVColor.fromColor(app.accentColor).hue;
    final backgroundHue =
        _localBackgroundHue ?? HSVColor.fromColor(app.backgroundColor).hue;
    final previewAccentColor = _accentColorFromHue(accentHue);
    final previewBackgroundColor = _backgroundColorFromHue(backgroundHue);
    final secondaryTextColor = colorScheme.onSurface.withValues(
      alpha: isDark ? 0.72 : 0.50,
    );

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
            const SizedBox(height: 22),
            _ThemeSettingsCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _ThemeSettingsSectionTitle('Цвет приложения'),
                  const SizedBox(height: 14),
                  _ThemeSettingHeader(
                    color: previewAccentColor,
                    icon: Icons.palette_outlined,
                    title: 'Цвет иконок и кнопок',
                    subtitle:
                        'До сохранения меняются только ползунок и предпросмотр',
                    secondaryTextColor: secondaryTextColor,
                  ),
                  const SizedBox(height: 18),
                  _ThemeSlider(
                    value: accentHue,
                    color: previewAccentColor,
                    onChanged: (value) {
                      setState(() => _localAccentHue = value);
                    },
                  ),
                  const SizedBox(height: 10),
                  _ThemePreviewCard(
                    accentColor: previewAccentColor,
                    backgroundColor: previewBackgroundColor,
                  ),
                  const SizedBox(height: 18),
                  _ThemeActionButtons(
                    onSave: () => _saveAccentColor(app),
                    onReset: () => _resetAccentColor(app),
                    onUndo: _previousAccentColor == null
                        ? null
                        : () => _undoAccentColor(app),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _ThemeSettingsCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _ThemeSettingsSectionTitle('Фон приложения'),
                  const SizedBox(height: 14),
                  _ThemeSettingHeader(
                    color: previewAccentColor,
                    icon: Icons.layers_outlined,
                    title: 'Цвет фона и карточек',
                    subtitle: 'Меняет фон приложения, карточки и разделители',
                    secondaryTextColor: secondaryTextColor,
                  ),
                  const SizedBox(height: 18),
                  _ThemeSlider(
                    value: backgroundHue,
                    color: previewBackgroundColor,
                    onChanged: (value) {
                      setState(() => _localBackgroundHue = value);
                    },
                  ),
                  const SizedBox(height: 10),
                  _ThemePreviewCard(
                    accentColor: previewAccentColor,
                    backgroundColor: previewBackgroundColor,
                  ),
                  const SizedBox(height: 18),
                  _ThemeActionButtons(
                    onSave: () => _saveBackgroundColor(app),
                    onReset: () => _resetBackgroundColor(app),
                    onUndo: _previousBackgroundColor == null
                        ? null
                        : () => _undoBackgroundColor(app),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveAccentColor(AppController app) async {
    final nextColor = _accentColorFromHue(
      _localAccentHue ?? HSVColor.fromColor(app.accentColor).hue,
    );

    setState(() => _previousAccentColor = app.accentColor);
    await app.updateAccentColor(nextColor);
  }

  Future<void> _resetAccentColor(AppController app) async {
    setState(() {
      _previousAccentColor = app.accentColor;
      _localAccentHue = HSVColor.fromColor(AppColors.orange).hue;
    });
    await app.resetAccentColor();
  }

  Future<void> _undoAccentColor(AppController app) async {
    final previousColor = _previousAccentColor;
    if (previousColor == null) return;

    setState(() {
      _localAccentHue = HSVColor.fromColor(previousColor).hue;
      _previousAccentColor = app.accentColor;
    });
    await app.updateAccentColor(previousColor);
  }

  Future<void> _saveBackgroundColor(AppController app) async {
    final nextColor = _backgroundColorFromHue(
      _localBackgroundHue ?? HSVColor.fromColor(app.backgroundColor).hue,
    );

    setState(() => _previousBackgroundColor = app.backgroundColor);
    await app.updateBackgroundColor(nextColor);
  }

  Future<void> _resetBackgroundColor(AppController app) async {
    const defaultBackgroundColor = Color(AppColors.defaultBackgroundColorValue);

    setState(() {
      _previousBackgroundColor = app.backgroundColor;
      _localBackgroundHue = HSVColor.fromColor(defaultBackgroundColor).hue;
    });
    await app.resetBackgroundColor();
  }

  Future<void> _undoBackgroundColor(AppController app) async {
    final previousColor = _previousBackgroundColor;
    if (previousColor == null) return;

    setState(() {
      _localBackgroundHue = HSVColor.fromColor(previousColor).hue;
      _previousBackgroundColor = app.backgroundColor;
    });
    await app.updateBackgroundColor(previousColor);
  }

  Color _accentColorFromHue(double hue) {
    return HSVColor.fromAHSV(1, hue, 0.88, 0.98).toColor();
  }

  Color _backgroundColorFromHue(double hue) {
    return HSVColor.fromAHSV(1, hue, 0.36, 0.96).toColor();
  }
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
      shadowBlurRadius: 18,
      shadowOffset: const Offset(0, 8),
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
      child: child,
    );
  }
}

class _ThemeSettingsSectionTitle extends StatelessWidget {
  const _ThemeSettingsSectionTitle(this.title);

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

class _ThemeSettingHeader extends StatelessWidget {
  const _ThemeSettingHeader({
    required this.color,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.secondaryTextColor,
  });

  final Color color;
  final IconData icon;
  final String title;
  final String subtitle;
  final Color secondaryTextColor;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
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
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: secondaryTextColor,
                  fontSize: 13.2,
                  height: 1.12,
                  fontWeight: FontWeight.w400,
                  letterSpacing: -0.05,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(
              color: colorScheme.onSurface.withValues(alpha: 0.08),
            ),
          ),
        ),
      ],
    );
  }
}

class _ThemeSlider extends StatelessWidget {
  const _ThemeSlider({
    required this.value,
    required this.color,
    required this.onChanged,
  });

  final double value;
  final Color color;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SliderTheme(
      data: SliderTheme.of(context).copyWith(
        trackHeight: 5,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 9),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 18),
        activeTrackColor: color,
        inactiveTrackColor: color.withValues(alpha: isDark ? 0.26 : 0.18),
        thumbColor: color,
        overlayColor: color.withValues(alpha: 0.12),
      ),
      child: Slider(
        min: 0,
        max: 360,
        value: value,
        onChanged: onChanged,
      ),
    );
  }
}

class _ThemePreviewCard extends StatelessWidget {
  const _ThemePreviewCard({
    required this.accentColor,
    required this.backgroundColor,
  });

  final Color accentColor;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final previewBackgroundColor = _previewBackgroundColor(isDark, backgroundColor);
    final previewSurfaceColor = _previewSurfaceColor(isDark, backgroundColor);
    final textColor = isDark ? const Color(0xFFF8F3EA) : const Color(0xFF17120F);
    final mutedColor = textColor.withValues(alpha: isDark ? 0.72 : 0.50);

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: previewBackgroundColor,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: textColor.withValues(alpha: isDark ? 0.10 : 0.08),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        decoration: BoxDecoration(
          color: previewSurfaceColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: textColor.withValues(alpha: isDark ? 0.10 : 0.07),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: isDark ? 0.20 : 0.12),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(Icons.widgets_rounded, color: accentColor, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Предпросмотр темы',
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
                  const SizedBox(height: 4),
                  Text(
                    'Фон и карточка меняются до сохранения',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: mutedColor,
                      fontSize: 13.2,
                      height: 1.12,
                      fontWeight: FontWeight.w400,
                      letterSpacing: -0.05,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Transform.scale(
              scale: 0.86,
              child: IgnorePointer(
                child: Switch(
                  value: true,
                  activeColor: previewSurfaceColor,
                  activeTrackColor: accentColor,
                  inactiveThumbColor: previewSurfaceColor,
                  inactiveTrackColor: textColor.withValues(alpha: 0.12),
                  onChanged: (_) {},
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _previewBackgroundColor(bool isDark, Color seedColor) {
    final hue = HSVColor.fromColor(seedColor).hue;

    if (seedColor.toARGB32() == AppColors.defaultBackgroundColorValue) {
      return isDark ? const Color(0xFF11100E) : const Color(0xFFF8F7F3);
    }

    return isDark
        ? HSVColor.fromAHSV(1, hue, 0.38, 0.075).toColor()
        : HSVColor.fromAHSV(1, hue, 0.20, 0.97).toColor();
  }

  Color _previewSurfaceColor(bool isDark, Color seedColor) {
    final hue = HSVColor.fromColor(seedColor).hue;

    if (seedColor.toARGB32() == AppColors.defaultBackgroundColorValue) {
      return isDark ? const Color(0xFF1B1815) : const Color(0xFFFFFFFF);
    }

    return isDark
        ? HSVColor.fromAHSV(1, hue, 0.28, 0.14).toColor()
        : HSVColor.fromAHSV(1, hue, 0.08, 1).toColor();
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
    return Column(
      children: [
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
      height: 48,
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
            fontWeight: FontWeight.w600,
            letterSpacing: -0.18,
          ),
        ),
        style: FilledButton.styleFrom(
          backgroundColor: colorScheme.onSurface,
          foregroundColor: colorScheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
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
            fontSize: 13.5,
            height: 1.08,
            fontWeight: FontWeight.w500,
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
