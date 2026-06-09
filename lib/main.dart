// ignore_for_file: unused_import

import 'package:flutter/material.dart';
import 'package:get/get.dart'; 
import 'package:hive_flutter/hive_flutter.dart'; 

import 'data/database/db_helper.dart';
import 'features/auth/login_screen.dart';
import 'features/auth/welcome_screen.dart';
import 'features/home/home_screen.dart'; 
import 'core/constants/colors.dart'; 

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Inisialisasi Hive untuk Flutter
  await Hive.initFlutter();
  
  // 2. Buka Box khusus untuk menyimpan sesi/status login
  final authBox = await Hive.openBox('authBox');

  // 🔥 TAMBAHKAN BARIS INI UNTUK TESTING RE-LOGIN:
  // Ini akan menghapus sesi lama agar aplikasi kembali ke WelcomeScreen saat di-run ulang
  await authBox.put('isLoggedIn', false); 

  runApp(const globly_app()); 
}

class globly_app extends StatelessWidget {
  const globly_app({super.key});

  // 🕵️‍♂️ Helper untuk mengecek apakah user sudah login sebelumnya
  bool _checkLoginStatus() {
    final authBox = Hive.box('authBox');
    // Membaca key 'isLoggedIn', jika tidak ada (null), maka default-nya false
    return authBox.get('isLoggedIn', defaultValue: false);
  }

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp( 
      debugShowCheckedModeBanner: false,
      title: 'Globly Travel', 
      
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF4F6FB), 
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary, 
          primary: AppColors.primary,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
      ),
      
      // Gerbang otomatis berdasarkan status sesi Hive
      home: _checkLoginStatus() ? const HomeScreen() : const WelcomeScreen(), 
    );
  }
}