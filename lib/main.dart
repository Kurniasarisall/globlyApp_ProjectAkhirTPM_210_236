// ignore_for_file: unused_import

import 'package:flutter/material.dart';
import 'package:get/get.dart'; // 🛠️ WAJIB IMPORT INI AGAR GETMATERIALAPP BISA DIGUNAKAN
import 'package:hive_flutter/hive_flutter.dart'; 

import 'data/database/db_helper.dart';
import 'features/auth/login_screen.dart';
import 'features/home/home_screen.dart'; 
import 'core/constants/colors.dart'; // 🍊 Import berkas warna utama project-mu

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Inisialisasi Hive untuk Flutter
  await Hive.initFlutter();
  
  // 2. Buka Box khusus untuk menyimpan sesi/status login
  await Hive.openBox('authBox');

  runApp(const GloblyTravelApp()); 
}

class GloblyTravelApp extends StatelessWidget {
  const GloblyTravelApp({super.key});

  @override
  Widget build(BuildContext context) {
    // 3. Ambil data status login dari Hive Box
    final authBox = Hive.box('authBox');
    final bool isLoggedIn = authBox.get('isLoggedIn', defaultValue: false);

    // 🛠️ FIX UTAMA: Ubah MaterialApp menjadi GetMaterialApp
    return GetMaterialApp( 
      debugShowCheckedModeBanner: false,
      title: 'Globly Travel Explorer', 
      
      // 🎨 KONFIGURASI TEMA: Diubah agar sinkron dengan warna Jingga Globly Travel
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF4F6FB), 
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary, // 🍊 Menggunakan warna primer jingga dari core constants
          primary: AppColors.primary,
        ),
        // Mengatur agar semua AppBar bawaan Flutter otomatis mengikuti warna latar belakang aplikasi
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
      ),

      // 🔐 KONTROL NAVIGASI AWAL (Sesi Login)
      home: isLoggedIn ? const HomeScreen() : const LoginScreen(), 
    );
  }
}