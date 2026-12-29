class ImportantAlarm {
  const ImportantAlarm({
    required this.id,
    required this.title,
    required this.hour,
    required this.minute,
    required this.preAlertMinutes,
    required this.pauseOnHolidays,
    this.enabled = true,
    this.sourceBlockId,
  });

  final String id;
  final String title;
  final int hour;
  final int minute;
  final int preAlertMinutes;
  final bool pauseOnHolidays;
  final bool enabled;
  final String? sourceBlockId;

  String get formattedTime =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  ImportantAlarm copyWith({
    String? title,
    int? hour,
    int? minute,
    int? preAlertMinutes,
    bool? pauseOnHolidays,
    bool? enabled,
  }) {
    return ImportantAlarm(
      id: id,
      title: title ?? this.title,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      preAlertMinutes: preAlertMinutes ?? this.preAlertMinutes,
      pauseOnHolidays: pauseOnHolidays ?? this.pauseOnHolidays,
      enabled: enabled ?? this.enabled,
      sourceBlockId: sourceBlockId,
    );
  }
}
