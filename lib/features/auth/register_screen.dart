import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../data/database/db_helper.dart';
import '../../data/models/user_model.dart';
import '../../data/services/biometric_service.dart';
import '../../core/constants/colors.dart'; // 🍊 Import warna oranyemu
import '../../core/utils/helpers.dart';                 // 🍊 Import Helpers GetX bebas context
import '../../core/utils/notification_helper.dart';      // 🔔 Import Notification Helper baru
import '../../widgets/custom_button.dart';
import '../../widgets/input_field.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();

  bool isLoading = false;
  bool enableBiometric = false;

  Future<void> register() async {
    String nameText = name.text.trim();
    String emailText = email.text.trim();
    String passwordText = password.text.trim();

    if (nameText.isEmpty || emailText.isEmpty || passwordText.isEmpty) {
      Helpers.showMessage("⚠️ Mohon lengkapi semua data form!");
      return;
    }

    if (!GetUtils.isEmail(emailText)) {
      Helpers.showMessage("⚠️ Format alamat email tidak valid!");
      return;
    }

    if (passwordText.length < 6) {
      Helpers.showMessage("⚠️ Keamanan lemah! Password minimal harus 6 karakter.");
      return;
    }

    setState(() => isLoading = true);

    try {
      final exists = await DBHelper.instance.emailExists(emailText);

      if (exists) {
        setState(() => isLoading = false);
        Helpers.showMessage("❌ Email sudah terdaftar! Gunakan email lain atau langsung login.");
        return;
      }

      final id = await DBHelper.instance.insertUser(
        UserModel(
          name: nameText,
          email: emailText,
          password: passwordText,
          photo: '',
        ),
      );

      if (id <= 0) {
        setState(() => isLoading = false);
        Helpers.showMessage("❌ Gagal menyimpan data user baru.");
        return;
      }

      final authBox = Hive.box('authBox');
      await authBox.put('user_id', id);
      await authBox.put('user_name', nameText);
      await authBox.put('user_email', emailText);

      bool biometricEnabled = false;

      if (enableBiometric) {
        debugPrint('>>> [BIOMETRIC] Mulai proses pendaftaran biometric');
        await BiometricService.debugBiometric();

        final available = await BiometricService.isAvailable();
        debugPrint('>>> [BIOMETRIC] isAvailable: $available');

        if (!available) {
          Helpers.showMessage("Sidik jari tidak tersedia. Pastikan fingerprint sudah didaftarkan di HP.");
        } else {
          debugPrint('>>> [BIOMETRIC] Memanggil authenticate()...');

          final ok = await BiometricService.authenticate(
            reason: 'Daftarkan sidik jari Anda untuk login lebih mudah ke Globly Travel',
          );

          debugPrint('>>> [BIOMETRIC] authenticate() result: $ok');

          if (ok) {
            biometricEnabled = true;
          } else {
            Helpers.showMessage("Pendaftaran sidik jari dibatalkan");
          }
        }
      }

      await authBox.put('biometric_enabled', biometricEnabled);

      setState(() => isLoading = false);

      // 🛡️ JARING PENGAMAN: Mencegah Layar Kuning Akibat Kegagalan Notifikasi Native Android
      try {
        await NotificationHelper.tampilkanNotifikasiSederhana(
          judul: "Selamat Datang di Globly Travel! ✈️",
          isiPesan: "Halo $nameText, akunmu telah aktif. Yuk tentukan destinasi impianmu!",
        );
      } catch (notificationError) {
        // Hanya cetak log internal jika sistem notifikasi bermasalah, aplikasi tidak akan crash
        debugPrint('>>> [NOTIFICATION KIPAS] Gagal memicu popup notifikasi: $notificationError');
      }

      // 🔥 LANGSUNG DIARAHKAN LOGIN SECARA MULUS
      Helpers.showMessage(
        biometricEnabled
            ? "Akun berhasil dibuat dengan sidik jari aktif! 🎉"
            : "Akun anda sudah terdaftar! Silakan login. ✨",
      );

      Get.back(); // Otomatis kembali ke halaman LoginScreen sebelumnya
    } catch (e) {
      debugPrint('>>> [REGISTRATION EXCEPTION] Error: $e');
      setState(() => isLoading = false);
      Helpers.showMessage("Terjadi kesalahan: $e");
    }
  }

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true, 
      appBar: AppBar(
        title: const Text("Register", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: const Color.fromARGB(0, 0, 0, 0), 
        foregroundColor: Colors.black87,
      ),
      body: Stack(
        children: [
          // ==========================================
          // 1. BACKGROUND IMAGE UTUHAN
          // ==========================================
          Positioned.fill(
            child: Image.asset(
              'assets/images/welcomescreen.jpg',
              fit: BoxFit.cover,
            ),
          ),
          
          Positioned.fill(
            child: Container(
              color: Colors.white.withOpacity(0.15), 
            ),
          ),

          // ==========================================
          // 2. KONTEN UTAMA FORM REGISTRASI
          // ==========================================
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: Colors.white, 
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.15), 
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // 🍊 LOGO GLOBY BULAT
                      Container(
                        width: 65,
                        height: 65,
                        padding: const EdgeInsets.all(10),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 8,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(30),
                          child: Image.asset(
                            'assets/images/LogoGlobly.png',
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        "Buat akun baru",
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        "Daftar untuk mulai menjelajah bersama Globly Travel",
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey, fontSize: 13),
                      ),
                      const SizedBox(height: 22),
                      InputField(controller: name, hint: "Nama"),
                      const SizedBox(height: 14),
                      InputField(controller: email, hint: "Email"),
                      const SizedBox(height: 14),
                      InputField(
                        controller: password,
                        hint: "Password",
                        obscure: true,
                      ),
                      const SizedBox(height: 16),
                      
                      // BOX CENTANG BIOMETRIK
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF4F6FB),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: CheckboxListTile(
                          activeColor: AppColors.primary,
                          value: enableBiometric,
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                          title: const Text(
                            "Aktifkan login biometrik",
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                          ),
                          subtitle: const Text(
                            "Fingerprint akan dipakai saat login berikutnya",
                            style: TextStyle(fontSize: 12),
                          ),
                          onChanged: (value) {
                            setState(() => enableBiometric = value ?? false);
                          },
                        ),
                      ),
                      const SizedBox(height: 22),
                      
                      // TOMBOL DAFTAR
                      isLoading
                          ? CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary))
                          : SizedBox(
                              width: double.infinity,
                              child: CustomButton(
                                text: "Daftar",
                                onPressed: register,
                              ),
                            ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}