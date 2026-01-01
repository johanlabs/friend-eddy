import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    final initializationSettings = InitializationSettings(
      linux: LinuxInitializationSettings(defaultActionName: 'Open Friend Eddy'),
    );
    await flutterLocalNotificationsPlugin.initialize(initializationSettings);
  }

  Future<void> scheduleNotifications() async {
    // Exemplo básico: agendar notificação de teste 5 segundos depois
    final now = DateTime.now();
    await flutterLocalNotificationsPlugin.zonedSchedule(
      0,
      'Friend Eddy',
      'Notificação de teste',
      tz.TZDateTime.from(now.add(Duration(seconds: 5)), tz.local),
      NotificationDetails(
        linux: LinuxNotificationDetails(),
      ),
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      androidAllowWhileIdle: true,
      matchDateTimeComponents: null,
    );
  }
}