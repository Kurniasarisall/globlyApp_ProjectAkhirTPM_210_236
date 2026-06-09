import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz; 
import 'package:timezone/timezone.dart' as tz;

class NotificationHelper {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();

  static Future<void> initNotification() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
      InitializationSettings(android: initializationSettingsAndroid);

    await _notificationsPlugin.initialize(
      settings: initializationSettings, 
      onDidReceiveNotificationResponse: (NotificationResponse response) {},
    );
  }

  /// 📢 Menampilkan Notifikasi Langsung
  static Future<void> tampilkanNotifikasiSederhana({
    required String judul,
    required String isiPesan,
  }) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'globly_channel_id',
      'Globly Notifications',
      channelDescription: 'Saluran notifikasi utama aplikasi Globly Explorer',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
    );

    const NotificationDetails platformChannelSpecifics =
        NotificationDetails(android: androidPlatformChannelSpecifics);

    await _notificationsPlugin.show(
      id: 0,
      title: judul,
      body: isiPesan,
      notificationDetails: platformChannelSpecifics,
    );
  }

  /// ⏰ FIX AKURAT VERSI 17+: Menghapus parameter usang uiLocalNotificationDateInterpretation
  static Future<void> jadwalkanNotifikasi({
    required int id,
    required String judul,
    required String isiPesan,
    required DateTime waktuEksekusi,
  }) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'globly_scheduled_channel_id',
      'Globly Reminders',
      channelDescription: 'Saluran pengingat perjalanan terjadwal Globly',
      importance: Importance.high,
      priority: Priority.high,
    );

    const NotificationDetails platformChannelSpecifics =
        NotificationDetails(android: androidDetails);

    await _notificationsPlugin.zonedSchedule(
      id: id,                                      
      title: judul,                                
      body: isiPesan,                              
      scheduledDate: tz.TZDateTime.from(waktuEksekusi, tz.local), 
      notificationDetails: platformChannelSpecifics, 
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle, 
      // 📝 parameter uiLocalNotificationDateInterpretation TELAH DIHAPUS DI SINI
    );
  }
}