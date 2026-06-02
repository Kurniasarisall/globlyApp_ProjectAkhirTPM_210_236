// lib/features/profile/profile_screen.dart
// ignore_for_file: deprecated_member_use

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:hive_flutter/hive_flutter.dart'; // 📦 Menggunakan Hive sesuai sistem autentikasi

import '../../data/database/db_helper.dart';
import '../../data/models/user_model.dart';
import '../../core/constants/colors.dart'; // 🍊 Menggunakan warna utama dari project-mu
import '../../core/utils/helpers.dart';     // 🍊 Menggunakan Helpers untuk notifikasi pesan
import '../auth/login_screen.dart';
import 'feedback_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  UserModel? user;
  bool loading = true;
  bool isSubmittingFeedback = false;

  // Controller untuk kolom kesan & saran cepat di halaman profil
  final feedbackController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  @override
  void dispose() {
    feedbackController.dispose();
    super.dispose();
  }

  // 🚀 Mengambil data email dari Hive Box yang didaftarkan saat login/register
  Future<void> loadProfile() async {
    final authBox = Hive.box('authBox');
    final email = authBox.get('user_email');

    if (email == null) {
      setState(() => loading = false);
      return;
    }

    final data = await DBHelper.instance.getUserByEmail(email);

    if (!mounted) return;

    setState(() {
      user = data;
      loading = false;
    });
  }

  Future<void> pickImage() async {
    if (user == null) return;

    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );

    if (picked == null) return;

    await DBHelper.instance.updateUserPhoto(user!.id!, picked.path);
    await loadProfile();
  }

  // 🚀 Mengosongkan data box Hive saat user keluar sistem
  Future<void> logout() async {
    final authBox = Hive.box('authBox');
    await authBox.clear();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  // 💬 Fungsi simulasi pengiriman feedback instan
  Future<void> sendQuickFeedback() async {
    if (feedbackController.text.trim().isEmpty) {
      Helpers.showMessage("Silakan isi kesan atau saran terlebih dahulu");
      return;
    }

    setState(() => isSubmittingFeedback = true);
    
    // Simulasi pengiriman data ke server/lokal database selama 1.2 detik
    await Future.delayed(const Duration(milliseconds: 1200));

    setState(() {
      isSubmittingFeedback = false;
      feedbackController.clear();
    });

    Helpers.showMessage("Terima kasih! Kesan & saran Anda berhasil dikirim 🎉");
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = AppColors.primary; // 🍊 Tema Jingga Globly Travel

    if (loading) {
      return Scaffold(
        body: Center(child: CircularProgressIndicator(color: primaryColor)),
      );
    }

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text("Data profil tidak tersedia")),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),
      appBar: AppBar(
        title: const Text(
          "Akun Traveler",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // ===== HEADER PROFILE (GLOBLY GRADIENT ORANGE) =====
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 26),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    primaryColor,
                    primaryColor.withOpacity(0.85),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: primaryColor.withOpacity(0.2),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: pickImage,
                    child: Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        CircleAvatar(
                          radius: 50,
                          backgroundColor: Colors.white,
                          backgroundImage: user!.photo != null && user!.photo!.isNotEmpty
                              ? FileImage(File(user!.photo!))
                              : null,
                          child: user!.photo == null || user!.photo!.isEmpty
                              ? Icon(
                                  Icons.card_travel_rounded,
                                  size: 45,
                                  color: primaryColor,
                                )
                              : null,
                        ),
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.camera_alt,
                            size: 16,
                            color: primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    user!.name,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user!.email,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.85),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // ===== 💬 KOLOM KESAN & SARAN INSTAN =====
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.02),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.rate_review_rounded, color: primaryColor, size: 20),
                      const SizedBox(width: 8),
                      const Text(
                        "Kirim Kesan & Saran Cepat",
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: feedbackController,
                    maxLines: 3,
                    style: const TextStyle(fontSize: 14),
                    decoration: InputDecoration(
                      hintText: "Tulis impresi atau feedback perbaikan aplikasi di sini...",
                      hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
                      filled: true,
                      fillColor: const Color(0xFFF4F6FB),
                      contentPadding: const EdgeInsets.all(12),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade200),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: primaryColor, width: 1.2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 40,
                    child: ElevatedButton(
                      onPressed: isSubmittingFeedback ? null : sendQuickFeedback,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        elevation: 0,
                      ),
                      child: isSubmittingFeedback
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                            )
                          : const Text(
                              "Kirim Masukan",
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                            ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // ===== MENU PILIHAN GLOBLY =====
            buildMenuCard(
              icon: Icons.badge_outlined,
              title: "Ganti Foto Profil",
              color: primaryColor,
              onTap: pickImage,
            ),

            buildMenuCard(
              icon: Icons.auto_awesome_rounded,
              title: "Lihat Kesan & Saran Kuliah (TPM)",
              color: Colors.amber.shade800,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const FeedbackScreen()),
                );
              },
            ),

            buildMenuCard(
              icon: Icons.logout_rounded,
              title: "Keluar Aplikasi",
              color: Colors.redAccent,
              onTap: logout,
            ),
          ],
        ),
      ),
    );
  }

  Widget buildMenuCard({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? color,
  }) {
    final activeColor = color ?? AppColors.primary;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: activeColor.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: activeColor, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Icon(Icons.arrow_forward_ios, size: 12, color: Colors.grey.shade400),
              ],
            ),
          ),
        ),
      ),
    );
  }
}