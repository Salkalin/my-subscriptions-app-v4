const List<String> monthNames = [
  'января',
  'февраля',
  'марта',
  'апреля',
  'мая',
  'июня',
  'июля',
  'августа',
  'сентября',
  'октября',
  'ноября',
  'декабря',
];

String formatDate(DateTime date) {
  return '${date.day} ${monthNames[date.month - 1]} ${date.year}';
}

String formatShortDate(DateTime date) {
  return '${date.day} ${monthNames[date.month - 1]}';
}

int daysUntil(DateTime date) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final target = DateTime(date.year, date.month, date.day);
  return target.difference(today).inDays;
}

String relativeDateLabel(DateTime date) {
  final days = daysUntil(date);
  if (days == 0) return 'сегодня';
  if (days == 1) return 'завтра';
  if (days < 0) return 'просрочено на ${days.abs()} дн.';
  return 'через $days дн.';
}

DateTime addPeriod(DateTime date, String period) {
  switch (period) {
    case 'weekly':
      return date.add(const Duration(days: 7));
    case 'yearly':
      return DateTime(date.year + 1, date.month, date.day);
    case 'monthly':
    default:
      return DateTime(date.year, date.month + 1, date.day);
  }
}

String periodLabel(String period) {
  switch (period) {
    case 'weekly':
      return 'неделя';
    case 'yearly':
      return 'год';
    case 'monthly':
    default:
      return 'месяц';
  }
}

double monthlyEquivalent(double price, String period) {
  switch (period) {
    case 'weekly':
      return price * 4.33;
    case 'yearly':
      return price / 12;
    case 'monthly':
    default:
      return price;
  }
}
