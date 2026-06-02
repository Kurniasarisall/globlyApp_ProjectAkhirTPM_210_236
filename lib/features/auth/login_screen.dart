// ignore_for_file: use_build_context_synchronously, deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../data/database/db_helper.dart';
import '../../controllers/auth_controller.dart'; 
import '../../core/constants/colors.dart';       
import '../../core/utils/helpers.dart';                
import '../../widgets/input_field.dart';
import '../home/home_screen.dart';
import '../auth/register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController(); 
  final passwordController = TextEditingController();
  
  final AuthController authController = Get.put(AuthController());
  bool isLoading = false;

  // 🔐 Fungsi Login Utama
  Future<void> login() async {
    print("=== CIRI: TOMBOL LOGIN DITEKAN ===");
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      Helpers.showMessage("Wajib diisi! Masukkan email dan password kamu.");
      return;
    }

    if (!GetUtils.isEmail(email)) {
      Helpers.showMessage("Format email tidak valid!");
      return;
    }

    setState(() => isLoading = true);

    try {
      print("Mencoba login ke SQLite database...");
      final user = await DBHelper.instance.login(email, password);

      if (user == null) {
        setState(() => isLoading = false);
        Helpers.showMessage("Email atau password salah. Coba periksa kembali!");
        return;
      }

      print("Login sukses! Membuka Hive Box...");
      // 🛠️ Antisipasi jika Box belum terbuka secara global
      var authBox;
      if (!Hive.isBoxOpen('authBox')) {
        authBox = await Hive.openBox('authBox');
      } else {
        authBox = Hive.box('authBox');
      }

      await authBox.put('isLoggedIn', true);
      await authBox.put('user_id', user.id!);
      await authBox.put('user_name', user.name);
      await authBox.put('user_email', user.email);

      authController.loadUserPreferences();
      
      setState(() => isLoading = false);
      print("Mengarahkan ke HomeScreen...");
      Get.offAll(() => const HomeScreen());
      
    } catch (e) {
      setState(() => isLoading = false);
      print("❌ ERROR PADA PROSES LOGIN: $e");
      Helpers.showMessage("Terjadi gangguan sistem: $e");
    }
  }

  // 🧬 Fungsi Pemicu Biometrik
  Future<void> handleBiometricLogin() async {
    print("=== CIRI: TOMBOL BIOMETRIK DITEKAN ===");
    setState(() => isLoading = true);
    try {
      await authController.loginLewatBiometrik();
      
      var authBox;
      if (!Hive.isBoxOpen('authBox')) {
        authBox = await Hive.openBox('authBox');
      } else {
        authBox = Hive.box('authBox');
      }

      if (authBox.get('isLoggedIn', defaultValue: false) == true) {
        print("Biometrik Sukses, Masuk Beranda...");
        Get.offAll(() => const HomeScreen());
      } else {
        print("Biometrik gagal atau dibatalkan oleh user.");
      }
    } catch (e) {
      print("❌ ERROR BIOMETRIK: $e");
      Helpers.showMessage("Gagal verifikasi biometrik: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB), 
      body: SafeArea(
        // Menambahkan GestureDetector agar keyboard menutup otomatis saat menyentuh layar kosong
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 78,
                      height: 78,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1), 
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.explore_rounded, 
                        size: 40,
                        color: AppColors.primary, 
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      "Welcome Back",
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      "Masuk untuk melanjutkan petualanganmu",
                      style: TextStyle(color: Color(0xFF6B7280), fontSize: 14),
                    ),
                    const SizedBox(height: 28),

                    InputField(
                      controller: emailController,
                      hint: "Email",
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 14),

                    InputField(
                      controller: passwordController,
                      hint: "Password",
                      obscure: true,
                    ),
                    const SizedBox(height: 22),

                    // 🟦 TOMBOL LOGIN UTAMA
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: isLoading
                          ? Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary)))
                          : ElevatedButton(
                              onPressed: login,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary, 
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              child: const Text(
                                "Login",
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white),
                              ),
                            ),
                    ),
                    const SizedBox(height: 14),

                    // 🟨 TOMBOL BIOMETRIK
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: OutlinedButton.icon(
                        onPressed: handleBiometricLogin, 
                        icon: const Icon(Icons.fingerprint),
                        label: const Text("Login dengan Biometrik"),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary, 
                          side: BorderSide(color: AppColors.primary, width: 1.5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // 🟧 TOMBOL REGISTER
                    TextButton(
                      onPressed: () {
                        print("Tombol Register Ditekan! Berpindah Halaman...");
                        Get.to(() => const RegisterScreen());
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.primary, 
                      ),
                      child: const Text(
                        "Belum punya akun? Register",
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}