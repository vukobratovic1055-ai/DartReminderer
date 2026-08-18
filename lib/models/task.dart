class Task {
  final String id;
  String title;
  String description;
  DateTime date;
  DateTime createdAt;
  int durationDays;
  List<TimeOfDayValue> customReminders;
  bool useStandardReminder;
  int standardReminderMinutes; // 15, 30, 60, ili 120
  bool isDone;
  final int colorIndex;
  double posX;
  double posY;
  double width;
  double height;

  Task({
    required this.id,
    required this.title,
    required this.date,
    required this.createdAt,
    required this.colorIndex,
    required this.posX,
    required this.posY,
    this.width = 290,
    this.height = 260,
    this.description = '',
    this.durationDays = 1,
    List<TimeOfDayValue>? customReminders,
    this.useStandardReminder = false,
    this.standardReminderMinutes = 120,
    this.isDone = false,
  }) : customReminders = customReminders ?? [];

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'date': date.toIso8601String(),
    'createdAt': createdAt.toIso8601String(),
    'durationDays': durationDays,
    'customReminders': customReminders
        .map((r) => {'hour': r.hour, 'minute': r.minute})
        .toList(),
    'useStandardReminder': useStandardReminder,
    'standardReminderMinutes': standardReminderMinutes,
    'isDone': isDone,
    'colorIndex': colorIndex,
    'posX': posX,
    'posY': posY,
    'width': width,
    'height': height,
  };

  factory Task.fromJson(Map<String, dynamic> json) => Task(
    id: json['id'],
    title: json['title'],
    description: json['descriptioan'] ?? '',
    date: DateTime.parse(json['date']),
    createdAt: DateTime.parse(json['createdAt']),
    durationDays: json['durationDays'] ?? 1,
    customReminders: (json['customReminders'] as List<dynamic>? ?? [])
        .map((r) => TimeOfDayValue(hour: r['hour'], minute: r['minute']))
        .toList(),
    useStandardReminder: json['useStandardReminder'] ?? false,
    standardReminderMinutes: json['standardReminderMinutes'] ?? 120,
    isDone: json['isDone'] ?? false,
    colorIndex: json['colorIndex'],
    posX: (json['posX'] as num).toDouble(),
    posY: (json['posY'] as num).toDouble(),
    width: (json['width'] as num?)?.toDouble() ?? 290,
    height: (json['height'] as num?)?.toDouble() ?? 260,
  );
}

class TimeOfDayValue {
  final int hour;
  final int minute;

  const TimeOfDayValue({required this.hour, required this.minute});

  String format() {
    final h = hour.toString().padLeft(2, '0');
    final m = minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}