enum BlockSource { ritmo, deviceCalendar }

class TimeBlock {
  const TimeBlock({
    required this.id,
    required this.date,
    required this.startMinutes,
    required this.durationMinutes,
    required this.title,
    required this.note,
    required this.source,
    this.externalEventId,
  });

  final String id;
  final DateTime date;
  final int startMinutes;
  final int durationMinutes;
  final String title;
  final String note;
  final BlockSource source;
  final String? externalEventId;

  int get endMinutes => startMinutes + durationMinutes;

  String get formattedStart => _formatMinutes(startMinutes);
  String get formattedEnd => _formatMinutes(endMinutes);

  static String _formatMinutes(int totalMinutes) {
    final normalized = totalMinutes % (24 * 60);
    final h = (normalized ~/ 60).toString().padLeft(2, '0');
    final m = (normalized % 60).toString().padLeft(2, '0');
    return '$h:$m';
  }
}
