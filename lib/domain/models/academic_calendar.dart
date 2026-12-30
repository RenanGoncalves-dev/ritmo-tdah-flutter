import 'brazil_region.dart';
import 'calendar_holiday.dart';

/// Represents a holiday, bridge day, or recess interval in an academic calendar.
///
/// Dates are normalized to UTC calendar dates so local daylight saving time
/// transitions cannot shift interval boundaries.
class AcademicCalendarEvent {
  /// Creates an academic calendar event covering [startDate] through [endDate].
  ///
  /// Throws an [ArgumentError] if [endDate] occurs before [startDate].
  factory AcademicCalendarEvent({
    required String id,
    required String name,
    required DateTime startDate,
    DateTime? endDate,
    HolidayCategory category = HolidayCategory.school,
    bool isNonWorkingDay = true,
  }) {
    final normalizedStart = DateTime.utc(
      startDate.year,
      startDate.month,
      startDate.day,
    );
    final rawEnd = endDate ?? startDate;
    final normalizedEnd = DateTime.utc(rawEnd.year, rawEnd.month, rawEnd.day);
    if (normalizedEnd.isBefore(normalizedStart)) {
      throw ArgumentError(
        'Event endDate (${dateToIsoKey(normalizedEnd)}) cannot be before '
        'startDate (${dateToIsoKey(normalizedStart)}).',
      );
    }
    return AcademicCalendarEvent._(
      id: id,
      name: name,
      startDate: normalizedStart,
      endDate: normalizedEnd,
      category: category,
      isNonWorkingDay: isNonWorkingDay,
    );
  }

  /// Creates a single-day academic calendar event on [date].
  factory AcademicCalendarEvent.singleDay({
    required String id,
    required DateTime date,
    required String name,
    HolidayCategory category = HolidayCategory.school,
    bool isNonWorkingDay = true,
  }) {
    return AcademicCalendarEvent(
      id: id,
      name: name,
      startDate: date,
      endDate: date,
      category: category,
      isNonWorkingDay: isNonWorkingDay,
    );
  }

  /// Creates a single-day event from an existing [CalendarHoliday].
  factory AcademicCalendarEvent.fromHoliday(CalendarHoliday holiday) {
    return AcademicCalendarEvent.singleDay(
      id: 'holiday-${holiday.isoKey}',
      date: holiday.date,
      name: holiday.name,
      category: holiday.category,
    );
  }

  const AcademicCalendarEvent._({
    required this.id,
    required this.name,
    required this.startDate,
    required this.endDate,
    required this.category,
    required this.isNonWorkingDay,
  });

  /// Unique identifier of this event within its owning calendar instance.
  final String id;

  /// Human-readable name displayed in holiday lists and summaries.
  final String name;

  /// Inclusive first calendar date normalized to UTC midnight.
  final DateTime startDate;

  /// Inclusive last calendar date normalized to UTC midnight.
  final DateTime endDate;

  /// Classification of this holiday, bridge day, or school milestone.
  final HolidayCategory category;

  /// Whether this event removes weekdays from the monthly working-day count.
  final bool isNonWorkingDay;

  /// ISO-8601 date key (`YYYY-MM-DD`) of [startDate].
  String get startIsoKey => dateToIsoKey(startDate);

  /// Whether this event spans only one calendar day.
  bool get isSingleDay => startDate == endDate;
}

/// Configuration for a calendar instance with an optional academic calendar.
///
/// Each instance keeps its own [isAcademicCalendarEnabled] flag, custom
/// [academicEvents], manual exclusions, and recess toggle so distinct contexts
/// (for example, studies vs. full-time work) never bleed into one another.
class CalendarInstance {
  /// Creates a calendar instance configuration.
  ///
  /// The academic calendar is optional and disabled (`false`) by default.
  const CalendarInstance({
    required this.id,
    required this.name,
    this.isAcademicCalendarEnabled = false,
    this.region,
    this.network,
    this.academicEvents = const [],
    this.excludedHolidayKeys = const {},
    this.discountSchoolRecess = false,
  });

  /// Unique identifier for this calendar instance.
  final String id;

  /// Display label for this instance.
  final String name;

  /// Whether the academic calendar is enabled for this instance.
  ///
  /// When `false`, working-day calculations count all weekdays (Monday through
  /// Friday) without subtracting holidays, bridges, or [academicEvents].
  final bool isAcademicCalendarEnabled;

  /// Optional regional holiday preset associated with this instance.
  final BrazilRegion? region;

  /// Optional school network preset associated with this instance.
  final SchoolNetwork? network;

  /// Academic holidays, recesses, or custom non-working dates for this instance.
  final List<AcademicCalendarEvent> academicEvents;

  /// ISO date keys (`YYYY-MM-DD`) manually ignored in this instance.
  final Set<String> excludedHolidayKeys;

  /// Whether typical school recess breaks are discounted in recess months.
  final bool discountSchoolRecess;

  /// Returns a copy of this instance with the provided fields replaced.
  CalendarInstance copyWith({
    String? name,
    bool? isAcademicCalendarEnabled,
    BrazilRegion? region,
    SchoolNetwork? network,
    List<AcademicCalendarEvent>? academicEvents,
    Set<String>? excludedHolidayKeys,
    bool? discountSchoolRecess,
  }) {
    return CalendarInstance(
      id: id,
      name: name ?? this.name,
      isAcademicCalendarEnabled:
          isAcademicCalendarEnabled ?? this.isAcademicCalendarEnabled,
      region: region ?? this.region,
      network: network ?? this.network,
      academicEvents: academicEvents ?? this.academicEvents,
      excludedHolidayKeys: excludedHolidayKeys ?? this.excludedHolidayKeys,
      discountSchoolRecess: discountSchoolRecess ?? this.discountSchoolRecess,
    );
  }
}
