// lib/data/services/alarm_service.dart
// ignore_for_file: unused_field, deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../../core/constants/colors.dart';

// Model untuk menyimpan jadwal pengingat perjalanan
class TravelReminderModel {
  final int id;                 // ID unik untuk membedakan notifikasi di OS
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

// Service Pengingat Waktu Perjalanan Globly
class TravelReminderService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  // ✅ 1. Inisialisasi Sistem Notifikasi & Zona Waktu HP (Dipanggil di main.dart)
  static Future<void> initNotification() async {
    // Memuat database seluruh zona waktu dunia
    tz.initializeTimeZones();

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

    // Inisialisasi settings ke plugin
    await _notificationsPlugin.initialize(settings: initializationSettings);
    
    // Request izin notifikasi untuk Android 13+ / API 33+
    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  // ✅ 2. Fungsi Menjadwalkan Alarm Sesuai Jam Pilihan (Zoned Schedule)
  static Future<void> addReminder(TravelReminderModel reminder) async {
    final AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'globly_travel_reminders', 
      'Pengingat Perjalanan Globly', 
      channelDescription: 'Notifikasi pengingat jadwal keberangkatan dan trip Globly Travel',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      color: AppColors.primary, 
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

    // Hitung waktu berdasarkan jam hari ini
    final sekarang = DateTime.now();
    var jadwalAlarm = DateTime(
      sekarang.year,
      sekarang.month,
      sekarang.day,
      reminder.reminderTime.hour,
      reminder.reminderTime.minute,
    );

    // Jika jam yang dipilih sudah lewat dari jam sekarang, jadwalkan untuk besok hari
    if (jadwalAlarm.isBefore(sekarang)) {
      jadwalAlarm = jadwalAlarm.add(const Duration(days: 1));
    }

    // ✅ FIX: Menggunakan named parameters penuh sesuai standar versi 21+
    await _notificationsPlugin.zonedSchedule(
      id: reminder.id,
      title: "Waktunya Trip ke ${reminder.destination}! ✈️",
      body: reminder.notes,
      scheduledDate: tz.TZDateTime.from(jadwalAlarm, tz.local),
      notificationDetails: platformChannelSpecifics,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  // ✅ 3. Fungsi Membatalkan Alarm Tertentu jika User Menghapus Trip
  static Future<void> cancelReminder(int id) async {
    await _notificationsPlugin.cancel(id: id);
  }

  // ✅ 4. Bersihkan semua antrean notifikasi jika diperlukan
  static Future<void> clearAllReminders() async {
    await _notificationsPlugin.cancelAll();
  }
}