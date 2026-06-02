// lib/features/feedback/feedback_screen.dart
// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../../core/constants/colors.dart'; // 🍊 Menggunakan warna utama dari project-mu

class FeedbackScreen extends StatelessWidget {
  const FeedbackScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // 🍊 Konsistensi menggunakan warna oranye utama Globly Travel milikmu
    final primaryColor = AppColors.primary;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),
      appBar: AppBar(
        title: const Text(
          "Kesan & Saran",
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ===== HEADER =====
            const Text(
              "Kesan & Pesan TPM 💬",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 6),

            Text(
              "Berikut adalah kesan dan pesan selama mengikuti mata kuliah Teknologi Pemrograman Mobile.",
              style: TextStyle(color: Colors.grey.shade600, height: 1.3),
            ),

            const SizedBox(height: 24),

            // ===== KESAN =====
            buildSectionCard(
              title: "Kesan Kuliah",
              icon: Icons.rate_review_outlined,
              content: """
Kesan saya terhadap mata kuliah TPM sangat positif. Dosen yang mengajar sangat kompeten dan selalu memberikan penjelasan yang jelas. Materi yang diajarkan juga sangat relevan dengan kebutuhan industri saat ini, terutama dalam pengembangan aplikasi mobile. Saya merasa mendapatkan banyak ilmu baru yang dapat langsung saya aplikasikan dalam proyek-proyek saya. Merasa tertantang untuk terus belajar dan mengembangkan kemampuan saya di bidang teknologi. Terima kasih banyak untuk pengalaman belajar yang luar biasa ini! Terimakasih banyak Pak Bagus!
""",
              color: primaryColor, // 🍊 Diubah ke Oranye Globly
            ),

            const SizedBox(height: 20),

            // ===== PESAN =====
            buildSectionCard(
              title: "Pesan & Harapan",
              icon: Icons.auto_awesome_outlined,
              content: """
Semoga mata kuliah TPM terus berkembang dan tetap relevan dengan perkembangan teknologi. Saya berharap di masa depan, materi yang diajarkan bisa lebih banyak lagi mencakup teknologi-teknologi terbaru seperti AI, machine learning, atau blockchain. Selain itu, mungkin bisa ditambahkan lebih banyak studi kasus atau proyek praktis yang dapat membantu mahasiswa untuk lebih memahami konsep-konsep yang diajarkan. Terimakasih banyak Pak Bagus!""",
              color: Colors.amber.shade800, // 🍊 Disesuaikan agar serasi dengan gradasi warna oranye/kuning hangat
            ),
          ],
        ),
      ),
    );
  }

  Widget buildSectionCard({
    required String title,
    required IconData icon,
    required String content,
    required Color color,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade100),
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
          // TITLE
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // CONTENT
          Text(
            content.trim(),
            style: TextStyle(
              height: 1.6,
              color: Colors.grey.shade700,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}