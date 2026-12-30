import 'package:material_ui/material_ui.dart';

import '../../../../data/repositories/alarm_repository.dart';
import '../../../../domain/models/calendar_holiday.dart';
import '../../../../domain/models/important_alarm.dart';
import '../../../../domain/models/time_block.dart';
import '../../../core/state/calendar_context_view_model.dart';

class AlarmsViewModel extends ChangeNotifier {
  AlarmsViewModel({
    required this._alarmRepository,
    required this._calendarContext,
  }) {
    _calendarContext.addListener(_onContextChanged);
  }

  final AlarmRepository _alarmRepository;
  final CalendarContextViewModel _calendarContext;

  List<ImportantAlarm> get alarms => _alarmRepository.alarms;
  bool get globalPauseOnHolidays => _alarmRepository.globalPauseOnHolidays;
  bool get isAcademicCalendarEnabled =>
      _calendarContext.isAcademicCalendarEnabled;

  int get activeHolidaysInSelectedMonth {
    final summary = _calendarContext.summarizeSelectedMonth(
      scope: MonthScope.fullMonth,
    );
    return summary.activeHolidayWeekdays;
  }

  String get selectedMonthName => _calendarContext.monthYearLabel;

  bool hasAlarmForTitle(String title) =>
      _alarmRepository.hasAlarmForTitle(title);

  void setGlobalPauseOnHolidays(bool value) {
    _alarmRepository.setGlobalPauseOnHolidays(value);
    notifyListeners();
  }

  Future<ImportantAlarm> addAlarm({
    required String title,
    required int hour,
    required int minute,
    required int preAlertMinutes,
    required bool pauseOnHolidays,
  }) async {
    final created = await _alarmRepository.addAlarm(
      title: title,
      hour: hour,
      minute: minute,
      preAlertMinutes: preAlertMinutes,
      pauseOnHolidays: pauseOnHolidays,
    );
    notifyListeners();
    return created;
  }

  Future<ImportantAlarm> promoteTimeBlock(TimeBlock block) async {
    final created = await _alarmRepository.promoteTimeBlock(block);
    notifyListeners();
    return created;
  }

  Future<void> toggleAlarm(String alarmId) async {
    await _alarmRepository.toggleAlarm(alarmId);
    notifyListeners();
  }

  Future<void> removeAlarm(String alarmId) async {
    await _alarmRepository.removeAlarm(alarmId);
    notifyListeners();
  }

  void _onContextChanged() => notifyListeners();

  @override
  void dispose() {
    _calendarContext.removeListener(_onContextChanged);
    super.dispose();
  }
}
