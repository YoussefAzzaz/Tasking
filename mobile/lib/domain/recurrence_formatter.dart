/// Pure Dart formatting helpers for human-readable RRULE labels and weekday names.
abstract final class RecurrenceFormatter {
  static const List<String> _enMonths = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  static const List<String> _arMonths = [
    'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
    'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
  ];

  static String formatUntilToken(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y$m$d';
  }

  static String formatShortDate(DateTime date, {required bool isArabic}) {
    final month = isArabic
        ? _arMonths[(date.month - 1).clamp(0, 11)]
        : _enMonths[(date.month - 1).clamp(0, 11)];
    return '${date.day} $month ${date.year}';
  }

  static String weekdayShortLabel(int weekday, {required bool isArabic}) {
    if (isArabic) {
      return const [
        'إثنين',
        'ثلاثاء',
        'أربعاء',
        'خميس',
        'جمعة',
        'سبت',
        'أحد',
      ][(weekday - 1).clamp(0, 6)];
    }
    return const [
      'Mon',
      'Tue',
      'Wed',
      'Thu',
      'Fri',
      'Sat',
      'Sun',
    ][(weekday - 1).clamp(0, 6)];
  }

  static String weekdayFullLabel(int weekday, {required bool isArabic}) {
    if (isArabic) {
      return const [
        'الإثنين',
        'الثلاثاء',
        'الأربعاء',
        'الخميس',
        'الجمعة',
        'السبت',
        'الأحد',
      ][(weekday - 1).clamp(0, 6)];
    }
    return const [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ][(weekday - 1).clamp(0, 6)];
  }

  static String formatHumanReadable({
    required String? rrule,
    required String freq,
    required int interval,
    required List<int> weeklyDays,
    required DateTime? untilDate,
    required bool isArabic,
  }) {
    if (rrule == null || rrule.trim().isEmpty) return '';

    String base;
    if (freq == 'WEEKLY') {
      if (weeklyDays.length == 7) {
        base = isArabic ? 'يومياً' : 'Every day';
      } else if (weeklyDays.isNotEmpty) {
        final dayLabels = weeklyDays
            .map((d) => weekdayShortLabel(d, isArabic: isArabic))
            .join(isArabic ? '، ' : ', ');
        if (interval > 1) {
          base = isArabic
              ? 'كل $interval أسابيع ($dayLabels)'
              : 'Every ${interval}w ($dayLabels)';
        } else {
          base = isArabic ? 'كل $dayLabels' : 'Every $dayLabels';
        }
      } else if (interval > 1) {
        base = isArabic ? 'كل $interval أسابيع' : 'Every $interval weeks';
      } else {
        base = isArabic ? 'أسبوعياً' : 'Weekly';
      }
    } else if (freq == 'DAILY') {
      if (interval > 1) {
        base = isArabic ? 'كل $interval أيام' : 'Every $interval days';
      } else {
        base = isArabic ? 'يومياً' : 'Daily';
      }
    } else if (freq == 'MONTHLY') {
      if (interval > 1) {
        base = isArabic ? 'كل $interval أشهر' : 'Every $interval months';
      } else {
        base = isArabic ? 'شهرياً' : 'Monthly';
      }
    } else {
      base = rrule.replaceFirst(RegExp(r'^RRULE:', caseSensitive: false), '');
    }

    if (untilDate != null) {
      final untilStr = formatShortDate(untilDate, isArabic: isArabic);
      return isArabic ? '$base · حتى $untilStr' : '$base · Until $untilStr';
    }
    return base;
  }
}
