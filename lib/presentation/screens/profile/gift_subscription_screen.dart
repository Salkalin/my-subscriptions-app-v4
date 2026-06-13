part of 'profile_screen.dart';

class _GiftSubscriptionScreen extends StatefulWidget {
  const _GiftSubscriptionScreen();

  @override
  State<_GiftSubscriptionScreen> createState() => _GiftSubscriptionScreenState();
}

class _GiftSubscriptionScreenState extends State<_GiftSubscriptionScreen> {
  int _selectedServiceIndex = 0;
  int? _selectedRecipientIndex;
  int _selectedTermIndex = 0;
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _messageController = TextEditingController(
    text: 'С днём рождения! Наслаждайся 🎁',
  );

  @override
  void dispose() {
    _emailController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final app = AppStateScope.of(context);
    final services = _buildGiftServices(app);
    final safeServiceIndex = services.isEmpty
        ? 0
        : _selectedServiceIndex.clamp(0, services.length - 1).toInt();
    final service = services.isEmpty ? null : services[safeServiceIndex];
    final term = _giftTerms[_selectedTermIndex];
    final recipient = _selectedRecipientTitle;
    final draft = _buildGiftOrderDraft(
      service: service,
      term: term,
      recipientTitle: recipient,
      message: _messageController.text,
    );

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _RewardsBackButton(
                  onTap: () => Navigator.of(context).maybePop(),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Подарить подписку',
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
                      const SizedBox(height: 4),
                      Text(
                        'Выберите нашу подписку, получателя и срок',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: colorScheme.onSurface.withValues(alpha: 0.52),
                          fontSize: 15.5,
                          height: 1.12,
                          fontWeight: FontWeight.w400,
                          letterSpacing: -0.12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            _GiftProfileCard(
              padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _GiftSectionTitle('1. Выберите подписку'),
                  const SizedBox(height: 18),
                  if (services.isEmpty)
                    const EmptyState(
                      title: 'Подписки недоступны',
                      subtitle: 'Сейчас можно подарить Pro, Premium или Author.',
                    )
                  else
                    ...List.generate(services.length, (index) {
                    final item = services[index];
                    return _GiftServiceTile(
                      service: item,
                      selected: safeServiceIndex == index,
                      onTap: () => setState(() => _selectedServiceIndex = index),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _GiftProfileCard(
              padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _GiftSectionTitle('2. Кому подарок'),
                  const SizedBox(height: 18),
                  ...List.generate(_giftRecipients.length, (index) {
                    final recipient = _giftRecipients[index];
                    return _GiftRecipientTile(
                      recipient: recipient,
                      selected: _selectedRecipientIndex == index,
                      onTap: () => setState(() {
                        _selectedRecipientIndex = index;
                        _emailController.clear();
                      }),
                    );
                  }),
                  const SizedBox(height: 14),
                  _GiftEmailButton(onTap: _showEmailRecipientDialog),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _GiftProfileCard(
              padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _GiftSectionTitle('3. Срок подписки'),
                  const SizedBox(height: 16),
                  _GiftTermSelector(
                    terms: _giftTerms,
                    selectedIndex: _selectedTermIndex,
                    onChanged: (index) => setState(() => _selectedTermIndex = index),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _GiftProfileCard(
              padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _GiftSectionTitle('4. Сообщение (опционально)'),
                  const SizedBox(height: 16),
                  _GiftMessageBox(controller: _messageController),
                ],
              ),
            ),
            const SizedBox(height: 18),
            _GiftSummaryCard(
              service: draft.serviceTitle,
              recipient: draft.recipientTitle,
              term: draft.termTitle,
              total: draft.totalText,
            ),
            const SizedBox(height: 14),
            _GiftCheckoutButton(onTap: () => _checkoutGift(draft)),
            const SizedBox(height: 12),
            Text(
              '+50 баллов после оплаты',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colorScheme.onSurface.withValues(alpha: 0.68),
                fontSize: 14.5,
                height: 1.2,
                fontWeight: FontWeight.w400,
                letterSpacing: -0.08,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String get _selectedRecipientTitle {
    if (_selectedRecipientIndex != null) {
      return _giftRecipients[_selectedRecipientIndex!].name;
    }

    final email = _emailController.text.trim();
    if (email.isNotEmpty) return email;

    return '—';
  }

  Future<void> _showEmailRecipientDialog() async {
    final email = await showDialog<String>(
      context: context,
      builder: (context) {
        return _GiftEmailRecipientDialog(
          initialEmail: _emailController.text.trim(),
        );
      },
    );

    if (!mounted || email == null) return;

    final normalizedEmail = email.trim().toLowerCase();
    if (!_isValidGiftEmail(normalizedEmail)) {
      _showGiftMessage('Введите корректную почту получателя');
      return;
    }

    setState(() {
      _emailController.text = normalizedEmail;
      _selectedRecipientIndex = null;
    });
    _showGiftMessage('Получатель добавлен');
  }

  Future<void> _checkoutGift(_GiftOrderDraft draft) async {
    if (draft.serviceTitle == '—') {
      _showGiftMessage('Сначала добавьте активную подписку');
      return;
    }

    if (draft.recipientTitle == '—') {
      _showGiftMessage('Выберите получателя подарка');
      return;
    }

    await Clipboard.setData(ClipboardData(text: draft.shareText));
    if (!mounted) return;

    await showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Подарок подготовлен'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Подписка: ${draft.serviceTitle}'),
            const SizedBox(height: 6),
            Text('Получатель: ${draft.recipientTitle}'),
            const SizedBox(height: 6),
            Text('Срок: ${draft.termTitle}'),
            const SizedBox(height: 6),
            Text('Итого: ${draft.totalText}'),
            const SizedBox(height: 12),
            const Text('Данные подарка уже скопированы в буфер обмена.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Готово'),
          ),
        ],
      ),
    );
  }

  void _showGiftMessage(String message) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}



class _GiftEmailRecipientDialog extends StatefulWidget {
  const _GiftEmailRecipientDialog({required this.initialEmail});

  final String initialEmail;

  @override
  State<_GiftEmailRecipientDialog> createState() => _GiftEmailRecipientDialogState();
}

class _GiftEmailRecipientDialogState extends State<_GiftEmailRecipientDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Email получателя'),
      content: TextField(
        controller: _controller,
        keyboardType: TextInputType.emailAddress,
        textInputAction: TextInputAction.done,
        decoration: const InputDecoration(
          hintText: 'example@mail.ru',
        ),
        onSubmitted: (_) => Navigator.of(context).pop(_controller.text.trim()),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Отмена'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
          child: const Text('Готово'),
        ),
      ],
    );
  }
}

class _GiftProfileCard extends StatelessWidget {
  const _GiftProfileCard({required this.child, this.padding});

  final Widget child;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: colorScheme.onSurface.withValues(alpha: isDark ? 0.12 : 0.06),
        ),
        boxShadow: [
          if (!isDark)
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.035),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
        ],
      ),
      child: child,
    );
  }
}

class _GiftSectionTitle extends StatelessWidget {
  const _GiftSectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        color: Theme.of(context).colorScheme.onSurface,
        fontSize: 18,
        height: 1.12,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.35,
      ),
    );
  }
}

class _GiftServiceTile extends StatelessWidget {
  const _GiftServiceTile({required this.service, required this.selected, required this.onTap});

  final _GiftServiceData service;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          constraints: const BoxConstraints(minHeight: 76),
          padding: const EdgeInsets.fromLTRB(14, 11, 14, 11),
          decoration: BoxDecoration(
            color: selected ? colorScheme.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: selected
                  ? colorScheme.onSurface
                  : Colors.transparent,
              width: selected ? 2.2 : 1,
            ),
          ),
          child: Row(
            children: [
              _GiftServiceLogo(service: service),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      service.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colorScheme.onSurface,
                        fontSize: 15.8,
                        height: 1.1,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.22,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      service.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colorScheme.onSurface.withValues(alpha: isDark ? 0.56 : 0.48),
                        fontSize: 13.5,
                        height: 1.1,
                        fontWeight: FontWeight.w400,
                        letterSpacing: -0.08,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '${service.price} ₽',
                style: TextStyle(
                  color: colorScheme.onSurface,
                  fontSize: 16.5,
                  height: 1.1,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GiftServiceLogo extends StatelessWidget {
  const _GiftServiceLogo({required this.service});

  final _GiftServiceData service;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: service.colors,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: service.icon != null
          ? Icon(service.icon, color: Colors.white, size: 28)
          : Text(
              service.logoText ?? '',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 27,
                height: 1,
                fontWeight: FontWeight.w500,
              ),
            ),
    );
  }
}

class _GiftRecipientTile extends StatelessWidget {
  const _GiftRecipientTile({required this.recipient, required this.selected, required this.onTap});

  final _GiftRecipientData recipient;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: recipient.color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? colorScheme.onSurface : Colors.transparent,
                  width: 2,
                ),
              ),
              child: Text(
                recipient.initials,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  height: 1,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                recipient.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: colorScheme.onSurface,
                  fontSize: 15.8,
                  height: 1.1,
                  fontWeight: FontWeight.w600,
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

class _GiftEmailButton extends StatelessWidget {
  const _GiftEmailButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: colorScheme.onSurface.withValues(alpha: 0.12)),
        ),
        child: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.mail_rounded, size: 18, color: colorScheme.onSurface),
            const SizedBox(width: 10),
            Text(
              'Отправить по email',
              style: TextStyle(
                color: colorScheme.onSurface,
                fontSize: 15,
                height: 1.1,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.18,
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }
}

class _GiftTermSelector extends StatelessWidget {
  const _GiftTermSelector({required this.terms, required this.selectedIndex, required this.onChanged});

  final List<_GiftTermData> terms;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  Alignment get _alignment {
    switch (selectedIndex) {
      case 1:
        return Alignment.center;
      case 2:
        return Alignment.centerRight;
      case 0:
      default:
        return Alignment.centerLeft;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: 58,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colorScheme.onSurface.withValues(alpha: isDark ? 0.08 : 0.045),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: _alignment,
            child: FractionallySizedBox(
              widthFactor: 1 / 3,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    if (!isDark)
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                  ],
                ),
              ),
            ),
          ),
          Row(
            children: List.generate(terms.length, (index) {
              final term = terms[index];
              final selected = selectedIndex == index;
              return Expanded(
                child: InkWell(
                  onTap: () => onChanged(index),
                  borderRadius: BorderRadius.circular(15),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          term.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: colorScheme.onSurface.withValues(alpha: selected ? 1 : 0.68),
                            fontSize: 13.8,
                            height: 1.1,
                            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                            letterSpacing: -0.12,
                          ),
                        ),
                        if (term.discount != null) ...[
                          const SizedBox(height: 3),
                          Text(
                            term.discount!,
                            style: const TextStyle(
                              color: Color(0xFFFF5A1F),
                              fontSize: 11,
                              height: 1,
                              fontWeight: FontWeight.w500,
                              letterSpacing: -0.05,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _GiftMessageBox extends StatelessWidget {
  const _GiftMessageBox({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      height: 92,
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      decoration: BoxDecoration(
        color: colorScheme.onSurface.withValues(alpha: 0.025),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colorScheme.onSurface.withValues(alpha: 0.10)),
      ),
      alignment: Alignment.topLeft,
      child: TextField(
        controller: controller,
        maxLines: 3,
        minLines: 1,
        maxLength: 120,
        decoration: const InputDecoration(
          border: InputBorder.none,
          counterText: '',
          isCollapsed: true,
        ),
        style: TextStyle(
          color: colorScheme.onSurface.withValues(alpha: 0.68),
          fontSize: 15.5,
          height: 1.2,
          fontWeight: FontWeight.w400,
          letterSpacing: -0.12,
        ),
      ),
    );
  }
}

class _GiftSummaryCard extends StatelessWidget {
  const _GiftSummaryCard({required this.service, required this.recipient, required this.term, required this.total});

  final String service;
  final String recipient;
  final String term;
  final String total;

  @override
  Widget build(BuildContext context) {
    const cardColor = Color(0xFF1A1814);
    const dividerColor = Color(0xFF37322C);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          if (Theme.of(context).brightness == Brightness.light)
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 20,
              offset: const Offset(0, 9),
            ),
        ],
      ),
      child: Column(
        children: [
          _GiftSummaryLine(title: 'Подписка', value: service),
          const _GiftSummaryDivider(color: dividerColor),
          _GiftSummaryLine(title: 'Получатель', value: recipient),
          const _GiftSummaryDivider(color: dividerColor),
          _GiftSummaryLine(title: 'Срок', value: term),
          const _GiftSummaryDivider(color: dividerColor),
          _GiftSummaryLine(title: 'Итого', value: total, important: true),
        ],
      ),
    );
  }
}

class _GiftSummaryLine extends StatelessWidget {
  const _GiftSummaryLine({required this.title, required this.value, this.important = false});

  final String title;
  final String value;
  final bool important;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              color: Colors.white.withValues(alpha: important ? 1 : 0.64),
              fontSize: important ? 17 : 14.5,
              height: 1.1,
              fontWeight: important ? FontWeight.w700 : FontWeight.w400,
              letterSpacing: -0.12,
            ),
          ),
        ),
        Flexible(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.right,
            style: TextStyle(
              color: Colors.white.withValues(alpha: important ? 1 : 0.88),
              fontSize: important ? 17 : 14.5,
              height: 1.1,
              fontWeight: important ? FontWeight.w700 : FontWeight.w400,
              letterSpacing: -0.12,
            ),
          ),
        ),
      ],
    );
  }
}

class _GiftSummaryDivider extends StatelessWidget {
  const _GiftSummaryDivider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Divider(height: 1, thickness: 1, color: color),
    );
  }
}

class _GiftCheckoutButton extends StatelessWidget {
  const _GiftCheckoutButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF14120F),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: const SizedBox(
          height: 58,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.card_giftcard_rounded, color: Colors.white, size: 19),
              SizedBox(width: 10),
              Text(
                'Оформить подарок',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15.5,
                  height: 1.1,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

