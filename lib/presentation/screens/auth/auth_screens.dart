import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../providers/app_state_scope.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final controller = PageController();
  int page = 0;

  final slides = const [
    _OnboardingSlide(
      icon: Icons.payments_outlined,
      title: 'Все подписки в одном месте',
      text: 'Смотри, сколько тратишь каждый месяц и когда будет следующее списание.',
    ),
    _OnboardingSlide(
      icon: Icons.account_balance_wallet_outlined,
      title: 'Кошелёк и история',
      text: 'Пополняй баланс и следи за операциями внутри сервиса.',
    ),
    _OnboardingSlide(
      icon: Icons.notifications_active_outlined,
      title: 'Не пропускай списания',
      text: 'Настраивай напоминания и планируй траты заранее.',
    ),
  ];

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final isLast = page == slides.length - 1;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: ScreenPadding(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: app.completeOnboarding,
                child: const Text('Пропустить'),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: controller,
                itemCount: slides.length,
                onPageChanged: (value) => setState(() => page = value),
                itemBuilder: (_, index) => slides[index],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                slides.length,
                (index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: page == index ? 24 : 8,
                  height: 8,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: page == index ? AppColors.primary : AppColors.border,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: AppButton(
                text: isLast ? 'Начать' : 'Далее',
                onPressed: () {
                  if (isLast) {
                    app.completeOnboarding();
                  } else {
                    controller.nextPage(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOut,
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingSlide extends StatelessWidget {
  const _OnboardingSlide({
    required this.icon,
    required this.title,
    required this.text,
  });

  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 130,
          height: 130,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 64, color: AppColors.primary),
        ),
        const SizedBox(height: 36),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 14),
        Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16, color: AppColors.muted, height: 1.45),
        ),
      ],
    );
  }
}


class _RussianPhoneInputFormatter extends TextInputFormatter {
  const _RussianPhoneInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final isDeleting = newValue.text.length < oldValue.text.length;
    final oldLocalDigits = _extractRussianPhoneLocalDigits(oldValue.text);
    var localDigits = _extractRussianPhoneLocalDigits(newValue.text);
    var localDigitsBeforeCursor = _localDigitCountBeforeCursor(
      newValue.text,
      newValue.selection.end,
    ).clamp(0, localDigits.length).toInt();

    if (isDeleting && oldLocalDigits == localDigits && localDigits.isNotEmpty) {
      final removeIndex = localDigitsBeforeCursor <= 0
          ? localDigits.length - 1
          : localDigitsBeforeCursor - 1;

      localDigits = localDigits.replaceRange(removeIndex, removeIndex + 1, '');
      localDigitsBeforeCursor = removeIndex.clamp(0, localDigits.length).toInt();
    }

    if (localDigits.isEmpty && isDeleting) {
      return const TextEditingValue(
        text: '',
        selection: TextSelection.collapsed(offset: 0),
      );
    }

    final formatted = localDigits.isEmpty
        ? _formatRussianPhoneInput(newValue.text)
        : _formatRussianPhoneLocalDigits(localDigits);
    final isCursorAtEnd = newValue.selection.end >= newValue.text.length;
    final cursorOffset = isCursorAtEnd
        ? formatted.length
        : _phoneCursorOffsetForLocalDigitCount(
            formatted,
            localDigitsBeforeCursor,
          );

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: cursorOffset),
    );
  }
}

String _formatRussianPhoneInput(String value) {
  final digits = value.replaceAll(RegExp(r'\D'), '');

  if (digits.isEmpty) return '';

  final startsWithRussianPrefix = digits.startsWith('7') || digits.startsWith('8');
  final localDigits = _extractRussianPhoneLocalDigits(value);

  if (localDigits.isEmpty) {
    return startsWithRussianPrefix ? '+7' : '';
  }

  return _formatRussianPhoneLocalDigits(localDigits);
}

String _extractRussianPhoneLocalDigits(String value) {
  final digits = value.replaceAll(RegExp(r'\D'), '');

  if (digits.isEmpty) return '';

  var localDigits = digits;

  if (localDigits.startsWith('7') || localDigits.startsWith('8')) {
    localDigits = localDigits.substring(1);
  }

  if (localDigits.isEmpty || !localDigits.startsWith('9')) {
    return '';
  }

  if (localDigits.length > 10) {
    localDigits = localDigits.substring(0, 10);
  }

  return localDigits;
}

String _formatRussianPhoneLocalDigits(String localDigits) {
  final buffer = StringBuffer('+7');

  buffer.write(' (');
  buffer.write(localDigits.substring(0, _phonePartEnd(localDigits, 3)));

  if (localDigits.length >= 3) {
    buffer.write(')');
  }

  if (localDigits.length > 3) {
    buffer.write(' ');
    buffer.write(localDigits.substring(3, _phonePartEnd(localDigits, 6)));
  }

  if (localDigits.length > 6) {
    buffer.write('-');
    buffer.write(localDigits.substring(6, _phonePartEnd(localDigits, 8)));
  }

  if (localDigits.length > 8) {
    buffer.write('-');
    buffer.write(localDigits.substring(8, _phonePartEnd(localDigits, 10)));
  }

  return buffer.toString();
}

int _localDigitCountBeforeCursor(String value, int cursorOffset) {
  if (cursorOffset <= 0) return 0;

  final safeOffset = cursorOffset > value.length ? value.length : cursorOffset;
  final beforeCursor = value.substring(0, safeOffset);
  final digitsBeforeCursor = beforeCursor.replaceAll(RegExp(r'\D'), '');
  final allDigits = value.replaceAll(RegExp(r'\D'), '');

  if (digitsBeforeCursor.isEmpty) return 0;

  if (allDigits.startsWith('7') || allDigits.startsWith('8')) {
    return digitsBeforeCursor.length - 1;
  }

  return digitsBeforeCursor.length;
}

int _phoneCursorOffsetForLocalDigitCount(String formatted, int localDigitCount) {
  if (formatted.isEmpty) return 0;
  if (localDigitCount <= 0) return formatted.length;

  var countryCodeSkipped = false;
  var seenLocalDigits = 0;

  for (var i = 0; i < formatted.length; i++) {
    final char = formatted[i];
    final isDigit = int.tryParse(char) != null;

    if (!isDigit) continue;

    if (!countryCodeSkipped) {
      countryCodeSkipped = true;
      continue;
    }

    seenLocalDigits++;

    if (seenLocalDigits >= localDigitCount) {
      return i + 1;
    }
  }

  return formatted.length;
}

int _phonePartEnd(String value, int maxEnd) {
  return value.length < maxEnd ? value.length : maxEnd;
}

String? _normalizedRussianMobilePhone(String value) {
  final formatted = _formatRussianPhoneInput(value);
  final digits = formatted.replaceAll(RegExp(r'\D'), '');

  if (digits.length != 11) return null;
  if (!digits.startsWith('79')) return null;

  return formatted;
}

class AuthCredentials {
  const AuthCredentials({required this.phone, required this.displayName});

  final String phone;
  final String? displayName;
}

class AuthFlowScreen extends StatefulWidget {
  const AuthFlowScreen({super.key});

  @override
  State<AuthFlowScreen> createState() => _AuthFlowScreenState();
}

class _AuthFlowScreenState extends State<AuthFlowScreen> {
  String? phone;
  String? displayName;

  @override
  Widget build(BuildContext context) {
    if (phone == null) {
      return PhoneAuthScreen(
        onContinue: (value) => setState(() {
          phone = value.phone;
          displayName = value.displayName;
        }),
      );
    }

    return CodeAuthScreen(
      phone: phone!,
      displayName: displayName,
      onBack: () => setState(() {
        phone = null;
        displayName = null;
      }),
    );
  }
}

class PhoneAuthScreen extends StatefulWidget {
  const PhoneAuthScreen({super.key, required this.onContinue});

  final ValueChanged<AuthCredentials> onContinue;

  @override
  State<PhoneAuthScreen> createState() => _PhoneAuthScreenState();
}

class _PhoneAuthScreenState extends State<PhoneAuthScreen> {
  final phoneController = TextEditingController();
  final displayNameController = TextEditingController();
  bool accepted = false;
  String? error;

  @override
  void dispose() {
    phoneController.dispose();
    displayNameController.dispose();
    super.dispose();
  }

  void submit() {
    final phone = _normalizedRussianMobilePhone(phoneController.text);
    if (phone == null) {
      setState(() => error = 'Введите российский номер в формате +7 (999) 999-99-99');
      return;
    }
    if (!accepted) {
      setState(() => error = 'Нужно принять оферту');
      return;
    }
    final displayName = displayNameController.text.trim();

    widget.onContinue(
      AuthCredentials(
        phone: phone,
        displayName: displayName.isEmpty ? null : displayName,
      ),
    );
  }

  Future<void> _socialLogin(String provider) async {
    FocusScope.of(context).unfocus();
    await AppStateScope.of(context, listen: false).loginWithSocial(provider);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: ScreenPadding(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Spacer(),
            const Text(
              'Вход',
              style: TextStyle(fontSize: 34, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            const Text(
              'Введите телефон. Имя можно добавить по желанию — мы покажем его на главной странице.',
              style: TextStyle(color: AppColors.muted, fontSize: 16),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              inputFormatters: const [_RussianPhoneInputFormatter()],
              decoration: InputDecoration(
                labelText: 'Телефон',
                hintText: '+7 (999) 999-99-99',
                errorText: error,
                counterText: '',
              ),
              onSubmitted: (_) => submit(),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: displayNameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Как к Вам обращаться',
                hintText: 'Например: Анна',
              ),
              onSubmitted: (_) => submit(),
            ),
            const SizedBox(height: 12),
            CheckboxListTile(
              value: accepted,
              contentPadding: EdgeInsets.zero,
              onChanged: (value) => setState(() => accepted = value ?? false),
              title: const Text('Я принимаю оферту'),
              controlAffinity: ListTileControlAffinity.leading,
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: AppButton(text: 'Получить код', onPressed: submit),
            ),
            const SizedBox(height: 18),
            Row(
              children: const [
                Expanded(child: Divider()),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text('или'),
                ),
                Expanded(child: Divider()),
              ],
            ),
            const SizedBox(height: 14),
            _SocialAuthButton(
              icon: Icons.g_mobiledata_rounded,
              label: 'Войти через Google',
              onPressed: () => _socialLogin('Google'),
            ),
            const SizedBox(height: 10),
            _SocialAuthButton(
              icon: Icons.apple_rounded,
              label: 'Войти через Apple',
              onPressed: () => _socialLogin('Apple'),
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}

class _SocialAuthButton extends StatelessWidget {
  const _SocialAuthButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 22),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          foregroundColor: theme.colorScheme.onSurface,
          side: BorderSide(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.14),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
    );
  }
}

class CodeAuthScreen extends StatefulWidget {
  const CodeAuthScreen({
    super.key,
    required this.phone,
    required this.onBack,
    this.displayName,
  });

  final String phone;
  final String? displayName;
  final VoidCallback onBack;

  @override
  State<CodeAuthScreen> createState() => _CodeAuthScreenState();
}

class _CodeAuthScreenState extends State<CodeAuthScreen> {
  final codeController = TextEditingController();
  String? error;
  bool loading = false;

  @override
  void dispose() {
    codeController.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    setState(() {
      loading = true;
      error = null;
    });

    final ok = await AppStateScope.of(context).login(
      widget.phone,
      codeController.text,
      displayName: widget.displayName,
    );

    if (!mounted) return;
    setState(() => loading = false);

    if (!ok) {
      setState(() => error = 'Неверный код. Демо-код: 123456');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: ScreenPadding(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconButton(onPressed: widget.onBack, icon: const Icon(Icons.arrow_back)),
            const Spacer(),
            const Text(
              'Код подтверждения',
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              'Мы отправили демо-код на ${widget.phone}. Используй 123456.',
              style: const TextStyle(color: AppColors.muted, fontSize: 16),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: codeController,
              keyboardType: TextInputType.number,
              maxLength: 6,
              decoration: InputDecoration(
                labelText: 'Код',
                hintText: '123456',
                errorText: error,
                counterText: '',
              ),
              onSubmitted: (_) => submit(),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: AppButton(
                text: loading ? 'Проверяем...' : 'Войти',
                onPressed: loading ? null : submit,
              ),
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}
