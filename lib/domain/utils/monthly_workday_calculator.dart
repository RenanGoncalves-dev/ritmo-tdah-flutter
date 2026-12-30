import '../models/academic_calendar.dart';
import '../models/calendar_holiday.dart';

/// Detailed result produced when computing working days within a month.
class MonthlyWorkdayCalculation {
  /// Creates an immutable monthly working-day calculation snapshot.
  const MonthlyWorkdayCalculation({
    required this.year,
    required this.month,
    required this.startDay,
    required this.endDay,
    required this.calendarDays,
    required this.totalWeekdays,
    required this.subtractedAcademicDays,
    required this.workingDays,
    required this.subtractedDateKeys,
  });

  /// Calendar year evaluated.
  final int year;

  /// Calendar month evaluated (`1` through `12`).
  final int month;

  /// First inclusive day evaluated inside [month], or `0` if the range is empty.
  final int startDay;

  /// Last inclusive day evaluated inside [month], or `0` if the range is empty.
  final int endDay;

  /// Total calendar days in the evaluated interval.
  final int calendarDays;

  /// Weekdays (Monday through Friday) in the evaluated interval.
  final int totalWeekdays;

  /// Unique weekdays subtracted because of active academic calendar events.
  final int subtractedAcademicDays;

  /// Remaining working days after subtracting active academic events.
  final int workingDays;

  /// Unmodifiable set of ISO date keys (`YYYY-MM-DD`) actually subtracted.
  final Set<String> subtractedDateKeys;

  /// Weekend days (Saturday and Sunday) in the evaluated interval.
  int get weekendDays => calendarDays - totalWeekdays;
}

/// Computes working days and subtracted academic dates for [instance] in a month.
///
/// Iterates over the clamped date interval inside ([year], [month]) in `O(D + E)`
/// time using UTC midnight dates and a 32-bit day bitmask to deduplicate
/// overlapping events with zero per-day allocations:
///
/// - Throws an [ArgumentError] if [year] is less than `1` or [month] is outside
///   `1..12`.
/// - Returns zeroed counts when [rangeStart] is after [rangeEnd] or when the
///   interval does not intersect ([year], [month]).
/// - Normalizes time-of-day components on [rangeStart], [rangeEnd], and events.
/// - Subtracts events only when [CalendarInstance.isAcademicCalendarEnabled] is
///   `true` and [AcademicCalendarEvent.isNonWorkingDay] is `true`.
/// - Ignores weekends and dates listed in
///   [CalendarInstance.excludedHolidayKeys].
MonthlyWorkdayCalculation calculateInstanceMonthlyWorkdays({
  required int year,
  required int month,
  required CalendarInstance instance,
  Iterable<AcademicCalendarEvent> generatedAcademicEvents = const [],
  DateTime? rangeStart,
  DateTime? rangeEnd,
}) {
  if (year < 1) {
    throw ArgumentError.value(year, 'year', 'Year must be >= 1.');
  }
  if (month < 1 || month > 12) {
    throw ArgumentError.value(
      month,
      'month',
      'Month must be between 1 and 12.',
    );
  }

  final monthStart = DateTime.utc(year, month, 1);
  final lastDayOfMonth = DateTime.utc(year, month + 1, 0).day;
  final monthEnd = DateTime.utc(year, month, lastDayOfMonth);

  final effectiveStart = rangeStart == null
      ? monthStart
      : DateTime.utc(rangeStart.year, rangeStart.month, rangeStart.day);
  final effectiveEnd = rangeEnd == null
      ? monthEnd
      : DateTime.utc(rangeEnd.year, rangeEnd.month, rangeEnd.day);

  if (effectiveStart.isAfter(effectiveEnd) ||
      effectiveEnd.isBefore(monthStart) ||
      effectiveStart.isAfter(monthEnd)) {
    return MonthlyWorkdayCalculation(
      year: year,
      month: month,
      startDay: 0,
      endDay: 0,
      calendarDays: 0,
      totalWeekdays: 0,
      subtractedAcademicDays: 0,
      workingDays: 0,
      subtractedDateKeys: const {},
    );
  }

  final clampedStart = effectiveStart.isBefore(monthStart)
      ? monthStart
      : effectiveStart;
  final clampedEnd = effectiveEnd.isAfter(monthEnd) ? monthEnd : effectiveEnd;
  final startDay = clampedStart.day;
  final endDay = clampedEnd.day;

  // Build an O(1) 32-bit bitmask of non-working days (bit d => day d of month).
  var academicOffMask = 0;
  if (instance.isAcademicCalendarEnabled) {
    final excludedKeys = instance.excludedHolidayKeys;

    void markEvents(Iterable<AcademicCalendarEvent> events) {
      for (final event in events) {
        if (!event.isNonWorkingDay) continue;
        if (event.endDate.isBefore(clampedStart) ||
            event.startDate.isAfter(clampedEnd)) {
          continue;
        }
        final eventStart = event.startDate.isBefore(clampedStart)
            ? clampedStart
            : event.startDate;
        final eventEnd = event.endDate.isAfter(clampedEnd)
            ? clampedEnd
            : event.endDate;
        for (var day = eventStart.day; day <= eventEnd.day; day++) {
          final bit = 1 << day;
          if ((academicOffMask & bit) != 0) continue;
          if (excludedKeys.isNotEmpty) {
            final key = dateToIsoKey(DateTime.utc(year, month, day));
            if (excludedKeys.contains(key)) continue;
          }
          academicOffMask |= bit;
        }
      }
    }

    markEvents(generatedAcademicEvents);
    markEvents(instance.academicEvents);
  }

  var totalWeekdays = 0;
  var subtractedAcademicDays = 0;
  final subtractedDateKeys = <String>{};

  for (
    var cursor = clampedStart;
    !cursor.isAfter(clampedEnd);
    cursor = cursor.add(const Duration(days: 1))
  ) {
    final isWeekend =
        cursor.weekday == DateTime.saturday ||
        cursor.weekday == DateTime.sunday;
    if (isWeekend) continue;

    totalWeekdays++;
    if ((academicOffMask & (1 << cursor.day)) != 0) {
      subtractedAcademicDays++;
      subtractedDateKeys.add(dateToIsoKey(cursor));
    }
  }

  return MonthlyWorkdayCalculation(
    year: year,
    month: month,
    startDay: startDay,
    endDay: endDay,
    calendarDays: endDay - startDay + 1,
    totalWeekdays: totalWeekdays,
    subtractedAcademicDays: subtractedAcademicDays,
    workingDays: totalWeekdays - subtractedAcademicDays,
    subtractedDateKeys: Set<String>.unmodifiable(subtractedDateKeys),
  );
}

/// Returns the number of working days in ([year], [month]) for [instance].
///
/// Delegates to [calculateInstanceMonthlyWorkdays] and handles the same
/// validation and edge-case rules.
int calculateMonthlyWorkingDays({
  required int year,
  required int month,
  required CalendarInstance instance,
  Iterable<AcademicCalendarEvent> generatedAcademicEvents = const [],
  DateTime? rangeStart,
  DateTime? rangeEnd,
}) {
  return calculateInstanceMonthlyWorkdays(
    year: year,
    month: month,
    instance: instance,
    generatedAcademicEvents: generatedAcademicEvents,
    rangeStart: rangeStart,
    rangeEnd: rangeEnd,
  ).workingDays;
}

/// Computes working days independently for each month (`1..12`) in [year].
///
/// Always keeps the results separated by month and year without aggregating
/// into an annual total. Throws an [ArgumentError] if [year] is less than `1`.
List<MonthlyWorkdayCalculation> calculateInstanceYearByMonth({
  required int year,
  required CalendarInstance instance,
  Iterable<AcademicCalendarEvent> Function(int year, int month)?
  generatedEventsForMonth,
}) {
  if (year < 1) {
    throw ArgumentError.value(year, 'year', 'Year must be >= 1.');
  }

  return List<MonthlyWorkdayCalculation>.unmodifiable([
    for (var month = 1; month <= 12; month++)
      calculateInstanceMonthlyWorkdays(
        year: year,
        month: month,
        instance: instance,
        generatedAcademicEvents:
            generatedEventsForMonth?.call(year, month) ?? const [],
      ),
  ]);
}
