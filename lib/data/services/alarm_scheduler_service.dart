import '../../domain/models/important_alarm.dart';

class ScheduledAlarmRecord {
  const ScheduledAlarmRecord({
    required this.alarmId,
    required this.title,
    required this.triggerTimeMinutes,
    required this.preAlertTimeMinutes,
    required this.pauseOnHolidays,
  });

  final String alarmId;
  final String title;
  final int triggerTimeMinutes;
  final int? preAlertTimeMinutes;
  final bool pauseOnHolidays;
}

/// Contrato desacoplado para agendamento nativo de alarmes e pré-avisos.
///
/// Para uso em produção, implemente com `alarm` ou
/// `flutter_local_notifications` e injete em `AlarmRepository`.
abstract interface class AlarmSchedulerService {
  Future<void> schedule(ImportantAlarm alarm);
  Future<void> cancel(String alarmId);
}

class SimulatedAlarmSchedulerService implements AlarmSchedulerService {
  final Map<String, ScheduledAlarmRecord> _scheduled = {};

  Map<String, ScheduledAlarmRecord> get scheduledByAlarmId =>
      Map.unmodifiable(_scheduled);

  @override
  Future<void> schedule(ImportantAlarm alarm) async {
    if (!alarm.enabled) {
      _scheduled.remove(alarm.id);
      return;
    }
    final mainMinutes = alarm.hour * 60 + alarm.minute;
    final preAlert = alarm.preAlertMinutes > 0
        ? (mainMinutes - alarm.preAlertMinutes + 24 * 60) % (24 * 60)
        : null;
    _scheduled[alarm.id] = ScheduledAlarmRecord(
      alarmId: alarm.id,
      title: alarm.title,
      triggerTimeMinutes: mainMinutes,
      preAlertTimeMinutes: preAlert,
      pauseOnHolidays: alarm.pauseOnHolidays,
    );
  }

  @override
  Future<void> cancel(String alarmId) async {
    _scheduled.remove(alarmId);
  }
}
