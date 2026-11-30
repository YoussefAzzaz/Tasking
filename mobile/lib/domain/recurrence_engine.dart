import 'recurrence_formatter.dart';

class RecurrenceEngine {
  static const List<int> orderedWeekdays = [
    DateTime.monday,
    DateTime.tuesday,
    DateTime.wednesday,
    DateTime.thursday,
    DateTime.friday,
    DateTime.saturday,
    DateTime.sunday,
  ];

  static const Map<String, int> _codeToDay = {
    'MO': DateTime.monday,
    'TU': DateTime.tuesday,
    'WE': DateTime.wednesday,
    'TH': DateTime.thursday,
    'FR': DateTime.friday,
    'SA': DateTime.saturday,
    'SU': DateTime.sunday,
  };

  static const Map<int, String> _dayToCode = {
    DateTime.monday: 'MO',
    DateTime.tuesday: 'TU',
    DateTime.wednesday: 'WE',
    DateTime.thursday: 'TH',
    DateTime.friday: 'FR',
    DateTime.saturday: 'SA',
    DateTime.sunday: 'SU',
  };

  static String? weekdayToCode(int weekday) => _dayToCode[weekday];

  static int? codeToWeekday(String code) =>
      _codeToDay[code.trim().toUpperCase()];

  /// Builds a canonical weekly RRULE string (e.g. `RRULE:FREQ=WEEKLY;BYDAY=MO;UNTIL=20261220`).
  static String buildWeeklyRule(
    Iterable<int> weekdays, {
    int interval = 1,
    DateTime? untilDate,
  }) {
    final normalized = weekdays
        .where((d) => d >= DateTime.monday && d <= DateTime.sunday)
        .toSet()
        .toList()
      ..sort();

    final parts = <String>['FREQ=WEEKLY'];
    if (interval > 1) parts.add('INTERVAL=$interval');
    if (normalized.isNotEmpty) {
      parts.add('BYDAY=${normalized.map((d) => _dayToCode[d]!).join(',')}');
    }
    if (untilDate != null) {
      parts.add('UNTIL=${RecurrenceFormatter.formatUntilToken(untilDate)}');
    }
    return 'RRULE:${parts.join(';')}';
  }

  /// Builds a canonical daily RRULE string (e.g. `RRULE:FREQ=DAILY;UNTIL=20261220`).
  static String buildDailyRule({
    int interval = 1,
    DateTime? untilDate,
  }) {
    final parts = <String>['FREQ=DAILY'];
    if (interval > 1) parts.add('INTERVAL=$interval');
    if (untilDate != null) {
      parts.add('UNTIL=${RecurrenceFormatter.formatUntilToken(untilDate)}');
    }
    return 'RRULE:${parts.join(';')}';
  }

  /// Returns true if [rrule] specifies a weekly recurrence rule.
  static bool isWeeklyRule(String? rrule) {
    if (rrule == null || rrule.trim().isEmpty) return false;
    final rules = _parseRules(rrule);
    return rules['FREQ']?.toUpperCase() == 'WEEKLY';
  }

  /// Returns true if [rrule] specifies a daily recurrence rule.
  static bool isDailyRule(String? rrule) {
    if (rrule == null || rrule.trim().isEmpty) return false;
    final rules = _parseRules(rrule);
    return rules['FREQ']?.toUpperCase() == 'DAILY';
  }

  /// Parses an optional `UNTIL=` end date from [rrule] into a local calendar date.
  static DateTime? parseUntilDate(String? rrule) {
    if (rrule == null || rrule.trim().isEmpty) return null;
    final rules = _parseRules(rrule);
    final raw = rules['UNTIL'];
    if (raw == null || raw.isEmpty) return null;

    final datePart = raw.split('T').first.replaceAll('-', '').trim();
    if (datePart.length != 8) return null;
    final y = int.tryParse(datePart.substring(0, 4));
    final m = int.tryParse(datePart.substring(4, 6));
    final d = int.tryParse(datePart.substring(6, 8));
    if (y == null || m == null || d == null) return null;
    if (m < 1 || m > 12 || d < 1 || d > 31) return null;
    return DateTime(y, m, d);
  }

  /// Extracts the set of Dart weekdays (`DateTime.monday..DateTime.sunday`) from a weekly [rrule].
  static Set<int> parseWeeklyDays(String? rrule, {DateTime? fallbackDate}) {
    if (rrule == null || rrule.trim().isEmpty) return <int>{};
    final rules = _parseRules(rrule);
    if (rules['FREQ']?.toUpperCase() != 'WEEKLY') return <int>{};

    final byDay = rules['BYDAY'];
    if (byDay != null && byDay.trim().isNotEmpty) {
      final parsed = byDay
          .split(',')
          .map((d) => _codeToDay[d.trim().toUpperCase()])
          .whereType<int>()
          .toSet();
      if (parsed.isNotEmpty) return parsed;
    }

    if (fallbackDate != null) {
      return {fallbackDate.weekday};
    }
    return <int>{};
  }

  /// Returns the earliest calendar date on or after [fromDate] (or strictly after
  /// when [includeFromDate] is false) whose weekday is in [weekdays].
  static DateTime nextMatchingWeekdayDate(
    DateTime fromDate,
    Set<int> weekdays, {
    bool includeFromDate = true,
  }) {
    final start = DateTime(fromDate.year, fromDate.month, fromDate.day);
    if (weekdays.isEmpty) return start;
    final startOffset = includeFromDate ? 0 : 1;
    for (int i = startOffset; i <= 7; i++) {
      final candidate = DateTime(start.year, start.month, start.day + i);
      if (weekdays.contains(candidate.weekday)) {
        return candidate;
      }
    }
    return start;
  }

  /// Determines whether a recurring task anchored on [anchorDateStr] (`YYYY-MM-DD`)
  /// occurs on [targetDateStr] (`YYYY-MM-DD`), enforcing optional `UNTIL` end dates.
  static bool occursOnDate({
    required String? rrule,
    required String? anchorDateStr,
    required String targetDateStr,
  }) {
    if (anchorDateStr == null || anchorDateStr.trim().isEmpty) return false;
    final cleanAnchor = anchorDateStr.trim().split('T').first;
    final cleanTarget = targetDateStr.trim().split('T').first;

    final target = _parseUtcDate(cleanTarget);
    final untilDate = parseUntilDate(rrule);
    if (untilDate != null && target != null) {
      final untilUtc = DateTime.utc(untilDate.year, untilDate.month, untilDate.day);
      if (target.isAfter(untilUtc)) return false;
    }

    if (cleanAnchor == cleanTarget) return true;

    if (rrule == null || !rrule.trim().toUpperCase().startsWith('RRULE:')) {
      return false;
    }

    final anchor = _parseUtcDate(cleanAnchor);
    if (anchor == null || target == null) return false;
    if (target.isBefore(anchor)) return false;

    final rules = _parseRules(rrule);
    final freq = (rules['FREQ'] ?? 'DAILY').toUpperCase();
    var interval = int.tryParse(rules['INTERVAL'] ?? '1') ?? 1;
    if (interval < 1) interval = 1;

    final daysDiff = target.difference(anchor).inDays;
    if (daysDiff == 0) return true;

    if (freq == 'DAILY') {
      return daysDiff % interval == 0;
    } else if (freq == 'WEEKLY') {
      final byDayRaw = rules['BYDAY'];
      if (byDayRaw != null && byDayRaw.trim().isNotEmpty) {
        final targetDays = byDayRaw
            .split(',')
            .map((d) => _codeToDay[d.trim().toUpperCase()])
            .whereType<int>()
            .toSet();
        if (!targetDays.contains(target.weekday)) return false;
        if (interval == 1) return true;
        final anchorWeekMon = DateTime.utc(
          anchor.year,
          anchor.month,
          anchor.day - (anchor.weekday - 1),
        );
        final targetWeekMon = DateTime.utc(
          target.year,
          target.month,
          target.day - (target.weekday - 1),
        );
        final weeksDiff = targetWeekMon.difference(anchorWeekMon).inDays ~/ 7;
        return weeksDiff >= 0 && weeksDiff % interval == 0;
      } else {
        return daysDiff % (7 * interval) == 0;
      }
    } else if (freq == 'MONTHLY') {
      final monthsDiff =
          (target.year - anchor.year) * 12 + (target.month - anchor.month);
      if (monthsDiff <= 0 || monthsDiff % interval != 0) return false;
      final desiredDay = int.tryParse(rules['BYMONTHDAY'] ?? '') ?? anchor.day;
      final daysInTargetMonth =
          DateTime.utc(target.year, target.month + 1, 0).day;
      final clampedDay =
          desiredDay > daysInTargetMonth ? daysInTargetMonth : desiredDay;
      return target.day == clampedDay;
    }

    return false;
  }

  /// Resets completed markdown checklist items (`- [x]`) back to unchecked (`- [ ]`)
  /// when spawning the next occurrence of a recurring task.
  static String? uncheckMarkdownChecklists(String? notes) {
    if (notes == null || notes.isEmpty) return notes;
    return notes.replaceAllMapped(
      RegExp(r'^(\s*[-*]\s+)\[[xX]\]', multiLine: true),
      (m) => '${m.group(1)}[ ]',
    );
  }

  /// Formats an [rrule] into a concise human-readable label in English or Arabic.
  static String formatHumanReadable(String? rrule, {required bool isArabic}) {
    if (rrule == null || rrule.trim().isEmpty) return '';
    final rules = _parseRules(rrule);
    final freq = (rules['FREQ'] ?? '').toUpperCase();
    final interval = int.tryParse(rules['INTERVAL'] ?? '1') ?? 1;
    final days = parseWeeklyDays(rrule).toList()..sort();
    return RecurrenceFormatter.formatHumanReadable(
      rrule: rrule,
      freq: freq,
      interval: interval,
      weeklyDays: days,
      untilDate: parseUntilDate(rrule),
      isArabic: isArabic,
    );
  }

  static String weekdayShortLabel(int weekday, {required bool isArabic}) =>
      RecurrenceFormatter.weekdayShortLabel(weekday, isArabic: isArabic);

  static String weekdayFullLabel(int weekday, {required bool isArabic}) =>
      RecurrenceFormatter.weekdayFullLabel(weekday, isArabic: isArabic);

  static Map<String, String> _parseRules(String rrule) {
    final trimmed = rrule.trim();
    final body = trimmed.toUpperCase().startsWith('RRULE:')
        ? trimmed.substring(6)
        : trimmed;
    final rules = <String, String>{};
    for (final p in body.split(';')) {
      final kv = p.split('=');
      if (kv.length == 2) {
        rules[kv[0].trim().toUpperCase()] = kv[1].trim().toUpperCase();
      }
    }
    return rules;
  }

  static DateTime? _parseUtcDate(String dateStr) {
    final parts = dateStr.split('-');
    if (parts.length != 3) return null;
    final y = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final d = int.tryParse(parts[2]);
    if (y == null || m == null || d == null) return null;
    return DateTime.utc(y, m, d);
  }

  /// Calculates the next due date (`YYYY-MM-DD`) for [rrule], or returns `''`
  /// when the next occurrence exceeds the rule's `UNTIL` end date.
  static String calculateNextDueDate(
    String rrule,
    String mode,
    String currentDueDateStr,
    String completionDateStr,
  ) {
    if (rrule.isEmpty || !rrule.toUpperCase().startsWith('RRULE:')) {
      return currentDueDateStr;
    }

    final currentDueDate = DateTime.tryParse(currentDueDateStr);
    final completionDate = DateTime.tryParse(completionDateStr);
    if (currentDueDate == null || completionDate == null) {
      return currentDueDateStr;
    }

    final rules = _parseRules(rrule);
    final freq = rules['FREQ'] ?? 'DAILY';
    var interval = int.tryParse(rules['INTERVAL'] ?? '1') ?? 1;
    if (interval < 1) interval = 1;

    final baseDate = mode == 'after_completion' ? completionDate : currentDueDate;
    var nextDate = _stepNextDate(baseDate, freq, interval, rules, currentDueDate.day);

    // Fixed mode catch-up: advance until nextDate > completionDate with max iteration guard
    if (mode == 'fixed' && nextDate.compareTo(completionDate) <= 0) {
      int iterations = 0;
      while (nextDate.compareTo(completionDate) <= 0 && iterations < 366) {
        iterations++;
        final advanced =
            _stepNextDate(nextDate, freq, interval, rules, currentDueDate.day);
        if (advanced.compareTo(nextDate) <= 0) break;
        nextDate = advanced;
      }
    }

    // Enforce bounded recurrence end date (UNTIL)
    final untilDate = parseUntilDate(rrule);
    if (untilDate != null) {
      final nextUtc = DateTime.utc(nextDate.year, nextDate.month, nextDate.day);
      final untilUtc = DateTime.utc(untilDate.year, untilDate.month, untilDate.day);
      if (nextUtc.isAfter(untilUtc)) {
        return '';
      }
    }

    final y = nextDate.year.toString().padLeft(4, '0');
    final m = nextDate.month.toString().padLeft(2, '0');
    final d = nextDate.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static DateTime _stepNextDate(
    DateTime fromDate,
    String freq,
    int interval,
    Map<String, String> rules,
    int originalDay,
  ) {
    if (freq == 'DAILY') {
      return DateTime(fromDate.year, fromDate.month, fromDate.day + interval);
    } else if (freq == 'WEEKLY') {
      if (rules.containsKey('BYDAY')) {
        final days = rules['BYDAY']!.split(',').map((d) => d.trim().toUpperCase());
        final targetDays = days.map((d) => _codeToDay[d]).whereType<int>().toSet();
        if (targetDays.isEmpty) {
          return DateTime(fromDate.year, fromDate.month, fromDate.day + (7 * interval));
        }

        // Root-cause fix: finish remaining targetDays in the current ISO week first,
        // then jump `interval - 1` full weeks before selecting the next cycle's weekday.
        for (int offset = 1; fromDate.weekday + offset <= 7; offset++) {
          final candidate = DateTime(fromDate.year, fromDate.month, fromDate.day + offset);
          if (targetDays.contains(candidate.weekday)) {
            return candidate;
          }
        }
        final daysToNextWeekMonday = 8 - fromDate.weekday;
        final targetWeekMonday = DateTime(
          fromDate.year,
          fromDate.month,
          fromDate.day + daysToNextWeekMonday + (7 * (interval - 1)),
        );
        for (int offset = 0; offset < 7; offset++) {
          final candidate = DateTime(
            targetWeekMonday.year,
            targetWeekMonday.month,
            targetWeekMonday.day + offset,
          );
          if (targetDays.contains(candidate.weekday)) {
            return candidate;
          }
        }
        return DateTime(fromDate.year, fromDate.month, fromDate.day + (7 * interval));
      } else {
        return DateTime(fromDate.year, fromDate.month, fromDate.day + (7 * interval));
      }
    } else if (freq == 'MONTHLY') {
      final targetDayRaw = rules.containsKey('BYMONTHDAY')
          ? (int.tryParse(rules['BYMONTHDAY']!) ?? originalDay)
          : originalDay;
      final nextMonth = DateTime(fromDate.year, fromDate.month + interval, 1);
      final daysInMonth = DateTime(nextMonth.year, nextMonth.month + 1, 0).day;
      return DateTime(
        nextMonth.year,
        nextMonth.month,
        targetDayRaw > daysInMonth ? daysInMonth : targetDayRaw,
      );
    }
    return DateTime(fromDate.year, fromDate.month, fromDate.day + interval);
  }
}
