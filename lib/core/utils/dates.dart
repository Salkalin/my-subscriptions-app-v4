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

DateTime addMonthsClamped(DateTime date, int months) {
  final totalMonths = date.year * 12 + date.month - 1 + months;
  final targetYear = totalMonths ~/ 12;
  final targetMonth = totalMonths % 12 + 1;
  final lastDayOfTargetMonth = DateTime(targetYear, targetMonth + 1, 0).day;
  final targetDay = date.day > lastDayOfTargetMonth
      ? lastDayOfTargetMonth
      : date.day;

  return DateTime(
    targetYear,
    targetMonth,
    targetDay,
    date.hour,
    date.minute,
    date.second,
    date.millisecond,
    date.microsecond,
  );
}

DateTime addPeriod(DateTime date, String period) {
  switch (period) {
    case 'weekly':
      return date.add(const Duration(days: 7));
    case 'quarterly':
      return addMonthsClamped(date, 3);
    case 'halfYear':
      return addMonthsClamped(date, 6);
    case 'yearly':
      return addMonthsClamped(date, 12);
    case 'monthly':
    default:
      return addMonthsClamped(date, 1);
  }
}

String periodLabel(String period) {
  switch (period) {
    case 'weekly':
      return 'неделя';
    case 'quarterly':
      return '3 месяца';
    case 'halfYear':
      return '6 месяцев';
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
    case 'quarterly':
      return price / 3;
    case 'halfYear':
      return price / 6;
    case 'yearly':
      return price / 12;
    case 'monthly':
    default:
      return price;
  }
}
