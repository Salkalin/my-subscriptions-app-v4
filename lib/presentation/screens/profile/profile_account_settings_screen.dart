part of 'profile_screen.dart';

class _ProfileAccountSettingsScreen extends StatefulWidget {
  const _ProfileAccountSettingsScreen();

  @override
  State<_ProfileAccountSettingsScreen> createState() =>
      _ProfileAccountSettingsScreenState();
}

class _ProfileAccountSettingsScreenState
    extends State<_ProfileAccountSettingsScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _birthDateController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _countryController;
  late final TextEditingController _cityController;
  late final TextEditingController _budgetLimitController;

  static const _genderOptions = <String>[
    'Мужской',
    'Женский',
    'Не указывать',
    'Другое',
  ];

  static const _countryOptions = <String>[
    'Россия',
    'Армения',
    'Азербайджан',
    'Беларусь',
    'Казахстан',
    'Кыргызстан',
    'Молдова',
    'Таджикистан',
    'Туркменистан',
    'Узбекистан',
  ];

  static const _cityOptions = <String>[
    'Махачкала',
    'Дербент',
    'Каспийск',
    'Хасавюрт',
    'Буйнакск',
    'Избербаш',
    'Кизляр',
    'Ростов-на-Дону',
    'Москва',
    'Санкт-Петербург',
  ];

  static const _currencyOptions = <_ProfileCurrencyOption>[
    _ProfileCurrencyOption(symbol: '₽', title: 'Рубль'),
    _ProfileCurrencyOption(symbol: r'$', title: 'Доллар'),
    _ProfileCurrencyOption(symbol: '€', title: 'Евро'),
  ];

  late String _selectedGender;
  late String _selectedCurrency;
  late String _initialGender;
  late String _initialCountry;
  late String _initialCity;
  late String _initialCurrency;
  late String _initialBudgetLimit;

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final app = AppStateScope.of(context, listen: false);

    _nameController = TextEditingController(text: app.displayName ?? '');
    _birthDateController = TextEditingController(
      text: _formatBirthDate(app.profileBirthDateValue),
    );
    _emailController = TextEditingController(text: app.profileEmail ?? '');
    _phoneController = TextEditingController(
      text: _normalizedRussianMobilePhone(app.phone ?? '') ?? '',
    );
    _countryController = TextEditingController(text: 'Россия');
    _cityController = TextEditingController();
    _budgetLimitController = TextEditingController();

    _selectedGender = 'Мужской';
    _selectedCurrency = '₽';
    _initialGender = _selectedGender;
    _initialCountry = _countryController.text;
    _initialCity = _cityController.text;
    _initialCurrency = _selectedCurrency;
    _initialBudgetLimit = _budgetLimitController.text;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _birthDateController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _countryController.dispose();
    _cityController.dispose();
    _budgetLimitController.dispose();
    super.dispose();
  }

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
                    'Редактирование профиля',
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
            _buildMainDataCard(),
            const SizedBox(height: 12),
            _buildGenderCard(),
            const SizedBox(height: 12),
            _buildLocationCard(),
            const SizedBox(height: 12),
            _buildCurrencyCard(),
            const SizedBox(height: 12),
            _buildBudgetCard(),
            const SizedBox(height: 18),
            SizedBox(
              height: 50,
              child: FilledButton(
                onPressed: _isSaving ? null : _save,
                style: FilledButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(17),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 15.5,
                    height: 1.05,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.2,
                  ),
                ),
                child: Text(_isSaving ? 'Сохранение...' : 'Сохранить'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainDataCard() {
    return _ProfileSettingsCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _ProfileSettingsSectionTitle('Основные данные'),
          const SizedBox(height: 14),
          _ProfileAccountCompactTextField(
            controller: _nameController,
            label: 'Имя',
            hintText: 'Тестировщик',
            prefixIcon: Icons.person_rounded,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 12),
          _ProfileAccountCompactTextField(
            controller: _birthDateController,
            label: 'Дата рождения',
            hintText: 'Дата рождения',
            prefixIcon: Icons.cake_rounded,
            keyboardType: TextInputType.datetime,
            inputFormatters: const [_BirthDateInputFormatter()],
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 12),
          _ProfileAccountCompactTextField(
            controller: _emailController,
            label: 'Почта',
            hintText: 'Почта',
            prefixIcon: Icons.alternate_email_rounded,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 12),
          _ProfileAccountCompactTextField(
            controller: _phoneController,
            label: 'Телефон',
            hintText: '+7 (999) 999-99-99',
            prefixIcon: Icons.phone_rounded,
            keyboardType: TextInputType.phone,
            inputFormatters: const [_RussianPhoneInputFormatter()],
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _save(),
          ),

        ],
      ),
    );
  }

  Widget _buildGenderCard() {
    return _ProfileSettingsCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _ProfileSettingsSectionTitle('Пол'),
          const SizedBox(height: 14),
          _ProfileGenderGrid(
            options: _genderOptions,
            selectedValue: _selectedGender,
            onSelected: (value) => setState(() => _selectedGender = value),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationCard() {
    return _ProfileSettingsCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _ProfileSettingsSectionTitle('Местоположение'),
          const SizedBox(height: 14),
          _ProfileAccountPickerTextField(
            controller: _countryController,
            label: 'Страна',
            hintText: 'Страна',
            prefixIcon: Icons.public_rounded,
            options: _countryOptions,
            textInputAction: TextInputAction.next,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          _ProfileAccountPickerTextField(
            controller: _cityController,
            label: 'Город',
            hintText: 'Город',
            prefixIcon: Icons.location_on_rounded,
            options: _cityOptions,
            textInputAction: TextInputAction.next,
          ),
        ],
      ),
    );
  }

  Widget _buildCurrencyCard() {
    return _ProfileSettingsCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _ProfileSettingsSectionTitle('Валюта отображения'),
          const SizedBox(height: 14),
          Row(
            children: [
              for (var i = 0; i < _currencyOptions.length; i++) ...[
                Expanded(
                  child: _ProfileCurrencyChoice(
                    option: _currencyOptions[i],
                    selected: _selectedCurrency == _currencyOptions[i].symbol,
                    onTap: () => setState(
                      () => _selectedCurrency = _currencyOptions[i].symbol,
                    ),
                  ),
                ),
                if (i != _currencyOptions.length - 1) const SizedBox(width: 8),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBudgetCard() {
    return _ProfileSettingsCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _ProfileSettingsSectionTitle('Бюджетный лимит'),
          const SizedBox(height: 14),
          _ProfileAccountCompactTextField(
            controller: _budgetLimitController,
            label: 'Лимит на подписки в месяц',
            hintText: '0',
            keyboardType: TextInputType.number,
            suffixText: '${_selectedCurrency} / мес',
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _save(),
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    if (_isSaving) return;

    final app = AppStateScope.of(context, listen: false);
    final normalizedName = _normalizeText(_nameController.text);
    final normalizedEmail = _normalizeText(_emailController.text);
    final normalizedPhone = _normalizePhone(_phoneController.text);
    final birthDateText = _birthDateController.text.trim();
    final birthDate = _parseBirthDate(birthDateText);
    final birthDateIso = birthDate == null ? null : _toBirthDateIso(birthDate);
    final currentPhone = _normalizedRussianMobilePhone(app.phone ?? '') ?? '';

    final validationError = _validateProfileDetails(
      name: normalizedName,
      birthDateText: birthDateText,
      birthDate: birthDate,
      email: normalizedEmail,
      phone: _phoneController.text.trim(),
    );

    if (validationError != null) {
      _showMessage(validationError);
      return;
    }

    final hasAccountChanges = normalizedName != (app.displayName ?? '') ||
        normalizedEmail != (app.profileEmail ?? '') ||
        birthDateIso != app.profileBirthDate ||
        normalizedPhone != currentPhone;
    final hasLocalProfileChanges = _selectedGender != _initialGender ||
        _normalizeText(_countryController.text) != _initialCountry ||
        _normalizeText(_cityController.text) != _initialCity ||
        _selectedCurrency != _initialCurrency ||
        _normalizeText(_budgetLimitController.text) != _initialBudgetLimit;

    if (!hasAccountChanges && !hasLocalProfileChanges) {
      _showMessage('Изменений нет');
      return;
    }

    setState(() => _isSaving = true);

    try {
      if (hasAccountChanges) {
        await app.updateProfileDetails(
          displayName: normalizedName,
          profileBirthDate: birthDateIso,
          profileEmail: normalizedEmail,
          phone: normalizedPhone,
        );
      }

      if (!mounted) return;

      _nameController.text = normalizedName;
      _emailController.text = normalizedEmail;
      _birthDateController.text = _formatBirthDate(birthDate);
      _phoneController.text = normalizedPhone;
      _countryController.text = _normalizeText(_countryController.text);
      _cityController.text = _normalizeText(_cityController.text);
      _budgetLimitController.text = _normalizeText(_budgetLimitController.text);
      _initialGender = _selectedGender;
      _initialCountry = _countryController.text;
      _initialCity = _cityController.text;
      _initialCurrency = _selectedCurrency;
      _initialBudgetLimit = _budgetLimitController.text;

      _showMessage('Данные аккаунта обновлены');
    } catch (_) {
      if (!mounted) return;
      _showMessage('Не удалось сохранить данные');
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  String _normalizeText(String value) {
    return value.trim().replaceAll(RegExp(r'\s+'), ' ');
  }

  String? _validateProfileDetails({
    required String name,
    required String birthDateText,
    required DateTime? birthDate,
    required String email,
    required String phone,
  }) {
    if (name.isEmpty) {
      return 'Введите имя';
    }

    if (name.length < 2) {
      return 'Имя должно быть не короче 2 символов';
    }

    if (name.length > 40) {
      return 'Имя должно быть не длиннее 40 символов';
    }

    if (birthDateText.isNotEmpty && birthDate == null) {
      return 'Введите дату рождения в формате дд.мм.гггг';
    }

    if (birthDate != null && !_isValidBirthDate(birthDate)) {
      return 'Введите корректную дату рождения';
    }

    if (email.isNotEmpty && !_isValidEmail(email)) {
      return 'Введите корректную почту';
    }

    if (phone.isNotEmpty && _normalizedRussianMobilePhone(phone) == null) {
      return 'Введите корректный телефон';
    }

    return null;
  }

  bool _isValidEmail(String value) {
    return RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value);
  }

  DateTime? _parseBirthDate(String value) {
    if (value.isEmpty) return null;

    final match = RegExp(r'^(\d{2})\.(\d{2})\.(\d{4})$').firstMatch(value);
    if (match == null) return null;

    final day = int.tryParse(match.group(1)!);
    final month = int.tryParse(match.group(2)!);
    final year = int.tryParse(match.group(3)!);

    if (day == null || month == null || year == null) return null;

    final date = DateTime(year, month, day);
    if (date.year != year || date.month != month || date.day != day) {
      return null;
    }

    return date;
  }

  bool _isValidBirthDate(DateTime birthDate) {
    final today = DateTime.now();
    final currentDate = DateTime(today.year, today.month, today.day);
    final selectedDate = DateTime(birthDate.year, birthDate.month, birthDate.day);

    if (selectedDate.isAfter(currentDate)) {
      return false;
    }

    final age = _calculateAge(birthDate);
    return age >= 1 && age <= 120;
  }

  int _calculateAge(DateTime birthDate) {
    final now = DateTime.now();
    var age = now.year - birthDate.year;

    final hadBirthdayThisYear = now.month > birthDate.month ||
        (now.month == birthDate.month && now.day >= birthDate.day);

    if (!hadBirthdayThisYear) {
      age--;
    }

    return age;
  }

  String _formatBirthDate(DateTime? value) {
    if (value == null) return '';

    final day = value.day.toString().padLeft(2, '0');
    final month = value.month.toString().padLeft(2, '0');
    final year = value.year.toString().padLeft(4, '0');

    return '$day.$month.$year';
  }

  String _toBirthDateIso(DateTime value) {
    final month = value.month.toString().padLeft(2, '0');
    final day = value.day.toString().padLeft(2, '0');

    return '${value.year}-$month-$day';
  }

  String _normalizePhone(String value) {
    if (value.trim().isEmpty) return '';
    return _normalizedRussianMobilePhone(value) ?? value.trim();
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }
}

class _BirthDateInputFormatter extends TextInputFormatter {
  const _BirthDateInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final limitedDigits = digits.length > 8 ? digits.substring(0, 8) : digits;
    final buffer = StringBuffer();

    for (var i = 0; i < limitedDigits.length; i++) {
      if (i == 2 || i == 4) {
        buffer.write('.');
      }
      buffer.write(limitedDigits[i]);
    }

    final formatted = buffer.toString();

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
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

class _ProfileCurrencyOption {
  const _ProfileCurrencyOption({
    required this.symbol,
    required this.title,
  });

  final String symbol;
  final String title;
}

class _ProfileAccountCompactTextField extends StatelessWidget {
  const _ProfileAccountCompactTextField({
    required this.controller,
    required this.label,
    required this.hintText,
    this.keyboardType,
    this.inputFormatters,
    this.textInputAction,
    this.onSubmitted,
    this.suffixText,
    this.prefixIcon,
  });

  final TextEditingController controller;
  final String label;
  final String hintText;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final String? suffixText;
  final IconData? prefixIcon;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final muted = colorScheme.onSurface.withValues(alpha: 0.52);

    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      textInputAction: textInputAction,
      onSubmitted: onSubmitted,
      style: TextStyle(
        color: colorScheme.onSurface,
        fontSize: 14.5,
        height: 1.12,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
      ),
      decoration: InputDecoration(
        isDense: true,
        labelText: label,
        hintText: hintText,
        suffixText: suffixText,
        prefixIcon: prefixIcon == null
            ? null
            : Icon(prefixIcon, size: 19, color: colorScheme.primary),
        prefixIconConstraints: const BoxConstraints(minWidth: 42),
        floatingLabelBehavior: FloatingLabelBehavior.always,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 13,
          vertical: 15,
        ),
        labelStyle: TextStyle(
          color: muted,
          fontSize: 12.5,
          height: 1,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.12,
        ),
        hintStyle: TextStyle(
          color: colorScheme.onSurface.withValues(alpha: 0.32),
          fontSize: 14.5,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
        ),
        suffixStyle: TextStyle(
          color: colorScheme.onSurface.withValues(alpha: 0.48),
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        filled: true,
        fillColor: colorScheme.onSurface.withValues(alpha: 0.045),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(
            color: colorScheme.onSurface.withValues(alpha: 0.075),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(
            color: colorScheme.onSurface.withValues(alpha: 0.075),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.2),
        ),
      ),
    );
  }
}


class _ProfileAccountPickerTextField extends StatefulWidget {
  const _ProfileAccountPickerTextField({
    required this.controller,
    required this.label,
    required this.hintText,
    required this.options,
    this.prefixIcon,
    this.textInputAction,
    this.onChanged,
  });

  final TextEditingController controller;
  final String label;
  final String hintText;
  final List<String> options;
  final IconData? prefixIcon;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;

  @override
  State<_ProfileAccountPickerTextField> createState() =>
      _ProfileAccountPickerTextFieldState();
}

class _ProfileAccountPickerTextFieldState
    extends State<_ProfileAccountPickerTextField> {
  final LayerLink _layerLink = LayerLink();
  late final FocusNode _focusNode;
  OverlayEntry? _overlayEntry;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
    _focusNode.addListener(_handleFocusChanged);
    widget.controller.addListener(_handleTextChanged);
  }

  @override
  void didUpdateWidget(covariant _ProfileAccountPickerTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_handleTextChanged);
      widget.controller.addListener(_handleTextChanged);
    }
  }

  @override
  void dispose() {
    _removeOptionsOverlay();
    widget.controller.removeListener(_handleTextChanged);
    _focusNode.removeListener(_handleFocusChanged);
    _focusNode.dispose();
    super.dispose();
  }

  void _handleFocusChanged() {
    if (_focusNode.hasFocus) {
      _showOptionsOverlay();
      return;
    }

    Future<void>.delayed(const Duration(milliseconds: 120), () {
      if (mounted && !_focusNode.hasFocus) {
        _removeOptionsOverlay();
      }
    });
  }

  void _handleTextChanged() {
    if (_focusNode.hasFocus) {
      _showOptionsOverlay();
      _overlayEntry?.markNeedsBuild();
    }
  }

  void _showOptionsOverlay() {
    if (_overlayEntry != null) {
      _overlayEntry!.markNeedsBuild();
      return;
    }

    final overlay = Overlay.of(context);
    _overlayEntry = OverlayEntry(builder: _buildOptionsOverlay);
    overlay.insert(_overlayEntry!);
  }

  void _removeOptionsOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  List<String> _filteredOptions() {
    final query = widget.controller.text.trim().toLowerCase();

    if (query.isEmpty) return widget.options;

    return widget.options
        .where((option) => option.toLowerCase().contains(query))
        .toList(growable: false);
  }

  Widget _buildOptionsOverlay(BuildContext context) {
    final renderBox = this.context.findRenderObject() as RenderBox?;
    final fieldSize = renderBox?.size ?? Size.zero;
    final colorScheme = Theme.of(context).colorScheme;
    final filteredOptions = _filteredOptions();
    final selectedText = widget.controller.text.trim();

    return Positioned.fill(
      child: IgnorePointer(
        ignoring: false,
        child: Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: () {
                  _focusNode.unfocus();
                  _removeOptionsOverlay();
                },
              ),
            ),
            CompositedTransformFollower(
              link: _layerLink,
              showWhenUnlinked: false,
              targetAnchor: Alignment.bottomLeft,
              followerAnchor: Alignment.topLeft,
              offset: const Offset(0, 6),
              child: Material(
                color: Colors.transparent,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: fieldSize.width,
                    maxWidth: fieldSize.width,
                    maxHeight: 210,
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colorScheme.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: colorScheme.onSurface.withValues(alpha: 0.08),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: colorScheme.shadow.withValues(alpha: 0.10),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: filteredOptions.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 13,
                            ),
                            child: Text(
                              'Можно ввести вручную',
                              style: TextStyle(
                                color: colorScheme.onSurface.withValues(
                                  alpha: 0.46,
                                ),
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                letterSpacing: -0.12,
                              ),
                            ),
                          )
                        : ListView.separated(
                            shrinkWrap: true,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 6,
                            ),
                            itemCount: filteredOptions.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 2),
                            itemBuilder: (context, index) {
                              final option = filteredOptions[index];
                              final selected = option == selectedText;

                              return Material(
                                color: selected
                                    ? colorScheme.primary.withValues(alpha: 0.08)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(12),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(12),
                                  onTap: () {
                                    widget.controller.text = option;
                                    widget.controller.selection =
                                        TextSelection.collapsed(
                                      offset: option.length,
                                    );
                                    widget.onChanged?.call(option);
                                    _focusNode.unfocus();
                                    _removeOptionsOverlay();
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 10,
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            option,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: selected
                                                  ? colorScheme.primary
                                                  : colorScheme.onSurface,
                                              fontSize: 13.5,
                                              height: 1.05,
                                              fontWeight: selected
                                                  ? FontWeight.w800
                                                  : FontWeight.w700,
                                              letterSpacing: -0.15,
                                            ),
                                          ),
                                        ),
                                        if (selected)
                                          Icon(
                                            Icons.check_rounded,
                                            size: 18,
                                            color: colorScheme.primary,
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return CompositedTransformTarget(
      link: _layerLink,
      child: TextField(
        controller: widget.controller,
        focusNode: _focusNode,
        textInputAction: widget.textInputAction,
        onChanged: (value) {
          widget.onChanged?.call(value);
          _showOptionsOverlay();
        },
        onTap: _showOptionsOverlay,
        style: TextStyle(
          color: colorScheme.onSurface,
          fontSize: 14.5,
          height: 1.12,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
        decoration: InputDecoration(
          isDense: true,
          labelText: widget.label,
          hintText: widget.hintText,
          prefixIcon: widget.prefixIcon == null
              ? null
              : Icon(widget.prefixIcon, size: 19, color: colorScheme.primary),
          prefixIconConstraints: const BoxConstraints(minWidth: 42),
          suffixIcon: IconButton(
            visualDensity: VisualDensity.compact,
            icon: Icon(
              Icons.keyboard_arrow_down_rounded,
              color: colorScheme.onSurface.withValues(alpha: 0.42),
            ),
            onPressed: () {
              _focusNode.requestFocus();
              _showOptionsOverlay();
            },
          ),
          floatingLabelBehavior: FloatingLabelBehavior.always,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 13,
            vertical: 15,
          ),
          labelStyle: TextStyle(
            color: colorScheme.onSurface.withValues(alpha: 0.52),
            fontSize: 12.5,
            height: 1,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.12,
          ),
          hintStyle: TextStyle(
            color: colorScheme.onSurface.withValues(alpha: 0.32),
            fontSize: 14.5,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.2,
          ),
          filled: true,
          fillColor: colorScheme.onSurface.withValues(alpha: 0.045),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(
              color: colorScheme.onSurface.withValues(alpha: 0.075),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(color: colorScheme.primary, width: 1.2),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(
              color: colorScheme.onSurface.withValues(alpha: 0.075),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileGenderGrid extends StatelessWidget {
  const _ProfileGenderGrid({
    required this.options,
    required this.selectedValue,
    required this.onSelected,
  });

  final List<String> options;
  final String selectedValue;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 10.0;
        final itemWidth = (constraints.maxWidth - spacing) / 2;

        return Wrap(
          spacing: spacing,
          runSpacing: 10,
          children: [
            for (final option in options)
              SizedBox(
                width: itemWidth,
                child: _ProfileGenderTile(
                  title: option,
                  selected: selectedValue == option,
                  onTap: () => onSelected(option),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _ProfileGenderTile extends StatelessWidget {
  const _ProfileGenderTile({
    required this.title,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: selected
          ? colorScheme.primary.withValues(alpha: 0.08)
          : colorScheme.onSurface.withValues(alpha: 0.045),
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: selected
                  ? colorScheme.primary
                  : colorScheme.onSurface.withValues(alpha: 0.075),
              width: selected ? 1.2 : 1,
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected ? colorScheme.primary : colorScheme.onSurface.withValues(alpha: 0.64),
              fontSize: 13.5,
              height: 1.05,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.18,
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileAccountOptionGroup extends StatelessWidget {
  const _ProfileAccountOptionGroup({
    required this.label,
    required this.child,
  });

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: colorScheme.onSurface.withValues(alpha: 0.52),
            fontSize: 12.5,
            height: 1.1,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.12,
          ),
        ),
        const SizedBox(height: 8),
        child,
      ],
    );
  }
}

class _ProfileAccountChoiceWrap extends StatelessWidget {
  const _ProfileAccountChoiceWrap({
    required this.options,
    required this.selectedValue,
    required this.onSelected,
  });

  final List<String> options;
  final String selectedValue;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 7,
      runSpacing: 7,
      children: [
        for (final option in options)
          _ProfileAccountChip(
            title: option,
            selected: selectedValue == option,
            onTap: () => onSelected(option),
          ),
      ],
    );
  }
}

class _ProfileAccountChip extends StatelessWidget {
  const _ProfileAccountChip({
    required this.title,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final selectedBackground = colorScheme.onSurface;
    final defaultBackground = colorScheme.onSurface.withValues(alpha: 0.055);

    return Material(
      color: selected ? selectedBackground : defaultBackground,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
          child: Text(
            title,
            style: TextStyle(
              color: selected ? colorScheme.surface : colorScheme.onSurface,
              fontSize: 12.5,
              height: 1.05,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.15,
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileCurrencyChoice extends StatelessWidget {
  const _ProfileCurrencyChoice({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final _ProfileCurrencyOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: selected
          ? colorScheme.primary.withValues(alpha: 0.13)
          : colorScheme.onSurface.withValues(alpha: 0.045),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected
                  ? colorScheme.primary.withValues(alpha: 0.85)
                  : colorScheme.onSurface.withValues(alpha: 0.075),
              width: selected ? 1.2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                option.symbol,
                style: TextStyle(
                  color: selected ? colorScheme.primary : colorScheme.onSurface,
                  fontSize: 17,
                  height: 1,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                option.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: colorScheme.onSurface.withValues(alpha: 0.62),
                  fontSize: 11.5,
                  height: 1,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
