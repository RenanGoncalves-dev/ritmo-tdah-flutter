import 'package:material_ui/material_ui.dart';

import '../../../data/repositories/calendar_repository.dart';
import '../../../domain/models/brazil_region.dart';
import '../../../domain/models/calendar_holiday.dart';
import '../formatters/brl_formatter.dart';

/// Estado compartilhado de mês selecionado, região do Brasil e rede escolar.
class CalendarContextViewModel extends ChangeNotifier {
  CalendarContextViewModel({
    required CalendarRepository calendarRepository,
    this._minYear = 2025,
    this._maxYear = 2028,
  }) : _calendarRepository = calendarRepository,
       _viewYear = calendarRepository.today.year,
       _viewMonth = calendarRepository.today.month;

  final CalendarRepository _calendarRepository;
  final int _minYear;
  final int _maxYear;
  int _viewYear;
  int _viewMonth;

  int get viewYear => _viewYear;
  int get viewMonth => _viewMonth;
  int get minYear => _minYear;
  int get maxYear => _maxYear;
  DateTime get today => _calendarRepository.today;
  BrazilRegion get region => _calendarRepository.region;
  SchoolNetwork get network => _calendarRepository.network;
  bool get isCurrentMonth =>
      _calendarRepository.isCurrentMonth(_viewYear, _viewMonth);

  String get monthYearLabel => BrlFormatter.monthYear(_viewYear, _viewMonth);
  String get regionNetworkLabel => '${region.label} · ${network.shortCode}';

  bool canStep(int deltaMonths) {
    final target = DateTime(_viewYear, _viewMonth + deltaMonths, 1);
    return target.year >= _minYear && target.year <= _maxYear;
  }

  void stepMonth(int deltaMonths) {
    final target = DateTime(_viewYear, _viewMonth + deltaMonths, 1);
    if (target.year < _minYear || target.year > _maxYear) return;
    _viewYear = target.year;
    _viewMonth = target.month;
    notifyListeners();
  }

  void setMonth(int year, int month) {
    if (year < _minYear || year > _maxYear || month < 1 || month > 12) return;
    _viewYear = year;
    _viewMonth = month;
    notifyListeners();
  }

  void setRegion(BrazilRegion region) {
    if (_calendarRepository.region == region) return;
    _calendarRepository.setRegion(region);
    notifyListeners();
  }

  void setNetwork(SchoolNetwork network) {
    if (_calendarRepository.network == network) return;
    _calendarRepository.setNetwork(network);
    notifyListeners();
  }

  void toggleHoliday(String isoKey) {
    _calendarRepository.toggleHoliday(isoKey);
    notifyListeners();
  }

  void toggleDiscountRecess() {
    _calendarRepository.toggleDiscountRecess(_viewYear, _viewMonth);
    notifyListeners();
  }

  MonthlyWorkdaySummary summarizeSelectedMonth({
    MonthScope scope = MonthScope.remainingFromToday,
  }) {
    return _calendarRepository.summarizeMonth(
      year: _viewYear,
      month: _viewMonth,
      scope: scope,
    );
  }

  int countWeekdayHolidaysInMonth(int year, int month) =>
      _calendarRepository.countWeekdayHolidaysInMonth(year, month);

  CalendarHoliday? activeHolidayOn(DateTime date) =>
      _calendarRepository.activeHolidayOn(date);

  Map<String, CalendarHoliday> activeHolidaysInRange(
    DateTime start,
    DateTime end,
  ) => _calendarRepository.activeHolidaysInRange(start, end);
}
