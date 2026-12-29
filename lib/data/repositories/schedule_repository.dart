import '../../domain/models/calendar_holiday.dart';
import '../../domain/models/time_block.dart';
import '../services/device_calendar_service.dart';

/// Repositório da agenda semanal com sincronização idempotente simulada.
class ScheduleRepository {
  ScheduleRepository({
    required this._deviceCalendarService,
    DateTime? seedMonday,
  }) {
    final base = seedMonday ?? DateTime(2026, 12, 28);
    _seedDefaultWeek(base);
  }

  final DeviceCalendarService _deviceCalendarService;
  final List<TimeBlock> _blocks = [];
  DateTime? _lastSyncedAt;
  int _nextId = 1;

  List<TimeBlock> get allBlocks => List.unmodifiable(_blocks);
  DateTime? get lastSyncedAt => _lastSyncedAt;

  void _seedDefaultWeek(DateTime monday) {
    DateTime day(int offset) =>
        DateTime(monday.year, monday.month, monday.day + offset);

    _blocks.addAll([
      TimeBlock(
        id: 'seed-m1',
        date: day(0),
        startMinutes: 8 * 60 + 30,
        durationMinutes: 90,
        title: 'Bloco de foco profundo',
        note: 'Uma entrega sem notificações',
        source: BlockSource.ritmo,
      ),
      TimeBlock(
        id: 'seed-m2',
        date: day(0),
        startMinutes: 14 * 60,
        durationMinutes: 60,
        title: 'Revisão financeira da semana',
        note: 'Conferir cota diária e faturas',
        source: BlockSource.ritmo,
      ),
      TimeBlock(
        id: 'seed-t1',
        date: day(1),
        startMinutes: 9 * 60,
        durationMinutes: 60,
        title: 'Mensagens e e-mails',
        note: 'Janela fixa de 1 hora',
        source: BlockSource.ritmo,
      ),
      TimeBlock(
        id: 'seed-t2',
        date: day(1),
        startMinutes: 15 * 60,
        durationMinutes: 90,
        title: 'Projeto principal',
        note: 'Pausa curta aos 45 min',
        source: BlockSource.ritmo,
      ),
      TimeBlock(
        id: 'seed-q1',
        date: day(2),
        startMinutes: 8 * 60 + 30,
        durationMinutes: 120,
        title: 'Aulas / bloco de trabalho',
        note: 'Maior energia do dia',
        source: BlockSource.ritmo,
      ),
      TimeBlock(
        id: 'seed-qi1',
        date: day(3),
        startMinutes: 10 * 60,
        durationMinutes: 60,
        title: 'Leitura e resumo',
        note: 'Anotar 3 ideias principais',
        source: BlockSource.ritmo,
      ),
      TimeBlock(
        id: 'seed-s1',
        date: day(4),
        startMinutes: 9 * 60,
        durationMinutes: 90,
        title: 'Fechar pendências',
        note: 'Limpar cabeça para o fim de semana',
        source: BlockSource.ritmo,
      ),
      TimeBlock(
        id: 'seed-sa1',
        date: day(5),
        startMinutes: 10 * 60 + 30,
        durationMinutes: 60,
        title: 'Descanso livre',
        note: 'Sem metas fixas',
        source: BlockSource.ritmo,
      ),
      TimeBlock(
        id: 'seed-do1',
        date: day(6),
        startMinutes: 18 * 60,
        durationMinutes: 45,
        title: 'Revisar alarmes de segunda',
        note: 'Confirmar horários da semana',
        source: BlockSource.ritmo,
      ),
    ]);
  }

  List<TimeBlock> blocksForDate(DateTime date) {
    final key = dateToIsoKey(date);
    final matches =
        _blocks.where((block) => dateToIsoKey(block.date) == key).toList()
          ..sort((a, b) => a.startMinutes.compareTo(b.startMinutes));
    return matches;
  }

  Future<TimeBlock> addTimeBlock({
    required DateTime date,
    required int startMinutes,
    required int durationMinutes,
    required String title,
    required String note,
    bool exportToDeviceCalendar = false,
  }) async {
    final draft = TimeBlock(
      id: 'blk-${_nextId++}',
      date: DateTime(date.year, date.month, date.day),
      startMinutes: startMinutes,
      durationMinutes: durationMinutes,
      title: title.trim(),
      note: note.trim().isEmpty ? 'Bloco de tempo' : note.trim(),
      source: BlockSource.ritmo,
    );

    String? externalId;
    if (exportToDeviceCalendar) {
      externalId = await _deviceCalendarService.exportBlock(draft);
    }

    final saved = externalId == null
        ? draft
        : TimeBlock(
            id: draft.id,
            date: draft.date,
            startMinutes: draft.startMinutes,
            durationMinutes: draft.durationMinutes,
            title: draft.title,
            note: draft.note,
            source: draft.source,
            externalEventId: externalId,
          );
    _blocks.add(saved);
    return saved;
  }

  Future<int> syncWithDeviceCalendar({
    required DateTime rangeStart,
    required DateTime rangeEnd,
  }) async {
    final events = await _deviceCalendarService.fetchEvents(
      rangeStart: rangeStart,
      rangeEnd: rangeEnd,
    );
    final existingExternalIds = _blocks
        .map((b) => b.externalEventId)
        .whereType<String>()
        .toSet();

    var addedCount = 0;
    for (final event in events) {
      if (existingExternalIds.contains(event.externalId)) continue;
      _blocks.add(
        TimeBlock(
          id: 'sync-${event.externalId}',
          date: event.date,
          startMinutes: event.startMinutes,
          durationMinutes: event.durationMinutes,
          title: event.title,
          note: event.calendarName,
          source: BlockSource.deviceCalendar,
          externalEventId: event.externalId,
        ),
      );
      existingExternalIds.add(event.externalId);
      addedCount++;
    }

    _lastSyncedAt = DateTime.now();
    return addedCount;
  }
}
