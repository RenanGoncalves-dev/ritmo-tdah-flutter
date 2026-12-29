import 'package:material_ui/material_ui.dart';

import '../../../../data/repositories/schedule_repository.dart';
import '../../../../domain/models/calendar_holiday.dart';
import '../../../../domain/models/time_block.dart';
import '../../../core/state/calendar_context_view_model.dart';

class ScheduleViewModel extends ChangeNotifier {
  ScheduleViewModel({
    required this._scheduleRepository,
    required CalendarContextViewModel calendarContext,
  }) : _calendarContext = calendarContext {
    _lastMonthKey = '${calendarContext.viewYear}-${calendarContext.viewMonth}';
    _selectedDayIndex = _initialDayIndex();
    _calendarContext.addListener(_onContextChanged);
  }

  final ScheduleRepository _scheduleRepository;
  final CalendarContextViewModel _calendarContext;
  late String _lastMonthKey;
  int _selectedDayIndex = 0;
  int _weekOffset = 0;
  bool _isSyncing = false;

  int get selectedDayIndex => _selectedDayIndex;
  bool get isSyncing => _isSyncing;
  DateTime? get lastSyncedAt => _scheduleRepository.lastSyncedAt;

  int _initialDayIndex() {
    if (_calendarContext.isCurrentMonth) {
      return _calendarContext.today.weekday - 1;
    }
    return 0;
  }

  DateTime get weekMonday {
    final anchor = _calendarContext.isCurrentMonth
        ? _calendarContext.today
        : DateTime(_calendarContext.viewYear, _calendarContext.viewMonth, 1);
    final baseMonday = anchor.subtract(Duration(days: anchor.weekday - 1));
    return DateTime(
      baseMonday.year,
      baseMonday.month,
      baseMonday.day + (_weekOffset * 7),
    );
  }

  List<DateTime> get weekDates {
    final monday = weekMonday;
    return List.generate(
      7,
      (index) => DateTime(monday.year, monday.month, monday.day + index),
    );
  }

  DateTime get selectedDate => weekDates[_selectedDayIndex];

  Map<String, CalendarHoliday> get holidaysInWeek {
    final dates = weekDates;
    return _calendarContext.activeHolidaysInRange(dates.first, dates.last);
  }

  CalendarHoliday? get selectedDayHoliday =>
      _calendarContext.activeHolidayOn(selectedDate);

  List<TimeBlock> get blocksForSelectedDay =>
      _scheduleRepository.blocksForDate(selectedDate);

  void selectDay(int index) {
    if (index < 0 || index > 6) return;
    _selectedDayIndex = index;
    notifyListeners();
  }

  void stepWeek(int deltaWeeks) {
    _weekOffset += deltaWeeks;
    notifyListeners();
  }

  Future<int> syncWithDeviceCalendar() async {
    if (_isSyncing) return 0;
    _isSyncing = true;
    notifyListeners();
    try {
      final dates = weekDates;
      return await _scheduleRepository.syncWithDeviceCalendar(
        rangeStart: dates.first,
        rangeEnd: dates.last,
      );
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  Future<TimeBlock> addTimeBlock({
    required int startMinutes,
    required int durationMinutes,
    required String title,
    required String note,
    bool exportToDeviceCalendar = false,
  }) async {
    final block = await _scheduleRepository.addTimeBlock(
      date: selectedDate,
      startMinutes: startMinutes,
      durationMinutes: durationMinutes,
      title: title,
      note: note,
      exportToDeviceCalendar: exportToDeviceCalendar,
    );
    notifyListeners();
    return block;
  }

  void _onContextChanged() {
    final monthKey =
        '${_calendarContext.viewYear}-${_calendarContext.viewMonth}';
    if (monthKey != _lastMonthKey) {
      _lastMonthKey = monthKey;
      _weekOffset = 0;
      _selectedDayIndex = _initialDayIndex();
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _calendarContext.removeListener(_onContextChanged);
    super.dispose();
  }
}
