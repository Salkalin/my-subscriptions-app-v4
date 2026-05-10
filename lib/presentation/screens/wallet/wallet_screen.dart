import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../providers/app_state_scope.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/app_widgets.dart';

class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Кошелёк', style: TextStyle(fontWeight: FontWeight.w900)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _WalletBalanceCard(
            balance: app.walletBalance,
            autoTopUpEnabled: app.settings.autoTopUpEnabled,
            autoTopUpThreshold: app.settings.autoTopUpThreshold,
            onTopUp: () => _showTopUp(context),
            onAutoTopUp: () => _showAutoTopUp(context),
          ),
          const SectionHeader(title: 'Последние транзакции'),
          if (app.sortedTransactions.isEmpty)
            const EmptyState(title: 'Нет транзакций', subtitle: 'Операции появятся после пополнения или оплаты')
          else
            ...app.sortedTransactions.take(20).map(
                  (item) => AppCard(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: item.amount >= 0
                              ? AppColors.success.withValues(alpha: isDark ? 0.16 : 0.10)
                              : AppColors.danger.withValues(alpha: isDark ? 0.16 : 0.10),
                          child: Icon(
                            item.amount >= 0 ? Icons.arrow_downward : Icons.arrow_upward,
                            color: item.amount >= 0 ? AppColors.success : AppColors.danger,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title,
                                style: _walletInter(
                                  color: _walletText(context),
                                  fontSize: 15,
                                  height: 1.15,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                formatDate(item.date),
                                style: _walletInter(
                                  color: _walletMuted(context),
                                  fontSize: 13,
                                  height: 1.2,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${item.amount >= 0 ? '+' : '-'}${rub(item.amount.abs())}',
                          style: _walletSpace(
                            color: item.amount >= 0 ? AppColors.success : AppColors.danger,
                            fontSize: 15,
                            height: 1,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        ],
      ),
    );
  }

  Future<void> _showTopUp(BuildContext context) async {
    final app = AppStateScope.of(context, listen: false);

    final amount = await showModalBottomSheet<double>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => const _TopUpSheet(),
    );

    if (amount == null) return;

    await app.topUpWallet(amount);
  }

  Future<void> _showAutoTopUp(BuildContext context) async {
    final app = AppStateScope.of(context, listen: false);

    final result = await showModalBottomSheet<_AutoTopUpFormData>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => _AutoTopUpSheet(
        enabled: app.settings.autoTopUpEnabled,
        threshold: app.settings.autoTopUpThreshold,
        amount: app.settings.autoTopUpAmount,
      ),
    );

    if (result == null) return;

    await app.updateAutoTopUp(
      enabled: result.enabled,
      threshold: result.threshold,
      amount: result.amount,
    );
  }
}

class _WalletBalanceCard extends StatelessWidget {
  const _WalletBalanceCard({
    required this.balance,
    required this.autoTopUpEnabled,
    required this.autoTopUpThreshold,
    required this.onTopUp,
    required this.onAutoTopUp,
  });

  final double balance;
  final bool autoTopUpEnabled;
  final double autoTopUpThreshold;
  final VoidCallback onTopUp;
  final VoidCallback onAutoTopUp;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: _walletBalanceGradient(context),
        ),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.20),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'БАЛАНС',
            style: _walletInter(
              color: const Color(0xFFFFE5C7),
              fontSize: 12,
              height: 1,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            rub(balance),
            style: _walletSpace(
              color: Colors.white,
              fontSize: 38,
              height: 1,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.8,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            autoTopUpEnabled
                ? 'Автопополнение включено при балансе ниже ${rub(autoTopUpThreshold)}'
                : 'Автопополнение выключено',
            style: _walletInter(
              color: const Color(0xFFFFE5C7),
              fontSize: 13,
              height: 1.25,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _WalletBalanceButton(
                  text: 'Пополнить',
                  icon: Icons.add,
                  onPressed: onTopUp,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _WalletBalanceButton(
                  text: 'Авто',
                  icon: Icons.autorenew,
                  onPressed: onAutoTopUp,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

double? _parseMoney(String value) {
  final normalized = value.trim().replaceAll(' ', '').replaceAll(',', '.');
  final number = double.tryParse(normalized);

  if (number == null || number <= 0 || !number.isFinite) {
    return null;
  }

  return number;
}

class _TopUpSheet extends StatefulWidget {
  const _TopUpSheet();

  @override
  State<_TopUpSheet> createState() => _TopUpSheetState();
}

class _TopUpSheetState extends State<_TopUpSheet> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: '3000');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _WalletSheetFrame(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Пополнить кошелёк',
            style: _walletSpace(
              color: _walletText(context),
              fontSize: 24,
              height: 1,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Сумма'),
          ),
          const SizedBox(height: 12),
          Text(
            'Способ оплаты: демо-заглушка',
            style: _walletInter(
              color: _walletMuted(context),
              fontSize: 13,
              height: 1.25,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: _WalletPrimaryButton(
              text: 'Пополнить',
              onPressed: () {
                final amount = _parseMoney(_controller.text);

                if (amount == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Введите корректную сумму')),
                  );
                  return;
                }

                FocusScope.of(context).unfocus();
                Navigator.of(context).pop(amount);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _AutoTopUpSheet extends StatefulWidget {
  const _AutoTopUpSheet({
    required this.enabled,
    required this.threshold,
    required this.amount,
  });

  final bool enabled;
  final double threshold;
  final double amount;

  @override
  State<_AutoTopUpSheet> createState() => _AutoTopUpSheetState();
}

class _AutoTopUpSheetState extends State<_AutoTopUpSheet> {
  late bool _enabled;
  late final TextEditingController _thresholdController;
  late final TextEditingController _amountController;

  @override
  void initState() {
    super.initState();
    _enabled = widget.enabled;
    _thresholdController = TextEditingController(text: widget.threshold.toStringAsFixed(0));
    _amountController = TextEditingController(text: widget.amount.toStringAsFixed(0));
  }

  @override
  void dispose() {
    _thresholdController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _WalletSheetFrame(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Автопополнение',
            style: _walletSpace(
              color: _walletText(context),
              fontSize: 24,
              height: 1,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _enabled,
            activeThumbColor: Theme.of(context).colorScheme.primary,
            activeTrackColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.28),
            onChanged: (value) {
              setState(() {
                _enabled = value;
              });
            },
            title: Text(
              'Включить автопополнение',
              style: _walletInter(
                color: _walletText(context),
                fontSize: 15,
                height: 1.2,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          TextField(
            controller: _thresholdController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Порог'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _amountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Сумма пополнения'),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: _WalletPrimaryButton(
              text: 'Сохранить',
              onPressed: () {
                final threshold = _parseMoney(_thresholdController.text);
                final amount = _parseMoney(_amountController.text);

                if (threshold == null || amount == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Введите корректные суммы')),
                  );
                  return;
                }

                FocusScope.of(context).unfocus();
                Navigator.of(context).pop(
                  _AutoTopUpFormData(
                    enabled: _enabled,
                    threshold: threshold,
                    amount: amount,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _WalletSheetFrame extends StatelessWidget {
  const _WalletSheetFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return SafeArea(
      child: Container(
        padding: EdgeInsets.fromLTRB(
          16,
          18,
          16,
          MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          border: Border(
            top: BorderSide(
              color: theme.colorScheme.onSurface.withValues(alpha: isDark ? 0.14 : 0.10),
            ),
          ),
        ),
        child: child,
      ),
    );
  }
}


class _WalletBalanceButton extends StatelessWidget {
  const _WalletBalanceButton({
    required this.text,
    required this.icon,
    required this.onPressed,
  });

  final String text;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(
        text,
        style: _walletInter(
          color: _walletAccentTextOnLight(context),
          fontSize: 14,
          height: 1,
          fontWeight: FontWeight.w800,
        ),
      ),
      style: FilledButton.styleFrom(
        backgroundColor: _walletAccentButtonBackground(context),
        foregroundColor: _walletAccentTextOnLight(context),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}

class _WalletPrimaryButton extends StatelessWidget {
  const _WalletPrimaryButton({
    required this.text,
    required this.onPressed,
  });

  final String text;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      child: Text(
        text,
        style: _walletInter(
          color: Colors.white,
          fontSize: 15,
          height: 1,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _AutoTopUpFormData {
  const _AutoTopUpFormData({
    required this.enabled,
    required this.threshold,
    required this.amount,
  });

  final bool enabled;
  final double threshold;
  final double amount;
}


List<Color> _walletBalanceGradient(BuildContext context) {
  final primary = Theme.of(context).colorScheme.primary;
  final hsl = HSLColor.fromColor(primary);
  final deep = hsl
      .withSaturation((hsl.saturation * 0.88).clamp(0.35, 1.0).toDouble())
      .withLightness((hsl.lightness * 0.28).clamp(0.10, 0.20).toDouble())
      .toColor();
  final middle = hsl
      .withSaturation((hsl.saturation * 0.96).clamp(0.40, 1.0).toDouble())
      .withLightness((hsl.lightness * 0.68).clamp(0.26, 0.42).toDouble())
      .toColor();
  final bright = hsl
      .withSaturation((hsl.saturation * 1.08).clamp(0.48, 1.0).toDouble())
      .withLightness((hsl.lightness + 0.16).clamp(0.54, 0.72).toDouble())
      .toColor();

  return [deep, middle, bright];
}

Color _walletAccentButtonBackground(BuildContext context) {
  final theme = Theme.of(context);
  return Color.lerp(
    theme.colorScheme.primary,
    Colors.white,
    theme.brightness == Brightness.dark ? 0.78 : 0.84,
  )!;
}

Color _walletAccentTextOnLight(BuildContext context) {
  final primary = Theme.of(context).colorScheme.primary;
  final hsl = HSLColor.fromColor(primary);

  return hsl
      .withSaturation((hsl.saturation * 1.08).clamp(0.45, 1.0).toDouble())
      .withLightness((hsl.lightness * 0.55).clamp(0.22, 0.38).toDouble())
      .toColor();
}

Color _walletText(BuildContext context) {
  return Theme.of(context).colorScheme.onSurface;
}

Color _walletMuted(BuildContext context) {
  final theme = Theme.of(context);
  final isDark = theme.brightness == Brightness.dark;

  return theme.colorScheme.onSurface.withValues(
    alpha: isDark ? 0.78 : 0.72,
  );
}

TextStyle _walletInter({
  required double fontSize,
  required FontWeight fontWeight,
  required Color color,
  double? height,
  double? letterSpacing,
}) {
  return GoogleFonts.inter(
    fontSize: fontSize,
    height: height,
    fontWeight: fontWeight,
    letterSpacing: letterSpacing,
    color: color,
  );
}

TextStyle _walletSpace({
  required double fontSize,
  required FontWeight fontWeight,
  required Color color,
  double? height,
  double? letterSpacing,
}) {
  return GoogleFonts.spaceGrotesk(
    fontSize: fontSize,
    height: height,
    fontWeight: fontWeight,
    letterSpacing: letterSpacing,
    color: color,
  );
}
