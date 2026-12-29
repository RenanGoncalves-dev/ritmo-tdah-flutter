import '../../domain/models/brazil_region.dart';
import '../../domain/models/calendar_holiday.dart';
import '../services/brazil_school_calendar_service.dart';

/// Fonte única de verdade para região, rede escolar e ajustes manuais de feriados.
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
       _region = initialRegion,
       _network = initialNetwork;

  final BrazilSchoolCalendarService _calendarService;
  final DateTime _today;
  BrazilRegion _region;
  SchoolNetwork _network;
  final Set<String> _excludedHolidayKeys = <String>{};
  final Set<String> _discountRecessMonths = <String>{};

  DateTime get today => _today;
  BrazilRegion get region => _region;
  SchoolNetwork get network => _network;
  Set<String> get excludedHolidayKeys => Set.unmodifiable(_excludedHolidayKeys);

  void setRegion(BrazilRegion region) {
    _region = region;
  }

  void setNetwork(SchoolNetwork network) {
    _network = network;
  }

  void toggleHoliday(String isoKey) {
    if (!_excludedHolidayKeys.add(isoKey)) {
      _excludedHolidayKeys.remove(isoKey);
    }
  }

  bool isDiscountingRecess(int year, int month) =>
      _discountRecessMonths.contains('$year-$month');

  void toggleDiscountRecess(int year, int month) {
    final key = '$year-$month';
    if (!_discountRecessMonths.add(key)) {
      _discountRecessMonths.remove(key);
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
    return _calendarService.summarizeMonth(
      year: year,
      month: month,
      startDay: startDay,
      region: _region,
      network: _network,
      excludedHolidayKeys: _excludedHolidayKeys,
      discountSchoolRecess: isDiscountingRecess(year, month),
    );
  }

  int countWeekdayHolidaysInMonth(int year, int month) {
    return _calendarService
        .getMonthHolidays(
          year: year,
          month: month,
          region: _region,
          network: _network,
        )
        .where((h) => !h.isWeekend && !_excludedHolidayKeys.contains(h.isoKey))
        .length;
  }

  /// Verifica se uma data específica é feriado/ponte ativa na configuração atual.
  CalendarHoliday? activeHolidayOn(DateTime date) {
    final normalized = DateTime(date.year, date.month, date.day);
    final holidays = _calendarService.getMonthHolidays(
      year: normalized.year,
      month: normalized.month,
      region: _region,
      network: _network,
    );
    final key = dateToIsoKey(normalized);
    for (final holiday in holidays) {
      if (holiday.isoKey == key && !_excludedHolidayKeys.contains(key)) {
        return holiday;
      }
    }
    return null;
  }

  Map<String, CalendarHoliday> activeHolidaysInRange(
    DateTime start,
    DateTime end,
  ) {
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
