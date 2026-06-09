// lib/features/feedback/feedback_screen.dart
// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../../core/constants/colors.dart'; // 🍊 Menggunakan warna utama dari project-mu

class FeedbackScreen extends StatelessWidget {
  const FeedbackScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final primaryColor = AppColors.primary;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          "Kesan & Saran Kuliah",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          // ─── BACKGROUND STYLE SEPERTI WELCOME SCREEN & PROFILE ───
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.background,
                  Color(0xFFFFF3E0), // Sentuhan jingga pastel hangat khas Globly
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),

          // ─── ISI HALAMAN UTAMA ───
          SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ===== HEADER ATAS =====
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Kesan & Pesan TPM 💬",
                        style: TextStyle(
                          fontSize: 22, 
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "Berikut adalah kesan, pesan, dan harapan dari kami selama mengikuti mata kuliah Teknologi Pemrograman Mobile.",
                        style: TextStyle(color: Colors.grey.shade700, height: 1.4, fontSize: 13.5),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // =======================================================
                // 🍊 SECTION 1: KESAN KULIAH (SALASA & BILLA)
                // =======================================================
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Icons.rate_review_outlined, color: primaryColor, size: 20),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      "Kesan Kuliah",
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Kesan - Salasa
                buildFeedbackCard(
                  author: "Salasa",
                  nim: "123230236", // 🆔 NIM Salasa
                  avatarColor: Colors.teal.shade400,
                  content: "Kesan saya terhadap mata kuliah TPM sangat positif. Dosen yang mengajar sangat kompeten dan selalu memberikan penjelasan yang jelas. Materi yang diajarkan juga sangat relevan dengan kebutuhan industri saat ini, terutama dalam pengembangan aplikasi mobile menggunakan Flutter. Terima kasih banyak untuk pengalaman belajar yang luar biasa ini! Terimakasih banyak Pak Bagus!",
                ),

                // Kesan - Billa
                buildFeedbackCard(
                  author: "Billa",
                  nim: "123230210", // 🆔 NIM Billa
                  avatarColor: Colors.pink.shade400,
                  content: "Belajar di mata kuliah TPM ini bener-bener seru dan menantang banget! Saya merasa mendapatkan banyak sekali ilmu baru yang *hands-on* dan bisa langsung diaplikasikan ke dalam project nyata. Atmosfer kelas yang interaktif bikin saya termotivasi buat terus mengeksplorasi pembuatan aplikasi mobile yang solutif.",
                ),

                const SizedBox(height: 16),

                // =======================================================
                // 🍊 SECTION 2: PESAN & HARAPAN (SALASA & BILLA)
                // =======================================================
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.amber.shade800.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Icons.auto_awesome_outlined, color: Colors.amber.shade800, size: 20),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      "Pesan & Harapan",
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Pesan - Salasa
                buildFeedbackCard(
                  author: "Salasa",
                  nim: "123230236", // 🆔 NIM Salasa
                  avatarColor: Colors.teal.shade400,
                  content: "Semoga mata kuliah TPM terus berkembang dan tetap mempertahankan kurikulum yang adaptif dengan industri. Di masa depan, mungkin bisa ditambahkan lebih banyak studi kasus nyata atau bedah arsitektur kode agar pemahaman mahasiswa semakin matang. Sukses selalu untuk Lab dan dosen pengampu!",
                ),

                // Pesan - Billa
                buildFeedbackCard(
                  author: "Billa",
                  nim: "123230210", // 🆔 NIM Billa
                  avatarColor: Colors.pink.shade400,
                  content: "Harapan saya ke depannya, mata kuliah ini bisa mulai mengenalkan sedikit integrasi teknologi masa kini seperti AI-assisted development atau dasar Machine Learning di perangkat mobile. Semoga kuantitas mini-project kelompok tetap dipertahankan karena sangat melatih kerja tim kami.",
                ),
                
                const SizedBox(height: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── WIDGET COMPONENT UNTUK KARTU REVIEW MAHASISWA ───
  Widget buildFeedbackCard({
    required String author,
    required String nim,
    required Color avatarColor,
    required String content,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.015),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Identitas Mahasiswa di dalam kartu (Nama & NIM)
          Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: avatarColor.withOpacity(0.15),
                child: Text(
                  author[0],
                  style: TextStyle(color: avatarColor, fontWeight: FontWeight.bold, fontSize: 12),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                author,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13.5,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(width: 6),
              // Label abu-abu kecil yang sekarang menampilkan NIM dinamis
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: Colors.grey.shade200, width: 0.5),
                ),
                child: Text(
                  nim,
                  style: TextStyle(
                    fontSize: 10, 
                    color: Colors.grey.shade700, 
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                  ),
                ),
              )
            ],
          ),
          const SizedBox(height: 10),
          
          // Isi Teks Kesan / Pesan
          Text(
            content.trim(),
            style: TextStyle(
              height: 1.5,
              color: Colors.grey.shade800,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}