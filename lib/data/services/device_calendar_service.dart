import '../../domain/models/calendar_holiday.dart';
import '../../domain/models/time_block.dart';

class DeviceCalendarEvent {
  const DeviceCalendarEvent({
    required this.externalId,
    required this.date,
    required this.startMinutes,
    required this.durationMinutes,
    required this.title,
    required this.calendarName,
  });

  final String externalId;
  final DateTime date;
  final int startMinutes;
  final int durationMinutes;
  final String title;
  final String calendarName;
}

/// Contrato desacoplado para integração com o calendário nativo do dispositivo.
///
/// Para uso em produção, implemente este contrato usando o plugin
/// `device_calendar` e injete-o em `ScheduleRepository`.
abstract interface class DeviceCalendarService {
  Future<List<DeviceCalendarEvent>> fetchEvents({
    required DateTime rangeStart,
    required DateTime rangeEnd,
  });

  Future<String> exportBlock(TimeBlock block);
}

/// Simulador determinístico em memória para desenvolvimento e testes.
class SimulatedDeviceCalendarService implements DeviceCalendarService {
  SimulatedDeviceCalendarService({this.simulatedLatency = Duration.zero});

  final Duration simulatedLatency;
  final Set<String> _exportedEventIds = <String>{};
  int _exportSeq = 1;

  Set<String> get exportedEventIds => Set.unmodifiable(_exportedEventIds);

  @override
  Future<List<DeviceCalendarEvent>> fetchEvents({
    required DateTime rangeStart,
    required DateTime rangeEnd,
  }) async {
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }

    final result = <DeviceCalendarEvent>[];
    var cursor = DateTime(rangeStart.year, rangeStart.month, rangeStart.day);
    final last = DateTime(rangeEnd.year, rangeEnd.month, rangeEnd.day);

    while (!cursor.isAfter(last)) {
      final key = dateToIsoKey(cursor);
      if (cursor.weekday == DateTime.tuesday) {
        result.add(
          DeviceCalendarEvent(
            externalId: 'dev-dent-$key',
            date: cursor,
            startMinutes: 13 * 60,
            durationMinutes: 45,
            title: 'Consulta odontológica',
            calendarName: 'Agenda do telefone',
          ),
        );
      } else if (cursor.weekday == DateTime.wednesday) {
        result.add(
          DeviceCalendarEvent(
            externalId: 'dev-team-$key',
            date: cursor,
            startMinutes: 18 * 60 + 30,
            durationMinutes: 60,
            title: 'Reunião de grupo',
            calendarName: 'Agenda do telefone',
          ),
        );
      } else if (cursor.weekday == DateTime.friday) {
        result.add(
          DeviceCalendarEvent(
            externalId: 'dev-ment-$key',
            date: cursor,
            startMinutes: 14 * 60,
            durationMinutes: 60,
            title: 'Orientação semanal',
            calendarName: 'Agenda do telefone',
          ),
        );
      }
      cursor = cursor.add(const Duration(days: 1));
    }

    return result;
  }

  @override
  Future<String> exportBlock(TimeBlock block) async {
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    final id = 'exported-${_exportSeq++}-${dateToIsoKey(block.date)}';
    _exportedEventIds.add(id);
    return id;
  }
}
