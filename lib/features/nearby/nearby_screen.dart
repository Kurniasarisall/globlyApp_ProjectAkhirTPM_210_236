// ignore_for_file: deprecated_member_use

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:get/get.dart'; 

import '../../data/services/location_service.dart';
import '../../core/constants/colors.dart'; 
import '../../core/utils/helpers.dart';   
import '../home/home_screen.dart'; // 🏠 Memastikan HomeScreen ter-import dengan benar

class NearbyScreen extends StatefulWidget {
  const NearbyScreen({super.key});

  @override
  State<NearbyScreen> createState() => _NearbyScreenState();
}

class _NearbyScreenState extends State<NearbyScreen> {
  final search = TextEditingController();
  String locationText = "Mendeteksi posisi Anda...";
  bool isLoading = false;
  
  double latitude = -6.175392;
  double longitude = 106.827153;
  bool isLocationLoaded = false;

  @override
  void initState() {
    super.initState();
    fetchCurrentLocation();
  }

  Future<void> fetchCurrentLocation() async {
    setState(() => isLoading = true);
    final position = await LocationService.getCurrentLocation();
    setState(() => isLoading = false);

    if (position != null) {
      setState(() {
        latitude = position.latitude;
        longitude = position.longitude;
        locationText = "$latitude, $longitude";
        isLocationLoaded = true;
      });
    } else {
      setState(() {
        locationText = "Gagal mendapatkan GPS. Menggunakan lokasi default.";
      });
    }
  }

  Future<void> openNearby() async {
    setState(() => isLoading = true);
    final position = await LocationService.getCurrentLocation();
    setState(() => isLoading = false);

    final query = search.text.trim().isEmpty ? "tourist attraction" : search.text.trim();
    
    if (position != null) {
      latitude = position.latitude;
      longitude = position.longitude;
      setState(() {
        locationText = "$latitude, $longitude";
        isLocationLoaded = true;
      });
    }

    String googleMapsUrl = "";
    if (Platform.isAndroid) {
      googleMapsUrl = "geo:$latitude,$longitude?q=${Uri.encodeComponent(query)}";
    } else {
      googleMapsUrl = "http://maps.apple.com/?q=${Uri.encodeComponent(query)}&sll=$latitude,$longitude";
    }

    final Uri mapUri = Uri.parse(googleMapsUrl);

    try {
      await launchUrl(mapUri, mode: LaunchMode.externalApplication);
    } catch (e) {
      final Uri webFallbackUri = Uri.parse(
        "https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(query)}&center=$latitude,$longitude"
      );
      if (await canLaunchUrl(webFallbackUri)) {
        await launchUrl(webFallbackUri, mode: LaunchMode.externalApplication);
      } else {
        Helpers.showMessage("Tidak dapat membuka Google Maps di perangkat ini.");
      }
    }
  }

  void quickSearch(String text) {
    search.text = text;
    openNearby();
  }

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = AppColors.primary;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),
      body: Stack(
        children: [
          // 1. 🖼️ BACKGROUND ASSETS SAMAR-SAMAR
          Positioned.fill(
            child: Opacity(
              opacity: 0.08, 
              child: Image.asset(
                'assets/images/welcomescreen.jpg',
                fit: BoxFit.cover,
              ),
            ),
          ),

          // 2. KONTEN UTAMA APLIKASI
          SafeArea(
            child: Column(
              children: [
                // ====== 🔙 APP BAR CUSTOM (PILIHAN NAVIGASI TOTAL SAKTI) ======
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    children: [
                      GestureDetector(
                        // 🛠️ LOGIKA BARU: Jika rute pop gagal, hancurkan stack saat ini dan paksa lompat ke HomeScreen
                        onTap: () {
                          if (Navigator.canPop(context)) {
                            Navigator.pop(context);
                          } else {
                            // Cara GetX paling bersih untuk menutup layar saat ini dan menggantinya ke Home
                            Get.offAll(() => const HomeScreen());
                          }
                        }, 
                        child: Container(
                          // Area padding sengaja diperbesar 16px agar responsivitas sentuhan jari meningkat tajam
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          color: Colors.transparent, 
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.arrow_back_ios_new_rounded, color: primaryColor, size: 18),
                              const SizedBox(width: 8),
                              Text(
                                "Nearby",
                                style: TextStyle(
                                  color: primaryColor,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Expanded(child: SizedBox()),
                      if (isLoading)
                        SizedBox(
                          width: 16, height: 16,
                          child: CircularProgressIndicator(color: primaryColor, strokeWidth: 2),
                        ),
                    ],
                  ),
                ),

                // ====== ISI LAYANAN (SCROLLABLE) ======
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 5),
                        Text(
                          "Eksplor Sekitar Lokasi",
                          style: TextStyle(
                            fontSize: 24, 
                            fontWeight: FontWeight.bold, 
                            color: Colors.grey.shade900
                          ),
                        ),
                        Text(
                          "Cari destinasi penunjang liburanmu secara real-time.",
                          style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                        ),
                        
                        const SizedBox(height: 20),

                        // ====== 🗺️ MINI LIVE MAPS PREVIEW ======
                        Container(
                          width: double.infinity,
                          height: 180,
                          clipBehavior: Clip.antiAlias, 
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.04),
                                blurRadius: 10, offset: const Offset(0, 4),
                              )
                            ],
                          ),
                          child: Stack(
                            children: [
                              Positioned.fill(
                                child: Container(
                                  color: Colors.blue.shade50,
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.map_rounded, size: 40, color: primaryColor.withOpacity(0.6)),
                                      const SizedBox(height: 8),
                                      const Text(
                                        "Radar Maps Terkoneksi",
                                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87),
                                      ),
                                      Text(
                                        "Koordinat: $latitude, $longitude",
                                        style: const TextStyle(fontSize: 11, color: Colors.grey),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: 10, right: 10,
                                child: FloatingActionButton.small(
                                  onPressed: fetchCurrentLocation,
                                  backgroundColor: Colors.white,
                                  foregroundColor: primaryColor,
                                  child: const Icon(Icons.gps_fixed_rounded, size: 18),
                                ),
                              )
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        // ====== PANEL INPUT PENCARIAN ======
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.95), 
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.03),
                                blurRadius: 12, offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Kata Kunci Pencarian",
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                              const SizedBox(height: 8),
                              TextField(
                                controller: search,
                                decoration: InputDecoration(
                                  hintText: "Contoh: Restoran, Hotel, ATM, Pantai...",
                                  hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
                                  prefixIcon: Icon(Icons.search, color: primaryColor),
                                  filled: true,
                                  fillColor: Colors.grey.shade50,
                                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: BorderSide(color: Colors.grey.shade200),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: BorderSide(color: primaryColor, width: 1.5),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                width: double.infinity,
                                height: 48,
                                child: ElevatedButton.icon(
                                  onPressed: isLoading ? null : openNearby,
                                  icon: const Icon(Icons.near_me_rounded, color: Colors.white, size: 18),
                                  label: Text(
                                    isLoading ? "Menghubungkan Peta..." : "Buka Peta Terdekat",
                                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: primaryColor,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    elevation: 0,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        // ====== KATEGORI PENCARIAN CEPAT ======
                        Text(
                          "Pencarian Cepat Traveler",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: Colors.grey.shade800,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            buildChip("Tempat Wisata", Icons.attractions_rounded, "tourist attraction", Colors.orange),
                            buildChip("Hotel & Penginapan", Icons.hotel_rounded, "hotel", Colors.teal),
                            buildChip("Restoran / Kuliner", Icons.restaurant_rounded, "restaurant", Colors.red),
                            buildChip("Rental Mobil", Icons.directions_car_rounded, "car rental", Colors.indigo),
                            buildChip("Stasiun / Bandara", Icons.train_rounded, "transit station", Colors.purple),
                            buildChip("ATM / Bank", Icons.local_atm_rounded, "atm", Colors.green),
                          ],
                        ),
                        
                        const SizedBox(height: 25),
                        
                        Center(
                          child: Text(
                            "Status GPS: $locationText",
                            style: TextStyle(fontSize: 11, color: Colors.grey.shade500, fontFamily: 'Courier'),
                            textAlign: TextAlign.center, 
                          ),
                        )
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildChip(String label, IconData icon, String query, Color accentColor) {
    return GestureDetector(
      onTap: () => quickSearch(query),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey.shade100),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.01),
              blurRadius: 4, offset: const Offset(0, 2),
            )
          ]
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: accentColor),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.black87),
            ),
          ],
        ),
      ),
    );
  }
}