import 'package:flutter/material.dart'; 
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import '../data/services/biometric_service.dart';
import '../data/database/db_helper.dart'; // ✅ IMPORT INI: untuk fallback database
import '../core/utils/helpers.dart';        
import '../features/home/home_screen.dart'; 
import '../core/constants/colors.dart';       

class AuthController extends GetxController {
  var isBiometricSupported = false.obs;
  var isBiometricEnabledByUser = false.obs; 
  var isLoading = false.obs;

  late Box authBox;

  @override
  void onInit() {
    super.onInit();
    authBox = Hive.box('authBox');
    checkBiometricAvailability();
    loadUserPreferences();
  }

  Future<void> checkBiometricAvailability() async {
    isBiometricSupported.value = await BiometricService.isAvailable();
  }

  void loadUserPreferences() {
    isBiometricEnabledByUser.value = authBox.get('biometric_enabled', defaultValue: false);
  }

  Future<void> toggleBiometricSetting(bool value) async {
    bool authenticated = await BiometricService.authenticate(
      reason: 'Konfirmasi identitas Anda untuk mengubah setelan biometrik',
    );

    if (authenticated) {
      isBiometricEnabledByUser.value = value;
      await authBox.put('biometric_enabled', value);
      
      Get.rawSnackbar(
        titleText: const Text("Sukses", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
        messageText: Text(value ? "Login sidik jari berhasil diaktifkan! 🍊" : "Login sidik jari dinonaktifkan"),
        backgroundColor: AppColors.warm,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
    } else {
      isBiometricEnabledByUser.refresh(); 
    }
  }

  Future<void> loginLewatBiometrik() async {
    if (!isBiometricSupported.value) {
      Helpers.showMessage("Perangkat Anda tidak mendukung fitur ini.");
      return;
    }

    if (!isBiometricEnabledByUser.value) {
      Helpers.showMessage("Silakan aktifkan fitur sidik jari terlebih dahulu di menu Pengaturan / saat Register.");
      return;
    }

    bool sukses = await BiometricService.authenticate(
      reason: 'Pindai sidik jari Anda untuk masuk ke Globly Travel',
    );

    if (sukses) {
      var savedEmail = authBox.get('user_email', defaultValue: '');
      
      // 🛠️ FIX FALLBACK: Jika cache Hive hilang akibat flutter clean, cari data di SQLite
      if (savedEmail.isEmpty) {
        final users = await DBHelper.instance.getUsers(); // Ambil list user terdaftar
        if (users.isNotEmpty) {
          final firstUser = users.first;
          savedEmail = firstUser.email;
          await authBox.put('user_id', firstUser.id);
          await authBox.put('user_name', firstUser.name);
          await authBox.put('user_email', firstUser.email);
        }
      }

      if (savedEmail.isNotEmpty) {
        await authBox.put('isLoggedIn', true);
        Helpers.showMessage("Selamat datang kembali! 👋");
        Helpers.replace(const HomeScreen()); 
      } else {
        Helpers.showMessage("Akun tidak ditemukan. Silakan lakukan Register akun baru terlebih dahulu.");
      }
    } else {
      Helpers.showMessage("Otentikasi sidik jari dibatalkan.");
    }
  }
}