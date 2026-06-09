import 'package:flutter/material.dart';
import '../../core/constants/colors.dart'; // Membaca warna oren AppColors.primary
import '../../data/models/destination_model.dart'; // 🌟 IMPORT MODEL BARU

class DestinationDetailScreen extends StatelessWidget {
  // 🌟 SEKARANG MENERIMA OBJEK MODEL SECARA UTUH
  final DestinationModel destination;

  const DestinationDetailScreen({
    super.key,
    required this.destination,
  });

  // 🕒 Fungsi matematika pembedah UTC untuk deteksi selisih jam
  String hitungSelisihJam(String timeZoneString) {
    try {
      // Mengambil pola "+07:00" atau "-05:00" dari string UTC
      final RegExp regExp = RegExp(r'[+-]\d{2}:\d{2}');
      final match = regExp.firstMatch(timeZoneString);

      if (match != null) {
        String utcString = match.group(0)!; // cth: "+07:00"
        String tanda = utcString.substring(0, 1); // "+" atau "-"
        int jamTarget = int.parse(utcString.substring(1, 3)); // "07" -> 7

        int totalOffsetTarget = tanda == "+" ? jamTarget : -jamTarget;
        int offsetHpUser = DateTime.now().timeZoneOffset.inHours;
        int selisih = totalOffsetTarget - offsetHpUser;

        if (selisih == 0) {
          return "Waktunya sama persis dengan lokasi Anda saat ini.";
        } else if (selisih > 0) {
          return "Lokasi ini $selisih jam LEBIH CEPAT dari waktu Anda sekarang. ☀️";
        } else {
          return "Lokasi ini ${selisih.abs()} jam LEBIH LAMBAT dari waktu Anda sekarang. 🌙";
        }
      }
    } catch (_) {}
    return "Selisih waktu stabil/mengikuti zona utama (${destination.timeZone}).";
  }

  @override
  Widget build(BuildContext context) {
    String infoSelisihWaktu = hitungSelisihJam(destination.timeZone);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),
      appBar: AppBar(
        title: Text(destination.name, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: AppColors.primary,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🗺️ Header Dekoratif Menampilkan Bendera Negara dari API
            Container(
              width: double.infinity,
              height: 200,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(32),
                  bottomRight: Radius.circular(32),
                ),
                image: DecorationImage(
                  image: NetworkImage(destination.imageUrl),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nama Kota & Negara
                  Text(
                    destination.name,
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: AppColors.primary),
                  ),
                  Text(
                    destination.country,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 16),
                  
                  // Deskripsi Negara
                  Text(
                    destination.description,
                    style: TextStyle(fontSize: 14, height: 1.6, color: Colors.grey.shade800),
                  ),
                  
                  const SizedBox(height: 24),

                  // 🍲 KOTAK INFO MAKANAN KHAS (BARU)
                  Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade200),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 4)],
                    ),
                    child: Row(
                      children: [
                        const Text("🍲", style: TextStyle(fontSize: 28)),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Kuliner Khas Rekomendasi",
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black87),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                destination.culinary,
                                style: TextStyle(fontSize: 13, color: Colors.grey.shade700, fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // 💰 KOTAK INFO MATA UANG (BARU)
                  Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade200),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 4)],
                    ),
                    child: Row(
                      children: [
                        Text(
                          destination.currencySymbol.isNotEmpty ? destination.currencySymbol : "🪙", 
                          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.primary)
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Mata Uang Resmi",
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black87),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                destination.currencyName,
                                style: TextStyle(fontSize: 13, color: Colors.grey.shade700, fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // 🗺️ KOTAK INFO TIME ZONE (TEMA OREN)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.access_time_filled_rounded, color: AppColors.primary, size: 32),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Informasi Jetlag & Waktu (${destination.timeZone})",
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.primary),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                infoSelisihWaktu,
                                style: TextStyle(fontSize: 13, color: Colors.grey.shade800, fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                        ),
                      ],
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