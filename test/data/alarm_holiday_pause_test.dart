import 'package:flutter_test/flutter_test.dart';
import 'package:ritmo/data/repositories/alarm_repository.dart';
import 'package:ritmo/data/repositories/calendar_repository.dart';
import 'package:ritmo/data/services/alarm_scheduler_service.dart';
import 'package:ritmo/data/services/brazil_school_calendar_service.dart';
import 'package:ritmo/domain/models/brazil_region.dart';
import 'package:ritmo/domain/models/time_block.dart';

void main() {
  group('AlarmRepository and SimulatedAlarmSchedulerService', () {
    late SimulatedAlarmSchedulerService scheduler;
    late CalendarRepository calendarRepo;
    late AlarmRepository alarmRepo;

    setUp(() {
      scheduler = SimulatedAlarmSchedulerService();
      calendarRepo = CalendarRepository(
        calendarService: BrazilSchoolCalendarService(),
        today: DateTime(2026, 12, 29),
        initialRegion: BrazilRegion.nordeste,
        initialNetwork: SchoolNetwork.federal,
      );
      alarmRepo = AlarmRepository(
        schedulerService: scheduler,
        calendarRepository: calendarRepo,
      );
    });

    test('schedules both main alarm and transition pre-alert', () async {
      final alarm = await alarmRepo.addAlarm(
        title: 'Sair para aula',
        hour: 8,
        minute: 0,
        preAlertMinutes: 15,
        pauseOnHolidays: true,
      );

      final scheduled = scheduler.scheduledByAlarmId[alarm.id];
      expect(scheduled, isNotNull);
      expect(scheduled!.triggerTimeMinutes, equals(8 * 60));
      expect(scheduled.preAlertTimeMinutes, equals(7 * 60 + 45));
    });

    test('promotes a TimeBlock into an ImportantAlarm with 15 min transition pre-alert', () async {
      final block = TimeBlock(
        id: 'blk-1',
        date: DateTime(2026, 12, 29),
        startMinutes: 14 * 60,
        durationMinutes: 60,
        title: 'Revisão financeira',
        note: 'Conferir cota do mês',
        source: BlockSource.ritmo,
      );

      final promoted = await alarmRepo.promoteTimeBlock(block);
      expect(promoted.title, equals('Revisão financeira'));
      expect(promoted.hour, equals(14));
      expect(promoted.minute, equals(0));
      expect(promoted.preAlertMinutes, equals(15));
      expect(scheduler.scheduledByAlarmId.containsKey(promoted.id), isTrue);
    });

    test('pauses routine alarms on regional holidays while keeping critical medication alarms active', () async {
      final routine = await alarmRepo.addAlarm(
        title: 'Ir ao campus',
        hour: 7,
        minute: 30,
        preAlertMinutes: 15,
        pauseOnHolidays: true,
      );
      final critical = await alarmRepo.addAlarm(
        title: 'Medicação',
        hour: 7,
        minute: 30,
        preAlertMinutes: 5,
        pauseOnHolidays: false,
      );

      // Default Padrão instance has academic calendar disabled -> routine alarm fires normally
      final saoJoao = DateTime(2027, 6, 24);
      expect(calendarRepo.isAcademicCalendarEnabled, isFalse);
      expect(alarmRepo.shouldFireOn(routine, saoJoao), isTrue);
      expect(alarmRepo.shouldFireOn(critical, saoJoao), isTrue);

      // Once user opts into academic calendar, routine alarm pauses on São João
      calendarRepo.setAcademicCalendarEnabled(true);
      expect(alarmRepo.shouldFireOn(routine, saoJoao), isFalse);
      expect(alarmRepo.shouldFireOn(critical, saoJoao), isTrue);

      // When global pause is turned off, routine alarm fires even on holidays
      alarmRepo.setGlobalPauseOnHolidays(false);
      expect(alarmRepo.shouldFireOn(routine, saoJoao), isTrue);

      // Regular non-holiday weekday fires normally
      alarmRepo.setGlobalPauseOnHolidays(true);
      expect(alarmRepo.shouldFireOn(routine, DateTime(2027, 6, 22)), isTrue);
    });
  });
}
