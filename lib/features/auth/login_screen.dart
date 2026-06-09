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
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Stack(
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
            // 2. HEADER CUSTOM & FORM KONTEN (AMAN DARI AREA JAM)
            // ==========================================
            SafeArea(
              child: Column(
                children: [
                  // 🔙 HEADER CUSTOM: Panah Kembali (<) & Tulisan Login (Tanpa Banner Putih AppBar)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black87, size: 22),
                          onPressed: () => Get.back(),
                        ),
                        const Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(right: 48), // Mengimbangi lebar tombol back supaya teks pas di tengah
                            child: Text(
                              "Login",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Sisa space diisi oleh Kotakan Form Utama
                  Expanded(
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
                                "Welcome Back",
                                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                "Masuk untuk melanjutkan petualanganmu bersama Globly Travel",
                                textAlign: TextAlign.center,
                                style: TextStyle(color: Colors.grey, fontSize: 13),
                              ),
                              const SizedBox(height: 22),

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
                              const SizedBox(height: 14),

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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}