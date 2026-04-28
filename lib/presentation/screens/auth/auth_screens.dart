import 'package:flutter/material.dart';

import 'package:my_subscriptions_app/presentation/providers/app_state_scope.dart';
import 'package:my_subscriptions_app/core/constants/app_colors.dart';
import 'package:my_subscriptions_app/core/widgets/app_widgets.dart';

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
      text: 'Пополняй баланс, отмечай оплаты и следи за всеми операциями.',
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
            color: AppColors.primary.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 64, color: AppColors.primary),
        ),
        const SizedBox(height: 36),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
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

class AuthFlowScreen extends StatefulWidget {
  const AuthFlowScreen({super.key});

  @override
  State<AuthFlowScreen> createState() => _AuthFlowScreenState();
}

class _AuthFlowScreenState extends State<AuthFlowScreen> {
  String? phone;

  @override
  Widget build(BuildContext context) {
    if (phone == null) {
      return PhoneAuthScreen(
        onContinue: (value) => setState(() => phone = value),
      );
    }

    return CodeAuthScreen(
      phone: phone!,
      onBack: () => setState(() => phone = null),
    );
  }
}

class PhoneAuthScreen extends StatefulWidget {
  const PhoneAuthScreen({super.key, required this.onContinue});

  final ValueChanged<String> onContinue;

  @override
  State<PhoneAuthScreen> createState() => _PhoneAuthScreenState();
}

class _PhoneAuthScreenState extends State<PhoneAuthScreen> {
  final phoneController = TextEditingController();
  bool accepted = false;
  String? error;

  @override
  void dispose() {
    phoneController.dispose();
    super.dispose();
  }

  void submit() {
    final phone = phoneController.text.trim();
    if (phone.length < 6) {
      setState(() => error = 'Введите номер телефона');
      return;
    }
    if (!accepted) {
      setState(() => error = 'Нужно принять оферту');
      return;
    }
    widget.onContinue(phone);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ScreenPadding(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Spacer(),
            const Text(
              'Вход',
              style: TextStyle(fontSize: 34, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 8),
            const Text(
              'Введите телефон. Для демо подойдёт любой номер.',
              style: TextStyle(color: AppColors.muted, fontSize: 16),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: 'Телефон',
                hintText: '+7 999 123-45-67',
                errorText: error,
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
            const Spacer(),
          ],
        ),
      ),
    );
  }
}

class CodeAuthScreen extends StatefulWidget {
  const CodeAuthScreen({super.key, required this.phone, required this.onBack});

  final String phone;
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

    final ok = await AppStateScope.of(context).login(widget.phone, codeController.text);

    if (!mounted) return;
    setState(() => loading = false);

    if (!ok) {
      setState(() => error = 'Неверный код. Демо-код: 123456');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ScreenPadding(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconButton(onPressed: widget.onBack, icon: const Icon(Icons.arrow_back)),
            const Spacer(),
            const Text(
              'Код подтверждения',
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900),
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
