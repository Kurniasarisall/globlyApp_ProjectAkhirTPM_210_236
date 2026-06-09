// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/constants/colors.dart';
import '../../data/models/destination_model.dart';
import '../../data/services/destination_api_service.dart';
import '../home/home_screen.dart'; 
import '../home/destination_detail_screen.dart';

class LihatDestinasiScreen extends StatefulWidget {
  const LihatDestinasiScreen({super.key});

  @override
  State<LihatDestinasiScreen> createState() => _LihatDestinasiScreenState();
}

class _LihatDestinasiScreenState extends State<LihatDestinasiScreen> {
  // 🛡️ PERBAIKAN EMAS: Cek apakah FavoriteController sudah terdaftar, jika belum maka diput otomatis
  late final FavoriteController favController;
  
  List<DestinationModel> allDestinations = [];
  List<DestinationModel> filteredDestinations = []; 
  bool isLoading = true;

  final TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Inisialisasi controller dengan aman tanpa crash putIfAbsent
    if (Get.isRegistered<FavoriteController>()) {
      favController = Get.find<FavoriteController>();
    } else {
      favController = Get.put(FavoriteController());
    }
    loadAllDestinations();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // 🌍 Mengambil seluruh data destinasi dengan perlindungan Mode Offline
  void loadAllDestinations() async {
    try {
      debugPrint("🔄 Globly System (See All): Menarik data dari API...");
      var data = await DestinationApiService.fetchRecommendations();
      
      if (!mounted) return;

      // 🛡️ PERBAIKAN KEDUA: Menghapus perbandingan null yang tidak perlu
      if (data.isNotEmpty) {
        setState(() {
          allDestinations = data;
          filteredDestinations = data; 
          isLoading = false;
        });
        debugPrint("✅ Globly System (See All): Sukses memuat ${data.length} negara!");
      } else {
        debugPrint("⚠️ Globly System (See All): API Kosong. Mengaktifkan Mode Offline...");
        _useFallbackData();
      }
    } catch (e) {
      debugPrint("❌ Globly System (See All) Error: $e. Mengaktifkan Mode Offline...");
      if (!mounted) return;
      _useFallbackData();
    }
  }

  // 🛡️ DATA CADANGAN (FALLBACK)
  void _useFallbackData() {
    List<DestinationModel> fallback = [
      DestinationModel(
        id: "IDN", name: "Jakarta", country: "Indonesia", 
        imageUrl: "https://flagcdn.com/w640/id.png", 
        rating: 4.9, currencyName: "Indonesian Rupiah", currencySymbol: "Rp", 
        timeZone: "UTC+07:00", culinary: "Nasi Goreng & Rendang 🍛",
        description: "Welcome to Jakarta! Discover historical landmarks and amazing traditional cultures."
      ),
      DestinationModel(
        id: "JPN", name: "Tokyo", country: "Japan", 
        imageUrl: "https://flagcdn.com/w640/jp.png", 
        rating: 4.8, currencyName: "Japanese Yen", currencySymbol: "¥", 
        timeZone: "UTC+09:00", culinary: "Sushi & Ramen 🍣",
        description: "Welcome to Tokyo! Explore the beautiful cross-over between ultra-modern lifestyle and heritage temples."
      ),
      DestinationModel(
        id: "ITA", name: "Rome", country: "Italy", 
        imageUrl: "https://flagcdn.com/w640/it.png", 
        rating: 4.7, currencyName: "Euro", currencySymbol: "€", 
        timeZone: "UTC+01:00", culinary: "Pizza & Gelato 🍕",
        description: "Welcome to Rome! Home of history, beautiful architectures, and great culinary spots."
      ),
      DestinationModel(
        id: "FRA", name: "Paris", country: "France", 
        imageUrl: "https://flagcdn.com/w640/fr.png", 
        rating: 4.6, currencyName: "Euro", currencySymbol: "€", 
        timeZone: "UTC+01:00", culinary: "Croissant & Ratatouille 🥐",
        description: "Welcome to Paris! Discover the romantic atmosphere, art museums, and fashion capitals."
      ),
    ];

    setState(() {
      allDestinations = fallback;
      filteredDestinations = fallback; 
      isLoading = false;
    });
  }

  void filterSearch(String query) {
    List<DestinationModel> results = [];
    if (query.isEmpty) {
      results = allDestinations; 
    } else {
      results = allDestinations.where((destination) {
        return destination.name.toLowerCase().contains(query.toLowerCase()) || 
               destination.country.toLowerCase().contains(query.toLowerCase());
      }).toList();
    }

    setState(() {
      filteredDestinations = results;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),
      appBar: AppBar(
        title: const Text("All Destinations", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black, size: 20),
          onPressed: () => Get.back(),
        ),
      ),
      body: Column(
        children: [
          // ===== 🔍 BOKS PENCARIAN =====
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
            child: TextField(
              controller: searchController,
              onChanged: (value) => filterSearch(value), 
              decoration: InputDecoration(
                hintText: "Search destinations or countries...",
                hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                prefixIcon: Icon(Icons.search_rounded, color: AppColors.primary, size: 22),
                suffixIcon: searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded, color: Colors.grey, size: 20),
                        onPressed: () {
                          searchController.clear(); 
                          filterSearch(''); 
                        },
                      )
                    : null,
                filled: true,
                fillColor: const Color(0xFFF4F6FB),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // ===== AREA DAFTAR GRID DESTINASI =====
          Expanded(
            child: isLoading
                ? Center(child: CircularProgressIndicator(color: AppColors.primary))
                : filteredDestinations.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.search_off_rounded, size: 50, color: Colors.grey.shade400),
                            const SizedBox(height: 10),
                            Text(
                              "No destinations match your search.",
                              style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                            ),
                          ],
                        ),
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.all(16),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.78,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                        ),
                        itemCount: filteredDestinations.length,
                        itemBuilder: (context, index) {
                          final destination = filteredDestinations[index];
                          return GestureDetector(
                            onTap: () {
                              Get.to(() => DestinationDetailScreen(
                                destination: destination,
                              ));
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.04), 
                                    blurRadius: 6, 
                                    offset: const Offset(0, 2),
                                  )
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // ===== GAMBAR DESTINASI =====
                                  Expanded(
                                    child: ClipRRect(
                                      borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                                      child: Stack(
                                        children: [
                                          Image.network(
                                            destination.imageUrl, 
                                            fit: BoxFit.cover, 
                                            width: double.infinity,
                                            height: double.infinity,
                                            errorBuilder: (context, error, stackTrace) => Container(
                                              color: Colors.grey.shade200,
                                              child: Center(
                                                child: Icon(Icons.flag_outlined, color: AppColors.primary, size: 30),
                                              ),
                                            ),
                                          ),
                                          Positioned(
                                            top: 8, right: 8,
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                              decoration: BoxDecoration(color: Colors.black.withOpacity(0.6), borderRadius: BorderRadius.circular(8)),
                                              child: Row(
                                                children: [
                                                  const Icon(Icons.star_rounded, color: Colors.amber, size: 14),
                                                  const SizedBox(width: 2),
                                                  Text(
                                                    destination.rating.toStringAsFixed(1), 
                                                    style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                                                  )
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  // ===== INFORMASI TEKS DAN TOMBOL LIKE =====
                                  Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                destination.name, 
                                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                destination.country, 
                                                style: const TextStyle(color: Colors.grey, fontSize: 11),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        // ❤️ ICON LIKE REAKTIF
                                        Obx(() {
                                          bool isFav = favController.isFavorite(destination);
                                          return GestureDetector(
                                            onTap: () => favController.toggleFavorite(destination),
                                            child: CircleAvatar(
                                              radius: 15,
                                              backgroundColor: Colors.grey.shade100,
                                              child: Icon(
                                                isFav ? Icons.favorite : Icons.favorite_border,
                                                color: isFav ? Colors.red : Colors.grey,
                                                size: 16,
                                              ),
                                            ),
                                          );
                                        }),
                                      ],
                                    ),
                                  )
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}