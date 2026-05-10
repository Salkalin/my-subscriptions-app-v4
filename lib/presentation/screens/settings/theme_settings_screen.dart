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
      alpha: isDark ? 0.72 : 0.62,
    );

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(
          'Настройка темы',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SectionHeader(title: 'Цвет приложения'),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ThemeSettingHeader(
                  color: previewAccentColor,
                  icon: Icons.palette_outlined,
                  title: 'Цвет иконок и кнопок',
                  subtitle: 'До сохранения меняются только ползунок и предпросмотр.',
                  secondaryTextColor: secondaryTextColor,
                ),
                const SizedBox(height: 18),
                Slider(
                  min: 0,
                  max: 360,
                  value: accentHue,
                  activeColor: previewAccentColor,
                  inactiveColor: previewAccentColor.withValues(
                    alpha: isDark ? 0.26 : 0.18,
                  ),
                  thumbColor: previewAccentColor,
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
          const SectionHeader(title: 'Фон приложения'),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ThemeSettingHeader(
                  color: previewAccentColor,
                  icon: Icons.layers_outlined,
                  title: 'Цвет фона и карточек',
                  subtitle: 'Меняет фон приложения, карточки и разделители.',
                  secondaryTextColor: secondaryTextColor,
                ),
                const SizedBox(height: 18),
                Slider(
                  min: 0,
                  max: 360,
                  value: backgroundHue,
                  activeColor: previewBackgroundColor,
                  inactiveColor: previewBackgroundColor.withValues(
                    alpha: isDark ? 0.26 : 0.18,
                  ),
                  thumbColor: previewBackgroundColor,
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
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Icon(icon, color: Colors.white),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: colorScheme.onSurface,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  color: secondaryTextColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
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
    final mutedColor = textColor.withValues(alpha: isDark ? 0.72 : 0.62);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: previewBackgroundColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: accentColor.withValues(alpha: isDark ? 0.30 : 0.20),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: previewSurfaceColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: textColor.withValues(alpha: isDark ? 0.10 : 0.08),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: isDark ? 0.20 : 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(Icons.widgets_rounded, color: accentColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Предпросмотр темы',
                    style: TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Фон и карточка меняются до сохранения',
                    style: TextStyle(
                      color: mutedColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            IgnorePointer(
              child: Switch(
                value: true,
                activeColor: accentColor,
                onChanged: (_) {},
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
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: onSave,
            icon: const Icon(Icons.check_rounded),
            label: const Text('Сохранить'),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onReset,
                icon: const Icon(Icons.restart_alt_rounded),
                label: const Text('Сброс'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onUndo,
                icon: const Icon(Icons.undo_rounded),
                label: const Text('Вернуть назад'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
