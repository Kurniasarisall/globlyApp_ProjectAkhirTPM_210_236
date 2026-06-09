// lib/features/favorite/favorite_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../home/home_screen.dart';
import '../home/destination_detail_screen.dart';
import '../../core/constants/colors.dart';

class FavoriteScreen extends StatelessWidget {
  const FavoriteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // 🧡 Mengambil instansi FavoriteController terpusat yang ada di HomeScreen
    final FavoriteController favController = Get.find<FavoriteController>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          "My Favorites", 
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        backgroundColor: AppColors.primary, // Menggunakan warna utama oranye khas Globly
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false, // Menghilangkan tombol back karena ini menu utama bottom navbar
      ),
      body: Stack(
        children: [
          // ─── 🖼️ BACKGROUND IMAGE DARI WELCOME SCREEN ───
          Positioned.fill(
            child: Image.asset(
              'assets/images/welcomescreen.jpg',
              fit: BoxFit.cover,
            ),
          ),

          // ─── 🎴 LAPISAN TRANSPARAN PUTIH BERSIH (TIDAK KUNING/CREAM) ───
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.white.withOpacity(0.85), // Putih transparan di atas
                    Colors.white.withOpacity(0.92), // Semakin putih bersih di bawah
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),

          // ─── ISI HALAMAN UTAMA ───
          Obx(() {
            // 📥 KONDISI 1: JIKA USER BELUM MENAMBAHKAN APA-APA (KOSONG)
            if (favController.favoriteDestinations.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.border),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.02),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            )
                          ],
                        ),
                        child: Icon(
                          Icons.favorite_border_rounded, 
                          size: 64, 
                          color: Colors.grey.shade400,
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        "Your Favorite List is Empty", 
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Explore destinations on the home screen and press the ❤️ icon to save your dream vacation!", 
                        style: TextStyle(color: Colors.grey.shade700, fontSize: 13, fontWeight: FontWeight.w500),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              );
            }

            // 🛍️ KONDISI 2: JIKA SUDAH PERNAH MENAMBAHKAN (ADA DATA)
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: favController.favoriteDestinations.length,
              itemBuilder: (context, index) {
                final dest = favController.favoriteDestinations[index];
                
                return GestureDetector(
                  onTap: () {
                    // 🔥 SEKARANG LANGSUNG MENGIRIM DATA OBJECT UTUH KE DETAIL SCREEN
                    Get.to(() => DestinationDetailScreen(
                      destination: dest,
                    ));
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: AppColors.surface, // Menggunakan warna surface dari project
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.03),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        )
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(10.0),
                      child: Row(
                        children: [
                          // Gambar Mini Destinasi + Fallback Safe handling
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              dest.imageUrl, 
                              width: 65, 
                              height: 65, 
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => Container(
                                width: 65,
                                height: 65,
                                color: Colors.grey.shade100,
                                child: const Icon(Icons.broken_image, color: Colors.grey),
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          
                          // Informasi Destinasi
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  dest.name, 
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.textDark),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Icon(Icons.location_on_outlined, size: 12, color: Colors.grey.shade500),
                                    const SizedBox(width: 2),
                                    Expanded(
                                      child: Text(
                                        dest.country, 
                                        style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          
                          // Rating badge kecil
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.amber.shade50,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.star_rounded, color: Colors.amber, size: 14),
                                const SizedBox(width: 2),
                                Text(
                                  dest.rating.toString(), 
                                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.orange),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 4),

                          // Tombol Hapus / Unlike dari List Favorit
                          IconButton(
                            icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 22),
                            onPressed: () => favController.toggleFavorite(dest),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          }),
        ],
      ),
    );
  }
}