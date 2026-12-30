import 'dart:math' as math;

enum HolidayCategory {
  national('Nacional'),
  school('Escolar'),
  federal('IF / Federal'),
  regional('Regional'),
  municipal('Municipal'),
  bridge('Ponte');

  const HolidayCategory(this.label);

  final String label;
}

enum MonthScope { remainingFromToday, fullMonth }

enum QuotaDivisorMode { workingDays, calendarDays }

/// Formata uma data civil como `YYYY-MM-DD`, ignorando horário/fuso.
String dateToIsoKey(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

class CalendarHoliday {
  const CalendarHoliday({
    required this.date,
    required this.name,
    required this.category,
    this.isBridge = false,
  });

  final DateTime date;
  final String name;
  final HolidayCategory category;
  final bool isBridge;

  String get isoKey => dateToIsoKey(date);

  bool get isWeekend =>
      date.weekday == DateTime.saturday || date.weekday == DateTime.sunday;
}

class MonthlyWorkdaySummary {
  const MonthlyWorkdaySummary({
    required this.year,
    required this.month,
    required this.startDay,
    required this.lastDay,
    required this.holidays,
    required this.excludedHolidayKeys,
    required this.totalWeekdays,
    required this.activeHolidayWeekdays,
    required this.availableRecessDays,
    required this.discountRecess,
    required this.recessDaysDiscounted,
    required this.workingDaysRaw,
    required this.recessKeys,
    this.isAcademicCalendarEnabled = true,
  });

  final int year;
  final int month;
  final int startDay;
  final int lastDay;
  final List<CalendarHoliday> holidays;
  final Set<String> excludedHolidayKeys;
  final int totalWeekdays;
  final int activeHolidayWeekdays;
  final int availableRecessDays;
  final bool discountRecess;
  final int recessDaysDiscounted;
  final int workingDaysRaw;
  final Set<String> recessKeys;

  /// Whether the academic calendar was enabled when computing this summary.
  final bool isAcademicCalendarEnabled;

  /// Garante mínimo de 1 dia para impedir divisão por zero no fim do mês.
  int get effectiveWorkingDays => math.max(1, workingDaysRaw);

  /// Dias corridos considerados no escopo (`startDay..lastDay`), mínimo 1.
  int get calendarDays => math.max(1, lastDay - startDay + 1);

  /// Sábados e domingos dentro do intervalo avaliado.
  int get weekendDays => calendarDays - totalWeekdays;

  CalendarHoliday? holidayOn(DateTime date) {
    final key = dateToIsoKey(date);
    for (final holiday in holidays) {
      if (holiday.isoKey == key) return holiday;
    }
    return null;
  }

  bool isHolidayActive(DateTime date) {
    final holiday = holidayOn(date);
    if (holiday == null || holiday.isWeekend) return false;
    return !excludedHolidayKeys.contains(holiday.isoKey);
  }

  bool isRecessDay(DateTime date) {
    if (!discountRecess) return false;
    return recessKeys.contains(dateToIsoKey(date));
  }
}
