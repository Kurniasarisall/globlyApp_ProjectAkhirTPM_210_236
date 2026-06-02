import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationHelper {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();

  static Future<void> initNotification() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);

    // 🛠️ FIX AKURAT: Tambahkan keyword 'settings:' di depan variabelnya
    await _notificationsPlugin.initialize(
      settings: initializationSettings, // <--- Nama parameternya wajib ditulis di sini!
      onDidReceiveNotificationResponse: (NotificationResponse response) {},
    );
  }

  static Future<void> tampilkanNotifikasiSederhana({
    required String judul,
    required String isiPesan,
  }) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'globly_channel_id',
      'Globly Notifications',
      channelDescription: 'Saluran notifikasi utama aplikasi Globly Explorer',
      importance: Importance.max,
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
}