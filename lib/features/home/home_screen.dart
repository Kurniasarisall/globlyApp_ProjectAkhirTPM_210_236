// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart'; 
import '../favorit/favorit_destinasion.dart'; 
import '../home/see_all_destination.dart'; 
import '../nearby/nearby_screen.dart';
import '../profile/profile_screen.dart';
import '../convert/time_screen.dart';
import '../ai_chat/chat_screen.dart';
import '../sensor/travel_tracker_screen.dart'; 
import '../home/destination_detail_screen.dart';    
import '../game/travel_game.dart';       
import '../../core/constants/colors.dart'; 
import '../../data/models/destination_model.dart';
import '../convert/finances_page.dart';

class FavoriteController extends GetxController {
  var favoriteDestinations = <DestinationModel>[].obs;

  void toggleFavorite(DestinationModel destination) {
    if (favoriteDestinations.any((element) => element.name == destination.name)) {
      favoriteDestinations.removeWhere((element) => element.name == destination.name);
      Get.snackbar("Removed", "${destination.name} removed from favorites.",
          snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.black87, colorText: Colors.white);
    } else {
      favoriteDestinations.add(destination);
      Get.snackbar("Added", "${destination.name} added to favorites! ❤️",
          snackPosition: SnackPosition.BOTTOM, backgroundColor: AppColors.primary, colorText: Colors.white);
    }
  }

  bool isFavorite(DestinationModel destination) {
    return favoriteDestinations.any((element) => element.name == destination.name);
  }
}

class HomeScreen extends StatefulWidget {
  final int initialIndex;
  const HomeScreen({super.key, this.initialIndex = 0});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late int index;
  late List<Widget> screens;
  
  final FavoriteController favController = Get.put(FavoriteController());
  List<DestinationModel> allDestinations = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    index = widget.initialIndex;
    
    screens = [
      const SizedBox(), // Placeholder untuk index 0 (Dashboard)
      const ChatScreen(), 
      const FavoriteScreen(), 
      const TravelGameScreen(), 
      const ProfileScreen(), 
      const NearbyScreen(), 
      FinancesPage(), 
      TimeScreen(),   
      const TravelTrackerScreen(), 
    ];
    loadDestinations();
  }

  void loadDestinations() {
    setState(() {
      isLoading = true;
    });

    List<DestinationModel> mockData = [
      DestinationModel(
        id: "IDN",
        name: "Jakarta",
        country: "Indonesia",
        imageUrl: "https://flagcdn.com/w640/id.png",
        rating: 4.9,
        currencyName: "Indonesian Rupiah",
        currencySymbol: "Rp",
        timeZone: "UTC+07:00",
        culinary: "Nasi Goreng & Rendang 🍛",
        description: "Welcome to Indonesia! Explore the rich heritage."
      ),
      DestinationModel(
        id: "JPN",
        name: "Tokyo",
        country: "Japan",
        imageUrl: "https://flagcdn.com/w640/jp.png",
        rating: 4.8,
        currencyName: "Japanese Yen",
        currencySymbol: "¥",
        timeZone: "UTC+09:00",
        culinary: "Sushi & Ramen 🍣",
        description: "Welcome to Japan! Experience the perfect blend of tradition."
      ),
      DestinationModel(
        id: "FRA",
        name: "Paris",
        country: "France",
        imageUrl: "https://flagcdn.com/w640/fr.png",
        rating: 4.7,
        currencyName: "Euro",
        currencySymbol: "€",
        timeZone: "UTC+01:00",
        culinary: "Croissant & Baguette 🥖",
        description: "Welcome to France! Home of art and fashion."
      ),
    ];

    setState(() {
      allDestinations = mockData;
      isLoading = false;
    });
  }

  void goTo(int i) {
    setState(() {
      index = i;
    });
  }

  // 🕵️‍♂️ Helper untuk menentukan sub-judul header secara dinamis sesuai index halaman yang aktif
  String _getHeaderSubtitle() {
    switch (index) {
      case 0:
        return "Adventure Dashboard";
      case 1:
        return "Interactive AI Assistant";
      case 2:
        return "Your Favorite Destinations";
      case 3:
        return "Travel Gaming Arena";
      case 4:
        return "User Profile Settings";
      case 5:
        return "LBS - Nearby Discoveries";
      case 6:
        return "Finances & Currency Converter";
      case 7:
        return "World Time & Flight Schedule";
      case 8:
        return "Sensor - Step & Travel Tracker";
      default:
        return "Globly Digital Companion";
    }
  }

  Widget buildDashboard() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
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
                colors: [AppColors.primary, AppColors.primary.withValues(alpha: 0.8)], 
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Welcome, Traveler! ✈️",
                  style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 6),
                Text(
                  "Explore the world and manage your dream vacation easily today!",
                  style: TextStyle(color: Colors.white70), 
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // ===== TRAVEL TOOLKIT =====
          const Text(
            "Travel Toolkit",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 90,
            child: ListView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              children: [
                miniSubMenu(Icons.location_on_outlined, "Nearby", () => goTo(5)),
                miniSubMenu(Icons.account_balance_wallet_outlined, "Finances", () => goTo(6)),
                miniSubMenu(Icons.flight_takeoff_outlined, "Time & Flight", () => goTo(7)),
                miniSubMenu(Icons.directions_walk_rounded, "Step Tracker", () => goTo(8)),
              ],
            ),
          ),

          const SizedBox(height: 28),

          // ===== RECOMMENDATIONS SECTION =====
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Recommendations",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              GestureDetector(
                onTap: () => Get.to(() => const LihatDestinasiScreen()),
                child: Text(
                  "See All",
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          
          isLoading
              ? SizedBox(
                  height: 200,
                  child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
                )
              : ListView.builder(
                  shrinkWrap: true, 
                  physics: const NeverScrollableScrollPhysics(), 
                  itemCount: allDestinations.length,
                  itemBuilder: (context, idx) {
                    return travelApiCard(allDestinations[idx]);
                  },
                ),
        ],
      ),
    );
  }

  Widget miniSubMenu(IconData icon, String title, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 95, 
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 4, offset: const Offset(0, 2))],
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 26, color: AppColors.primary), 
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                title, 
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black87), 
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget travelApiCard(DestinationModel destination) {
    return GestureDetector(
      onTap: () => Get.to(() => DestinationDetailScreen(destination: destination)),
      child: Container(
        width: double.infinity, 
        height: 160,            
        margin: const EdgeInsets.only(bottom: 16), 
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 6, offset: const Offset(0, 3))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            children: [
              Image.network(
                destination.imageUrl,
                height: double.infinity, width: double.infinity, fit: BoxFit.cover,
                errorBuilder: (c, e, s) => Container(
                  color: Colors.grey.shade200, 
                  child: Center(child: Icon(Icons.flag_outlined, color: AppColors.primary, size: 40)),
                ),
              ),
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter, end: Alignment.topCenter,
                      colors: [Colors.black.withValues(alpha: 0.85), Colors.black.withValues(alpha: 0.2), Colors.transparent],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 12, left: 12,
                child: Obx(() {
                  bool isFav = favController.isFavorite(destination);
                  return GestureDetector(
                    onTap: () => favController.toggleFavorite(destination),
                    child: CircleAvatar(
                      radius: 16,
                      backgroundColor: Colors.white.withValues(alpha: 0.9),
                      child: Icon(isFav ? Icons.favorite : Icons.favorite_border, color: isFav ? Colors.red : Colors.grey, size: 18),
                    ),
                  );
                }),
              ),
              Positioned(
                top: 12, right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.6), borderRadius: BorderRadius.circular(8)),
                  child: Row(
                    children: [
                      const Icon(Icons.star_rounded, color: Colors.amber, size: 16),
                      const SizedBox(width: 3),
                      Text(destination.rating.toStringAsFixed(1), style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold))
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: 12, left: 16, right: 16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(destination.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 2),
                    Text(destination.country, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/welcomescreen.jpg', 
              fit: BoxFit.cover,
              errorBuilder: (c, e, s) => Container(color: const Color.fromARGB(255, 244, 246, 251)), 
            ),
          ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withValues(alpha: 0.9),
                    const Color(0xFFF4F6FB).withValues(alpha: 0.90),
                    const Color(0xFFF4F6FB),
                  ],
                ),
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
                  color: Colors.white.withValues(alpha: 0.8), 
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start, 
                    children: [
                      Image.asset(
                        'assets/images/LogoGlobly.png',
                        width: 42, height: 42, fit: BoxFit.contain,
                        errorBuilder: (c, e, s) => Icon(Icons.explore, size: 42, color: AppColors.primary),
                      ),
                      const SizedBox(width: 12), 
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Globly", style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.primary)),
                            const SizedBox(height: 2),
                            Text(
                              _getHeaderSubtitle(), // 👈 FIX: Memanggil subtitle dinamis agar teks berubah saat menu diklik
                              style: TextStyle(color: Colors.grey.shade800, fontSize: 12, fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: index == 0 ? buildDashboard() : screens[index],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),

      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: BottomNavigationBar(
            currentIndex: index > 4 ? 0 : index, 
            onTap: (i) {
              goTo(i);
            },
            type: BottomNavigationBarType.fixed,
            selectedItemColor: AppColors.primary, 
            unselectedItemColor: Colors.grey.shade400,
            showUnselectedLabels: true,
            selectedFontSize: 11,
            unselectedFontSize: 11,
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.dashboard_customize_outlined), label: "Home"),
              BottomNavigationBarItem(icon: Icon(Icons.chat_bubble_outline), label: "AI Chat"),
              BottomNavigationBarItem(icon: Icon(Icons.favorite_outline_rounded), label: "Favorites"), 
              BottomNavigationBarItem(icon: Icon(Icons.sports_esports_outlined), label: "Game"),
              BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: "Profile"),
            ],
          ),
        ),
      ),
    );
  }
}