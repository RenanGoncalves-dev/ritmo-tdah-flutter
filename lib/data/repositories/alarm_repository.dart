import '../../domain/models/important_alarm.dart';
import '../../domain/models/time_block.dart';
import '../services/alarm_scheduler_service.dart';
import 'calendar_repository.dart';

/// Repositório de alarmes importantes com pré-aviso de transição e pausa em feriados.
class AlarmRepository {
  AlarmRepository({
    required this._schedulerService,
    required this._calendarRepository,
  }) {
    _alarms.addAll([
      const ImportantAlarm(
        id: 'seed-a1',
        title: 'Tomar medicação da manhã',
        hour: 7,
        minute: 30,
        preAlertMinutes: 5,
        pauseOnHolidays: false,
        enabled: true,
      ),
      const ImportantAlarm(
        id: 'seed-a2',
        title: 'Sair para aula ou trabalho',
        hour: 8,
        minute: 0,
        preAlertMinutes: 15,
        pauseOnHolidays: true,
        enabled: true,
      ),
      const ImportantAlarm(
        id: 'seed-a3',
        title: 'Encerrar telas',
        hour: 21,
        minute: 30,
        preAlertMinutes: 10,
        pauseOnHolidays: true,
        enabled: false,
      ),
    ]);
    for (final alarm in _alarms) {
      if (alarm.enabled) {
        _schedulerService.schedule(alarm);
      }
    }
  }

  final AlarmSchedulerService _schedulerService;
  final CalendarRepository _calendarRepository;
  final List<ImportantAlarm> _alarms = [];
  bool _globalPauseOnHolidays = true;
  int _nextId = 1;

  List<ImportantAlarm> get alarms => List.unmodifiable(_alarms);
  bool get globalPauseOnHolidays => _globalPauseOnHolidays;

  void setGlobalPauseOnHolidays(bool value) {
    _globalPauseOnHolidays = value;
  }

  bool hasAlarmForTitle(String title) =>
      _alarms.any((alarm) => alarm.title == title);

  bool shouldFireOn(ImportantAlarm alarm, DateTime date) {
    if (!alarm.enabled) return false;
    if (_globalPauseOnHolidays && alarm.pauseOnHolidays) {
      if (_calendarRepository.activeHolidayOn(date) != null) {
        return false;
      }
    }
    return true;
  }

  Future<ImportantAlarm> addAlarm({
    required String title,
    required int hour,
    required int minute,
    required int preAlertMinutes,
    required bool pauseOnHolidays,
    String? sourceBlockId,
  }) async {
    final alarm = ImportantAlarm(
      id: 'alm-${_nextId++}',
      title: title.trim(),
      hour: hour,
      minute: minute,
      preAlertMinutes: preAlertMinutes,
      pauseOnHolidays: pauseOnHolidays,
      enabled: true,
      sourceBlockId: sourceBlockId,
    );
    _alarms.insert(0, alarm);
    await _schedulerService.schedule(alarm);
    return alarm;
  }

  Future<ImportantAlarm> promoteTimeBlock(TimeBlock block) {
    return addAlarm(
      title: block.title,
      hour: block.startMinutes ~/ 60,
      minute: block.startMinutes % 60,
      preAlertMinutes: 15,
      pauseOnHolidays: block.source != BlockSource.deviceCalendar,
      sourceBlockId: block.id,
    );
  }

  Future<void> toggleAlarm(String alarmId) async {
    final index = _alarms.indexWhere((a) => a.id == alarmId);
    if (index == -1) return;
    final updated = _alarms[index].copyWith(enabled: !_alarms[index].enabled);
    _alarms[index] = updated;
    if (updated.enabled) {
      await _schedulerService.schedule(updated);
    } else {
      await _schedulerService.cancel(updated.id);
    }
  }

  Future<void> removeAlarm(String alarmId) async {
    _alarms.removeWhere((a) => a.id == alarmId);
    await _schedulerService.cancel(alarmId);
  }
}
