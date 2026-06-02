// lib/data/services/alarm_service.dart
// ignore_for_file: unused_field, deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../../core/constants/colors.dart';

// Model untuk menyimpan jadwal pengingat perjalanan
class TravelReminderModel {
  final int id;                 // Butuh ID unik (int) untuk membedakan notifikasi di OS
  final TimeOfDay reminderTime; // Jam pengingat
  final String destination;     // Nama destinasi
  final String notes;           // Catatan tambahan

  TravelReminderModel({
    required this.id,
    required this.reminderTime,
    required this.destination,
    required this.notes,
  });
}

// Service Pengingat Waktu Perjalanan Globly (Bertenaga Sistem OS - Kompatibel Versi 21+)
class TravelReminderService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  // ✅ 1. Inisialisasi Sistem Notifikasi HP (Dipanggil di main.dart)
  static Future<void> initNotification() async {
    // Setup untuk Android
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // Setup untuk iOS
    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    // 🔥 FIX EROR 1 & 2: Di versi 21+, initialize wajib menggunakan named parameter 'settings:'
    await _notificationsPlugin.initialize(settings: initializationSettings);
    
    // 🔥 FIX EROR 3: Menambahkan null-check '?.' sebelum memanggil requestNotificationsPermission
    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  // ✅ 2. Fungsi Picu Notifikasi Keluar Aplikasi (Instant / Scheduled)
  static Future<void> addReminder(TravelReminderModel reminder) async {
    final AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'globly_travel_reminders', // Channel ID
      'Pengingat Perjalanan Globly', // Channel Name
      channelDescription: 'Notifikasi pengingat jadwal keberangkatan dan trip Globly Travel',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      color: AppColors.primary, // 🍊 Menggunakan warna Orange Terang barumu di sistem HP!
      ledColor: AppColors.primary,
      ledOnMs: 1000,
      ledOffMs: 500,
    );

    const DarwinNotificationDetails iOSPlatformChannelSpecifics =
        DarwinNotificationDetails(presentSound: true, presentAlert: true, presentBadge: true);

    final NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iOSPlatformChannelSpecifics,
    );

    // 🔥 FIX EROR 4 & 5: Di versi 21+, fungsi .show() sekarang wajib memakai named parameters!
    await _notificationsPlugin.show(
      id: reminder.id,
      title: "Waktunya Trip ke ${reminder.destination}! ✈️",
      body: reminder.notes,
      notificationDetails: platformChannelSpecifics,
    );
  }

  // ✅ 3. Fungsi Membatalkan Alarm Tertentu jika User Menghapus Trip
  static Future<void> cancelReminder(int id) async {
    // 🔥 FIX EROR 6 & 7: Di versi 21+, fungsi .cancel() juga wajib memakai named parameter 'id:'
    await _notificationsPlugin.cancel(id: id);
  }

  // ✅ 4. Bersihkan semua antrean notifikasi jika diperlukan
  static Future<void> clearAllReminders() async {
    await _notificationsPlugin.cancelAll();
  }
}