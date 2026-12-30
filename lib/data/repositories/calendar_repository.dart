import '../../domain/models/academic_calendar.dart';
import '../../domain/models/brazil_region.dart';
import '../../domain/models/calendar_holiday.dart';
import '../services/brazil_school_calendar_service.dart';

/// Source of truth for calendar instances, region, network, and manual overrides.
class CalendarRepository {
  CalendarRepository({
    required this._calendarService,
    DateTime? today,
    BrazilRegion initialRegion = BrazilRegion.nordeste,
    SchoolNetwork initialNetwork = SchoolNetwork.federal,
  }) : _today = DateTime(
         (today ?? DateTime.now()).year,
         (today ?? DateTime.now()).month,
         (today ?? DateTime.now()).day,
       ),
       _instances = [
         CalendarInstance(
           id: 'padrao',
           name: 'Padrão',
           isAcademicCalendarEnabled: false,
           region: initialRegion,
           network: initialNetwork,
         ),
         CalendarInstance(
           id: 'estudos-if',
           name: 'Estudos / IF',
           isAcademicCalendarEnabled: true,
           region: initialRegion,
           network: initialNetwork,
         ),
       ];

  final BrazilSchoolCalendarService _calendarService;
  final DateTime _today;
  final List<CalendarInstance> _instances;
  String _activeInstanceId = 'padrao';
  final Map<String, Set<String>> _discountRecessMonthsByInstance = {};
  int _nextInstanceId = 1;
  int _nextEventId = 1;

  DateTime get today => _today;
  List<CalendarInstance> get instances => List.unmodifiable(_instances);

  CalendarInstance get activeInstance => _instances.firstWhere(
    (instance) => instance.id == _activeInstanceId,
    orElse: () => _instances.first,
  );

  bool get isAcademicCalendarEnabled =>
      activeInstance.isAcademicCalendarEnabled;

  BrazilRegion get region => activeInstance.region ?? BrazilRegion.nordeste;
  SchoolNetwork get network => activeInstance.network ?? SchoolNetwork.federal;

  Set<String> get excludedHolidayKeys =>
      Set.unmodifiable(activeInstance.excludedHolidayKeys);

  void _updateActive(CalendarInstance Function(CalendarInstance current) fn) {
    final index = _instances.indexWhere((i) => i.id == _activeInstanceId);
    if (index == -1) return;
    _instances[index] = fn(_instances[index]);
  }

  void selectInstance(String instanceId) {
    if (_instances.any((i) => i.id == instanceId)) {
      _activeInstanceId = instanceId;
    }
  }

  CalendarInstance createInstance({
    required String name,
    required bool isAcademicCalendarEnabled,
  }) {
    final cleanName = name.trim().isEmpty
        ? 'Instância ${_nextInstanceId + 1}'
        : name.trim();
    final created = CalendarInstance(
      id: 'inst-${_nextInstanceId++}',
      name: cleanName,
      isAcademicCalendarEnabled: isAcademicCalendarEnabled,
      region: region,
      network: network,
    );
    _instances.add(created);
    _activeInstanceId = created.id;
    return created;
  }

  void setAcademicCalendarEnabled(bool enabled) {
    _updateActive(
      (current) => current.copyWith(isAcademicCalendarEnabled: enabled),
    );
  }

  void setRegion(BrazilRegion region) {
    _updateActive((current) => current.copyWith(region: region));
  }

  void setNetwork(SchoolNetwork network) {
    _updateActive((current) => current.copyWith(network: network));
  }

  void toggleHoliday(String isoKey) {
    _updateActive((current) {
      final next = Set<String>.from(current.excludedHolidayKeys);
      if (!next.add(isoKey)) {
        next.remove(isoKey);
      }
      return current.copyWith(excludedHolidayKeys: next);
    });
  }

  AcademicCalendarEvent addCustomAcademicEvent({
    required String name,
    required DateTime startDate,
    DateTime? endDate,
    HolidayCategory category = HolidayCategory.school,
  }) {
    final event = AcademicCalendarEvent(
      id: 'custom-${_nextEventId++}',
      name: name.trim(),
      startDate: startDate,
      endDate: endDate,
      category: category,
    );
    _updateActive(
      (current) =>
          current.copyWith(academicEvents: [...current.academicEvents, event]),
    );
    return event;
  }

  void removeCustomAcademicEvent(String eventId) {
    _updateActive(
      (current) => current.copyWith(
        academicEvents: current.academicEvents
            .where((event) => event.id != eventId)
            .toList(),
      ),
    );
  }

  bool isDiscountingRecess(int year, int month) {
    final months = _discountRecessMonthsByInstance[_activeInstanceId];
    return months?.contains('$year-$month') ?? false;
  }

  void toggleDiscountRecess(int year, int month) {
    final key = '$year-$month';
    final months = _discountRecessMonthsByInstance.putIfAbsent(
      _activeInstanceId,
      () => <String>{},
    );
    if (!months.add(key)) {
      months.remove(key);
    }
  }

  bool isCurrentMonth(int year, int month) =>
      year == _today.year && month == _today.month;

  MonthlyWorkdaySummary summarizeMonth({
    required int year,
    required int month,
    MonthScope scope = MonthScope.remainingFromToday,
  }) {
    final startDay =
        isCurrentMonth(year, month) && scope == MonthScope.remainingFromToday
        ? _today.day
        : 1;
    final instance = activeInstance;
    return _calendarService.summarizeMonth(
      year: year,
      month: month,
      startDay: startDay,
      region: region,
      network: network,
      excludedHolidayKeys: instance.excludedHolidayKeys,
      discountSchoolRecess: isDiscountingRecess(year, month),
      isAcademicCalendarEnabled: instance.isAcademicCalendarEnabled,
      customEvents: instance.academicEvents,
    );
  }

  /// Returns independent full-month workday summaries for all 12 months of [year].
  List<MonthlyWorkdaySummary> summarizeYearByMonth(int year) {
    return List<MonthlyWorkdaySummary>.unmodifiable([
      for (var month = 1; month <= 12; month++)
        summarizeMonth(year: year, month: month, scope: MonthScope.fullMonth),
    ]);
  }

  /// Returns the full-month working-day count for ([year], [month]) on the active instance.
  int workingDaysInMonth(int year, int month) {
    return summarizeMonth(
      year: year,
      month: month,
      scope: MonthScope.fullMonth,
    ).workingDaysRaw;
  }

  int countWeekdayHolidaysInMonth(int year, int month) {
    final instance = activeInstance;
    if (!instance.isAcademicCalendarEnabled) return 0;
    final summary = _calendarService.summarizeMonth(
      year: year,
      month: month,
      startDay: 1,
      region: region,
      network: network,
      excludedHolidayKeys: instance.excludedHolidayKeys,
      isAcademicCalendarEnabled: true,
      customEvents: instance.academicEvents,
    );
    return summary.activeHolidayWeekdays;
  }

  /// Returns the active holiday or academic event on [date], if enabled.
  CalendarHoliday? activeHolidayOn(DateTime date) {
    final instance = activeInstance;
    if (!instance.isAcademicCalendarEnabled) return null;
    final normalized = DateTime(date.year, date.month, date.day);
    final key = dateToIsoKey(normalized);
    if (instance.excludedHolidayKeys.contains(key)) return null;

    final holidays = _calendarService.getMonthHolidays(
      year: normalized.year,
      month: normalized.month,
      region: region,
      network: network,
    );
    for (final holiday in holidays) {
      if (holiday.isoKey == key) return holiday;
    }

    final targetUtc = DateTime.utc(
      normalized.year,
      normalized.month,
      normalized.day,
    );
    for (final event in instance.academicEvents) {
      if (!event.isNonWorkingDay) continue;
      if (!targetUtc.isBefore(event.startDate) &&
          !targetUtc.isAfter(event.endDate)) {
        return CalendarHoliday(
          date: normalized,
          name: event.name,
          category: event.category,
        );
      }
    }
    return null;
  }

  Map<String, CalendarHoliday> activeHolidaysInRange(
    DateTime start,
    DateTime end,
  ) {
    if (!activeInstance.isAcademicCalendarEnabled) return const {};
    final result = <String, CalendarHoliday>{};
    var cursor = DateTime(start.year, start.month, start.day);
    final last = DateTime(end.year, end.month, end.day);
    while (!cursor.isAfter(last)) {
      final holiday = activeHolidayOn(cursor);
      if (holiday != null) {
        result[holiday.isoKey] = holiday;
      }
      cursor = cursor.add(const Duration(days: 1));
    }
    return result;
  }
}
