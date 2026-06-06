import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_subscriptions_app/data/models/app_models.dart';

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
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final transactions = app.sortedTransactions
        .where(_isWalletTransaction)
        .take(20)
        .toList(growable: false);

    final autoButtonBorder = theme.colorScheme.onSurface.withValues(
      alpha: theme.brightness == Brightness.dark ? 0.14 : 0.10,
    );

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        toolbarHeight: 88,
        centerTitle: false,
        titleSpacing: 20,
        title: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Автоматические платежи',
              style: TextStyle(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.52),
                fontSize: 15.5,
                height: 1.12,
                fontWeight: FontWeight.w400,
                letterSpacing: -0.12,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Кошелёк',
              style: TextStyle(
                fontSize: 20,
                height: 1.08,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.35,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Material(
              color: theme.colorScheme.surface,
              shape: CircleBorder(
                side: BorderSide(color: autoButtonBorder),
              ),
              child: InkWell(
                onTap: () => _showAutoTopUp(context),
                customBorder: const CircleBorder(),
                child: const SizedBox(
                  width: 44,
                  height: 44,
                  child: Icon(Icons.autorenew_rounded, size: 23),
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: 2 + (transactions.isEmpty ? 1 : transactions.length),
        itemBuilder: (context, index) {
          if (index == 0) {
            return _WalletBalanceCard(
              balance: app.walletBalance,
              autoTopUpEnabled: app.settings.autoTopUpEnabled,
              autoTopUpThreshold: app.settings.autoTopUpThreshold,
              onTopUp: () => _showTopUp(context),
              onAutoTopUp: () => _showAutoTopUp(context),
            );
          }

          if (index == 1) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(4, 18, 4, 10),
              child: Text(
                'Последние транзакции',
                style: TextStyle(
                  color: theme.colorScheme.onSurface,
                  fontSize: 16.5,
                  height: 1.1,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.12,
                ),
              ),
            );
          }

          if (transactions.isEmpty) {
            return const EmptyState(title: 'Нет транзакций', subtitle: 'Операции появятся после пополнения или оплаты');
          }

          final item = transactions[index - 2];

          return RepaintBoundary(
            child: AppCard(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              borderRadius: 18,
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
                            fontWeight: FontWeight.w600,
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
                    style: _walletInter(
                      color: item.amount >= 0 ? AppColors.success : AppColors.danger,
                      fontSize: 15,
                      height: 1,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.1,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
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

bool _isWalletTransaction(WalletTransaction transaction) {
  return transaction.type != 'payment' &&
      transaction.type != 'subscription_paid';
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
    final accentColor = Theme.of(context).colorScheme.primary;

    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: _walletAccentGradient(accentColor),
        ),
        child: Stack(
          children: [
            const Positioned.fill(
              child: CustomPaint(
                painter: _WalletOrangePatternPainter(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Доступно',
                    style: _walletInter(
                      color: Colors.white.withValues(alpha: 0.82),
                      fontSize: 12,
                      height: 1,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    rub(balance),
                    style: _walletSpace(
                      color: Colors.white,
                      fontSize: 42,
                      height: 0.96,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.9,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    autoTopUpEnabled
                        ? 'Автопополнение: ниже ${rub(autoTopUpThreshold)}'
                        : 'Автопополнение: выключено',
                    style: _walletInter(
                      color: Colors.white.withValues(alpha: 0.88),
                      fontSize: 14,
                      height: 1.2,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: _WalletBalanceButton(
                          text: 'Пополнить',
                          icon: Icons.add,
                          onPressed: onTopUp,
                        ),
                      ),
                      const SizedBox(width: 14),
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
            ),
          ],
        ),
      ),
    );
  }
}

LinearGradient _walletAccentGradient(Color color) {
  final hsv = HSVColor.fromColor(color);
  final darkerSaturation = (hsv.saturation + 0.04).clamp(0.0, 1.0).toDouble();
  final darkerValue = (hsv.value * 0.86).clamp(0.0, 1.0).toDouble();
  final lighterSaturation = (hsv.saturation - 0.05).clamp(0.0, 1.0).toDouble();
  final lighterValue = (hsv.value * 1.12).clamp(0.0, 1.0).toDouble();

  return LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      hsv.withSaturation(darkerSaturation).withValue(darkerValue).toColor(),
      color,
      hsv.withSaturation(lighterSaturation).withValue(lighterValue).toColor(),
    ],
  );
}

class _WalletOrangePatternPainter extends CustomPainter {
  const _WalletOrangePatternPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final outerPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 58;

    final innerPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 54;

    final center = Offset(size.width + 4, size.height * 0.93);
    canvas.drawCircle(center, 104, outerPaint);
    canvas.drawCircle(center, 50, innerPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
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
  String _method = 'sbp';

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
            style: _walletInter(
              color: _walletText(context),
              fontSize: 22,
              height: 1.08,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.25,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Сумма'),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _PaymentMethodTile(
                  selected: _method == 'sbp',
                  icon: Icons.qr_code_2_rounded,
                  title: 'СБП',
                  subtitle: 'по номеру телефона',
                  onTap: () => setState(() => _method = 'sbp'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _PaymentMethodTile(
                  selected: _method == 'card',
                  icon: Icons.credit_card_rounded,
                  title: 'Карта',
                  subtitle: 'привязать банк',
                  onTap: () => setState(() => _method = 'card'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _method == 'sbp'
                ? 'Пополнение по СБП: демо-режим до подключения платёжного провайдера.'
                : 'Привязка банковской карты: демо-режим до подключения банка.',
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

class _PaymentMethodTile extends StatelessWidget {
  const _PaymentMethodTile({
    required this.selected,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final bool selected;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = selected ? theme.colorScheme.primary : _walletMuted(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected
              ? theme.colorScheme.primary.withValues(alpha: 0.10)
              : theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected
                ? theme.colorScheme.primary.withValues(alpha: 0.35)
                : theme.colorScheme.onSurface.withValues(alpha: 0.10),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 10),
            Text(
              title,
              style: _walletInter(
                color: _walletText(context),
                fontSize: 14,
                height: 1,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _walletInter(
                color: _walletMuted(context),
                fontSize: 11.5,
                height: 1.1,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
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
            style: _walletInter(
              color: _walletText(context),
              fontSize: 22,
              height: 1.08,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.25,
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
      icon: Icon(icon, size: 21),
      label: Text(
        text,
        style: _walletInter(
          color: Colors.white,
          fontSize: 14,
          height: 1,
          fontWeight: FontWeight.w600,
        ),
      ),
      style: FilledButton.styleFrom(
        backgroundColor: Colors.white.withValues(alpha: 0.22),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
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
          fontWeight: FontWeight.w600,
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
  return TextStyle(
    fontFamily: 'Roboto',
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
