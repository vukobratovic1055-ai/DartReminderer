import '../../models/task.dart';

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

extension TaskRules on Task {
  /// Da li task treba prikazati na dati dan (uzima u obzir prenošenje nezavršenih taskova).
  bool isVisibleOn(DateTime day) {
    if (isSameDay(day, date)) return true;
    if (day.isBefore(date)) return false;
    return !isDone;
  }

  /// Da li je task "zakasneo" (prošao rok, a nije završen) posmatrano sa datog dana.
  bool isLateOn(DateTime day) {
    if (isDone) return false;
    final dayOnly = DateTime(day.year, day.month, day.day);
    final deadlineOnly = DateTime(date.year, date.month, date.day)
        .add(Duration(days: durationDays - 1));
    return dayOnly.isAfter(deadlineOnly);
  }

  /// Sledeći termin standardnog remindera (svaka 2h od kreiranja), ili null ako nije primenjivo.
  DateTime? nextStandardReminder() {
    if (!useStandardReminder || isDone) return null;
    DateTime next = createdAt;
    final now = DateTime.now();
    final interval = Duration(minutes: standardReminderMinutes);
    while (!next.isAfter(now)) {
      next = next.add(interval);
    }
    return next;
  }
}