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
  }

  @override
  void dispose() {
    _nameController.dispose();
    _birthDateController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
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
            const SizedBox(height: 22),
            _ProfileSettingsCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _ProfileSettingsSectionTitle('Основные данные'),
                  const SizedBox(height: 16),
                  _ProfileAccountTextField(
                    controller: _nameController,
                    label: 'Имя',
                    hintText: 'Введите имя',
                    icon: Icons.person_rounded,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 14),
                  _ProfileAccountTextField(
                    controller: _birthDateController,
                    label: 'Дата рождения',
                    hintText: 'дд.мм.гггг',
                    icon: Icons.cake_rounded,
                    keyboardType: TextInputType.datetime,
                    inputFormatters: const [_BirthDateInputFormatter()],
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 14),
                  _ProfileAccountTextField(
                    controller: _emailController,
                    label: 'Почта',
                    hintText: 'Введите почту',
                    icon: Icons.alternate_email_rounded,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 14),
                  _ProfileAccountTextField(
                    controller: _phoneController,
                    label: 'Телефон',
                    hintText: '+7 (999) 999-99-99',
                    icon: Icons.phone_rounded,
                    keyboardType: TextInputType.phone,
                    inputFormatters: const [_RussianPhoneInputFormatter()],
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _save(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 54,
              child: FilledButton(
                onPressed: _isSaving ? null : _save,
                style: FilledButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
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

    final hasChanges = normalizedName != (app.displayName ?? '') ||
        normalizedEmail != (app.profileEmail ?? '') ||
        birthDateIso != app.profileBirthDate ||
        normalizedPhone != currentPhone;

    if (!hasChanges) {
      _showMessage('Изменений нет');
      return;
    }

    setState(() => _isSaving = true);

    try {
      await app.updateProfileDetails(
        displayName: normalizedName,
        profileBirthDate: birthDateIso,
        profileEmail: normalizedEmail,
        phone: normalizedPhone,
      );

      if (!mounted) return;

      _nameController.text = normalizedName;
      _emailController.text = normalizedEmail;
      _birthDateController.text = _formatBirthDate(birthDate);
      _phoneController.text = normalizedPhone;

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

class _ProfileAccountTextField extends StatelessWidget {
  const _ProfileAccountTextField({
    required this.controller,
    required this.label,
    required this.hintText,
    required this.icon,
    this.keyboardType,
    this.inputFormatters,
    this.textInputAction,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String label;
  final String hintText;
  final IconData icon;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      textInputAction: textInputAction,
      onSubmitted: onSubmitted,
      style: TextStyle(
        color: colorScheme.onSurface,
        fontSize: 16,
        height: 1.15,
        fontWeight: FontWeight.w500,
        letterSpacing: -0.2,
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: colorScheme.onSurface.withValues(alpha: 0.045),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(
            color: colorScheme.onSurface.withValues(alpha: 0.08),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.3),
        ),
      ),
    );
  }
}
