// lib/features/home/home_screen.dart
// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart'; // 🚀 Tambahkan GetX untuk navigasi reaktif yang praktis
import '../home/favorit_destinasion.dart'; 
import '../home/lihat_destinasi.dart'; // 🌏 Import screen Lihat Semua Destinasi yang kamu buat
import '../nearby/nearby_screen.dart';
import '../profile/profile_screen.dart';
import '../convert/currency_screen.dart'; 
import '../convert/time_screen.dart';
import '../ai_chat/chat_screen.dart';
import '../sensor/travel_tracker_screen.dart'; 
import '../home/destination_detail_screen.dart';    
import '../game/travel_game.dart';       
import '../../core/constants/colors.dart'; 

// 🌏 Import Model & Service API Baru
import '../../data/models/destination_model.dart';
import '../../data/services/destination_api_service.dart';

class HomeScreen extends StatefulWidget {
  final int initialIndex;

  const HomeScreen({super.key, this.initialIndex = 0});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late int index;
  late List<Widget> screens;

  @override
  void initState() {
    super.initState();
    index = widget.initialIndex;
    screens = [
      const SizedBox(), // Index 0: Dashboard utama
      const ChatScreen(), // Index 1
      const FavoriteScreen(), // ✅ Index 2: Sekarang diganti ke FavoritDestinasion dari folder home
      const TravelGameScreen(), // Index 3
      const ProfileScreen(), // Index 4
      const NearbyScreen(), // Index 5
      const CurrencyScreen(), // Index 6
      TimeScreen(), // Index 7
      const TravelTrackerScreen(), // Index 8
    ];
  }

  void goTo(int i) {
    setState(() {
      index = i;
    });
  }

  Widget buildDashboard() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ===== WELCOME CARD =====
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primary, AppColors.primary.withOpacity(0.8)], 
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Selamat Datang, Traveler! ✈️",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  "Jelajahi dunia dan kelola rencana liburanmu dengan mudah hari ini!",
                  style: TextStyle(color: Colors.white70), 
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // ===== MINI SUB MENU (TRAVEL TOOLKIT) =====
          const Text(
            "Travel Toolkit",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 85,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                miniSubMenu(Icons.location_on_outlined, "Nearby", () => goTo(5)),
                miniSubMenu(Icons.currency_exchange, "Kurs", () => goTo(6)),
                miniSubMenu(Icons.public, "Zona Waktu", () => goTo(7)),
                miniSubMenu(Icons.explore_outlined, "Kompas", () => goTo(8)),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // ===== 🔥 MENGGUNAKAN API REKOMENDASI DESTINASI GLOBAL =====
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Rekomendasi Liburan Global 🌍",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              // 🚀 Bungkus teks dengan GestureDetector untuk berpindah ke SeeAllTripsScreen
              GestureDetector(
                onTap: () => Get.to(() => const LihatDestinasiScreen()),
                child: Text(
                  "Lihat Semua",
                  style: TextStyle(
                    fontSize: 12, 
                    fontWeight: FontWeight.bold, 
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          
          FutureBuilder<List<DestinationModel>>(
            future: DestinationApiService.fetchRecommendations(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return SizedBox(
                  height: 170,
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                );
              } else if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
                return SizedBox(
                  height: 140,
                  child: const Center(
                    child: Text(
                      "Gagal memuat rekomendasi wisata.",
                      style: TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                  ),
                );
              }

              final recommendedList = snapshot.data!;

              return SizedBox(
                height: 175,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: recommendedList.length,
                  itemBuilder: (context, index) {
                    final destination = recommendedList[index];
                    return travelApiCard(destination);
                  },
                ),
              );
            },
          ),

          const SizedBox(height: 24),

          // ===== WORLD FOOD RECOMMENDATIONS =====
          const Text(
            "Rekomendasi Kuliner Global",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          ListView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              culinaryRecommendationCard("Sushi & Ramen", "Eksplorasi cita rasa autentik khas negeri sakura Jepang.", Colors.orange.shade50, Icons.restaurant),
              culinaryRecommendationCard("Croissant & Pastry", "Menikmati kelembutan roti panggang terbaik di sudut kota Paris.", Colors.amber.shade50, Icons.bakery_dining),
              culinaryRecommendationCard("Gelato Tradisional", "Kesegaran es krim legendaris buatan lokal dari Roma, Italia.", Colors.pink.shade50, Icons.icecream_outlined),
            ],
          ),
        ],
      ),
    );
  }

  Widget miniSubMenu(IconData icon, String title, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 85,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey.shade100),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 24, color: AppColors.primary), 
            const SizedBox(height: 6),
            Text(title, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget travelApiCard(DestinationModel destination) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DestinationDetailScreen(
              title: destination.name,
              description: "${destination.description}\n\nLokasi: ${destination.country}\nRating: ⭐ ${destination.rating}", 
              icon: Icons.explore,        
              bgColor: AppColors.primary.withOpacity(0.1),  
            ),
          ),
        );
      },
      child: Container(
        width: 140,
        margin: const EdgeInsets.only(right: 14, bottom: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            children: [
              Image.network(
                destination.imageUrl,
                height: double.infinity,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: Colors.grey.shade200,
                    child: const Icon(Icons.broken_image, color: Colors.grey),
                  );
                },
              ),
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        Colors.black.withOpacity(0.8),
                        Colors.black.withOpacity(0.1),
                        Colors.transparent
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.star_rounded, color: Colors.amber, size: 14),
                      const SizedBox(width: 2),
                      Text(
                        destination.rating.toString(),
                        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                      )
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: 10,
                left: 10,
                right: 10,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      destination.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      destination.country,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white70, fontSize: 10),
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget culinaryRecommendationCard(String title, String subtitle, Color bgColor, IconData icon) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DestinationDetailScreen(
              title: title,
              description: subtitle, 
              icon: icon,        
              bgColor: bgColor,  
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey.shade100),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: AppColors.primary, size: 24), 
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 4),
                  Text(subtitle, style: TextStyle(color: Colors.grey.shade600, fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey.shade400),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),
      body: SafeArea(
        child: Column(
          children: [
            // ===== HEADER =====
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Globly Explorer 🌍",
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.primary), 
                  ),
                  const SizedBox(height: 4),
                  Text(
                    index == 0 ? "Dashboard Petualangan" : "Asisten liburan digital interaktif",
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),

            // ===== CONTENT =====
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: index == 0 ? buildDashboard() : screens[index],
              ),
            ),
          ],
        ),
      ),

      // ===== FLOATING NAV =====
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: BottomNavigationBar(
            currentIndex: index > 4 ? 0 : index, 
            onTap: (i) => goTo(i),
            type: BottomNavigationBarType.fixed,
            selectedItemColor: AppColors.primary, 
            unselectedItemColor: Colors.grey.shade400,
            showUnselectedLabels: true,
            selectedFontSize: 11,
            unselectedFontSize: 11,
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.dashboard_customize_outlined), label: "Beranda"),
              BottomNavigationBarItem(icon: Icon(Icons.chat_bubble_outline), label: "AI Chat"),
              BottomNavigationBarItem(icon: Icon(Icons.favorite_outline_rounded), label: "Favorit"), // ✅ Diubah teks label & iconnya jadi Favorit
              BottomNavigationBarItem(icon: Icon(Icons.sports_esports_outlined), label: "Game"),
              BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: "Profil"),
            ],
          ),
        ),
      ),
    );
  }
}