String rub(num value) {
  final rounded = value.round();
  final text = rounded.toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (match) => ' ',
  );
  return '$text ₽';
}
