import 'package:flutter/material.dart';

// ✅ Nama class diubah dari FoodDetailScreen menjadi DestinationDetailScreen
class DestinationDetailScreen extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final Color bgColor;

  const DestinationDetailScreen({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),
      appBar: AppBar(
        title: Text(title),
        backgroundColor: const Color(0xFF0056D2), // ✅ Menggunakan warna primary Globly
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Gambar/Icon Besar
            Center(
              child: Container(
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  color: bgColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 80, color: const Color(0xFF0056D2)), // ✅ Warna icon diselaraskan
              ),
            ),
            const SizedBox(height: 24),
            
            // Judul
            Text(
              title,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            
            // Deskripsi Singkat
            Text(
              description,
              style: TextStyle(fontSize: 16, color: Colors.grey.shade700),
            ),
            const SizedBox(height: 24),
            
            const Divider(),
            const SizedBox(height: 14),
            
            // ✅ Mengubah konten dari makanan hewan menjadi tips kuliner travel
            const Text(
              "Tips Kuliner Traveler 🍽️",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              "1. Cari kedai lokal yang ramai dikunjungi warga lokal untuk rasa paling autentik.\n"
              "2. Pastikan untuk menanyakan tingkat kepedasan atau alergi sebelum memesan.\n"
              "3. Siapkan uang tunai kecil karena beberapa kedai tradisional belum menerima pembayaran digital.",
              style: TextStyle(fontSize: 14, color: Colors.grey.shade600, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}