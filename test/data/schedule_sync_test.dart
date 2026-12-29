import 'package:flutter_test/flutter_test.dart';
import 'package:ritmo/data/repositories/schedule_repository.dart';
import 'package:ritmo/data/services/device_calendar_service.dart';
import 'package:ritmo/domain/models/time_block.dart';

void main() {
  group('ScheduleRepository and SimulatedDeviceCalendarService', () {
    test('syncWithDeviceCalendar imports native events idempotently', () async {
      final calendarService = SimulatedDeviceCalendarService();
      final repo = ScheduleRepository(deviceCalendarService: calendarService);

      final weekStart = DateTime(2026, 12, 28);
      final weekEnd = DateTime(2027, 1, 3);

      final firstSyncCount = await repo.syncWithDeviceCalendar(
        rangeStart: weekStart,
        rangeEnd: weekEnd,
      );
      expect(firstSyncCount, greaterThan(0));

      final importedAfterFirst = repo
          .blocksForDate(DateTime(2026, 12, 29))
          .where((b) => b.source == BlockSource.deviceCalendar)
          .toList();
      expect(importedAfterFirst, isNotEmpty);

      final totalBlocksFirst = repo.allBlocks.length;

      // Second sync must NOT duplicate already imported device events.
      await repo.syncWithDeviceCalendar(
        rangeStart: weekStart,
        rangeEnd: weekEnd,
      );
      expect(repo.allBlocks.length, equals(totalBlocksFirst));
      expect(repo.lastSyncedAt, isNotNull);
    });

    test('exports newly created app block to simulated device calendar when requested', () async {
      final calendarService = SimulatedDeviceCalendarService();
      final repo = ScheduleRepository(deviceCalendarService: calendarService);

      final created = await repo.addTimeBlock(
        date: DateTime(2026, 12, 30),
        startMinutes: 11 * 60,
        durationMinutes: 60,
        title: 'Estudar lógica',
        note: 'Sem celular por perto',
        exportToDeviceCalendar: true,
      );

      expect(created.externalEventId, isNotNull);
      expect(
        calendarService.exportedEventIds,
        contains(created.externalEventId),
      );
    });
  });
}
