// lib/features/home/lihat_destinasi.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/constants/colors.dart';
import '../../controllers/favorite_controller.dart'; // 🧡 Import controller untuk fungsi simpan

class LihatDestinasiScreen extends StatelessWidget {
  const LihatDestinasiScreen({super.key});

  // Contoh data dummy destinasi yang bisa di-like
  final List<Map<String, dynamic>> allDestinations = const [
    {"id": 1, "name": "Raja Ampat", "country": "Indonesia", "image": "https://images.unsplash.com/photo-1516690561799-46d8f74f90f6?w=500"},
    {"id": 2, "name": "Kyoto Temple", "country": "Japan", "image": "https://images.unsplash.com/photo-1493976040374-85c8e12f0c0e?w=500"},
    {"id": 3, "name": "Eiffel Tower", "country": "France", "image": "https://images.unsplash.com/photo-1502602898657-3e91760cbb34?w=500"},
    {"id": 4, "name": "Colosseum", "country": "Italy", "image": "https://images.unsplash.com/photo-1552832230-c0197dd311b5?w=500"},
  ];

  @override
  Widget build(BuildContext context) {
    // 🧡 Hubungkan ke FavoriteController yang mengontrol SQLite database
    final FavoriteController favController = Get.put(FavoriteController());

    return Scaffold(
      appBar: AppBar(
        title: const Text("Semua Destinasi", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black),
          onPressed: () => Get.back(),
        ),
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.8,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        itemCount: allDestinations.length,
        itemBuilder: (context, index) {
          final item = allDestinations[index];
          return Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12, 
                  blurRadius: 6, 
                  offset: const Offset(0, 3),
                )
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                    child: Image.network(
                      item['image'], 
                      fit: BoxFit.cover, 
                      width: double.infinity,
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: Colors.grey.shade200,
                        child: const Icon(Icons.broken_image, color: Colors.grey),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    // 🛠️ FIX: Sudah diubah ke spaceBetween agar Layout Row kiri-kanan normal kembali
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item['name'], 
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              item['country'], 
                              style: const TextStyle(color: Colors.grey, fontSize: 12),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      // ❤️ TOMBOL FAVORIT/LIKE AKURAT
                      IconButton(
                        icon: const Icon(Icons.favorite_rounded, color: Colors.red),
                        onPressed: () {
                          // 🚀 Otomatis lempar data map destinasi ke SQLite lewat controller GetX
                          favController.tambahKeFavorit(item);
                        },
                      )
                    ],
                  ),
                )
              ],
            ),
          );
        },
      ),
    );
  }
}