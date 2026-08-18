import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';
import '../models/task.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
  FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    tz.initializeTimeZones();
    try {
      final currentTimeZone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(currentTimeZone));
    } catch (_) {
      tz.setLocalLocation(tz.UTC);
    }

    const windowsSettings = WindowsInitializationSettings(
      appName: 'Daily Planner',
      appUserModelId: 'com.dailyplanner.app',
      guid: '5de1a1f3-8f4f-4c69-8e2a-3f0f0c9d8b60', // fiksni GUID za ovu aplikaciju
    );

    const initSettings = InitializationSettings(windows: windowsSettings);
    final initialized = await _plugin.initialize(settings: initSettings);
    print('NOTIFIKACIJE: inicijalizacija uspela = $initialized');
  }

  static int _baseId(String taskId) => taskId.hashCode & 0x7fffffff;

  /// Zakazuje sve podsetnike za dati task (sopstvene + standardne ako je uključeno).
  /// Uvek prvo otkazuje stare zakazane notifikacije za taj task, pa zakazuje ponovo.
  static Future<void> scheduleForTask(Task task) async {
    await cancelForTask(task);
    if (task.isDone) return;

    final base = _baseId(task.id);
    int index = 0;

    for (final reminder in task.customReminders) {
      final scheduled = DateTime(
        task.date.year,
        task.date.month,
        task.date.day,
        reminder.hour,
        reminder.minute,
      );
      if (scheduled.isAfter(DateTime.now())) {
        await _scheduleOne(
          id: base + index,
          title: task.title,
          body: task.description.isNotEmpty ? task.description : 'Podsetnik za task',
          time: scheduled,
        );
      }
      index++;
    }

    if (task.useStandardReminder) {
      DateTime next = task.createdAt;
      final deadline = task.date.add(Duration(days: task.durationDays));
      final interval = Duration(minutes: task.standardReminderMinutes);
      int count = 0;
      while (next.isBefore(deadline) && count < 48) {
        next = next.add(interval);
        if (next.isAfter(DateTime.now()) && next.isBefore(deadline)) {
          await _scheduleOne(
            id: base + 1000 + count,
            title: task.title,
            body: task.description.isNotEmpty ? task.description : 'Standardni podsetnik',
            time: next,
          );
          count++;
        }
      }
    }
  }

  static Future<void> _scheduleOne({
    required int id,
    required String title,
    required String body,
    required DateTime time,
  }) async {
    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: tz.TZDateTime.from(time, tz.local),
      notificationDetails: const NotificationDetails(
        windows: WindowsNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  /// Otkazuje sve moguće notifikacije vezane za ovaj task (pokriva i sopstvene i standardne id opsege).
  static Future<void> cancelForTask(Task task) async {
    final base = _baseId(task.id);
    for (int i = 0; i < 30; i++) {
      await _plugin.cancel(id: base + i);
    }
    for (int i = 0; i < 48; i++) {
      await _plugin.cancel(id: base + 1000 + i);
    }
  }
  /// Šalje notifikaciju odmah, bez zakazivanja - za debug/testiranje.
  static Future<void> sendTestNotification() async {
    try {
      await _plugin.show(
        id: 999999,
        title: 'Test notifikacija',
        body: 'Ako ovo vidiš, notifikacije rade!',
        notificationDetails: const NotificationDetails(
          windows: WindowsNotificationDetails(),
        ),
      );
      print('NOTIFIKACIJA: show() pozvan bez greške');
    } catch (e, stack) {
      print('NOTIFIKACIJA GREŠKA: $e');
      print(stack);
    }
  }
}