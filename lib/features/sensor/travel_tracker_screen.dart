// lib/features/tracker/travel_tracker_screen.dart
// ignore_for_file: deprecated_member_use

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart'; // 💾 TAMBAHAN: Import SharedPreferences

import '../../data/services/location_service.dart';
import '../../core/constants/colors.dart'; 
import '../../core/utils/helpers.dart';   
import '../home/home_screen.dart';

class TravelTrackerScreen extends StatefulWidget {
  const TravelTrackerScreen({super.key});

  @override
  State<TravelTrackerScreen> createState() => _TravelTrackerScreenState();
}

class _TravelTrackerScreenState extends State<TravelTrackerScreen> {
  StreamSubscription? accelSub;

  // 🚶 Variabel Pedometer / Langkah Kaki
  int stepCount = 0;
  bool isStepDetected = false;

  // 📳 Variabel Deteksi Goncangan (Shake)
  bool isShaking = false;
  DateTime? lastShakeTime;
  
  // Variabel bantuan untuk mendeteksi perubahan akselerasi mendadak (Delta)
  double lastX = 0.0;
  double lastY = 0.0;
  double lastZ = 0.0;

  String travelStatus = "Santai / Istirahat ☕";
  String latitude = "-";
  String longitude = "-";
  bool loadingLocation = false;
  bool isSaving = false;

  // 📄 TAMBAHAN: Variabel List untuk menampung riwayat data yang tersimpan di memori HP
  List<String> savedHistoryList = [];

  @override
  void initState() {
    super.initState();
    loadSavedSteps(); // 💾 TAMBAHAN: Muat data langkah yang tersimpan sebelumnya saat layar dibuka
    loadSavedHistory(); // 💾 TAMBAHAN: Muat daftar riwayat di bawah saat layar dibuka
    listenCombinedSensors();
    loadLocation();
  }

  // 💾 TAMBAHAN: Fungsi untuk mengambil data langkah kaki yang tersimpan di memori HP
  Future<void> loadSavedSteps() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      stepCount = prefs.getInt('saved_step_count') ?? 0;
    });
  }

  // 💾 TAMBAHAN: Fungsi untuk memuat list riwayat dari SharedPreferences
  Future<void> loadSavedHistory() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      savedHistoryList = prefs.getStringList('saved_history_list') ?? [];
    });
  }

  // 🎯 GABUNGAN DETEKSI: Langkah Kaki + Goncangan HP (Satu Stream)
  void listenCombinedSensors() {
    accelSub = accelerometerEvents.listen((AccelerometerEvent event) {
      if (!mounted) return;

      // ====================================================
      // A. LOGIKA HITUNG DELTA SENSOR (BERSIH DARI GRAVITASI)
      // ====================================================
      double deltaX = (event.x - lastX).abs();
      double deltaY = (event.y - lastY).abs();
      double deltaZ = (event.z - lastZ).abs();

      // Total kekuatan hentakan/goncangan saat ini
      double shakeIntensity = deltaX + deltaY + deltaZ;

      // Update data koordinat terakhir
      lastX = event.x;
      lastY = event.y;
      lastZ = event.z;

      // ====================================================
      // B. LOGIKA DETEKSI GONCANGAN (SHAKE TO REFRESH GPS)
      // ====================================================
      if (deltaX > 13.0 || deltaY > 13.0 || deltaZ > 13.0) {
        final now = DateTime.now();
        
        if (lastShakeTime == null || now.difference(lastShakeTime!) > const Duration(seconds: 2)) {
          lastShakeTime = now;
          
          setState(() {
            isShaking = true;
          });

          onDeviceShaked();

          Future.delayed(const Duration(milliseconds: 1500), () {
            if (mounted) {
              setState(() => isShaking = false);
            }
          });
        }
      }

      // ====================================================
      // C. LOGIKA PEDOMETER & STATUS MOBILITAS REAL-TIME
      // ====================================================
      setState(() {
        if (shakeIntensity > 2.5 && !isStepDetected) {
          stepCount++;
          isStepDetected = true; 
        } else if (shakeIntensity < 1.5) {
          isStepDetected = false; 
        }

        if (shakeIntensity < 2.5) {
          travelStatus = "Santai / Istirahat ☕";
        } else if (shakeIntensity < 6.5) {
          travelStatus = "Sedang Berjalan kaki 🚶";
        } else if (shakeIntensity < 12.0) {
          travelStatus = "Berjalan Cepat / Jogging 🏃‍♂️";
        } else {
          travelStatus = "Berlari Cepat ⚡";
        }
      });
    });
  }

  void onDeviceShaked() {
    Helpers.showMessage("Goncangan terdeteksi! Memperbarui koordinat lokasi...");
    loadLocation();
  }

  Future<void> loadLocation() async {
    setState(() => loadingLocation = true);

    final position = await LocationService.getCurrentLocation();

    if (!mounted) return;

    if (position != null) {
      setState(() {
        latitude = position.latitude.toStringAsFixed(5);
        longitude = position.longitude.toStringAsFixed(5);
        loadingLocation = false;
      });
    } else {
      setState(() => loadingLocation = false);
    }
  }

  // 💾 PERUBAHAN NYATA: Menyimpan Progres Langkah Kaki & Riwayat List ke Memori Lokal HP
  Future<void> saveTrackingData() async {
    setState(() => isSaving = true);
    
    try {
      final prefs = await SharedPreferences.getInstance();
      // Menyimpan nilai stepCount saat ini ke local storage HP
      await prefs.setInt('saved_step_count', stepCount);
      
      // 📝 TAMBAHAN: Buat format string tanggal + jumlah langkah untuk dimasukkan ke list riwayat bawah
      final now = DateTime.now();
      final timeString = "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}";
      final dateString = "${now.day}/${now.month}/${now.year} $timeString";
      final historyEntry = "$dateString | $stepCount Langkah | Lat: $latitude, Lon: $longitude";

      // Tambahkan item baru ke posisi paling atas list riwayat
      savedHistoryList.insert(0, historyEntry);
      await prefs.setStringList('saved_history_list', savedHistoryList);
      
      setState(() {}); // Segarkan UI agar list di bawah langsung update

      Helpers.showMessage("Data eksplorasi hari ini berhasil disimpan!");
    } catch (e) {
      Helpers.showMessage("Gagal menyimpan data: $e");
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  // 💾 PERUBAHAN NYATA: Menghapus data langkah & daftar list riwayat saat tombol Reset ditekan
  Future<void> resetSteps() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('saved_step_count'); // Hapus data di HP
    await prefs.remove('saved_history_list'); // 📝 TAMBAHAN: Hapus data list riwayat di HP

    setState(() {
      stepCount = 0;
      travelStatus = "Santai / Istirahat ☕";
      savedHistoryList.clear(); // Kosongkan list riwayat yang tampil di UI
    });
    Helpers.showMessage("Data progres berhasil di-reset!");
  }

  @override
  void dispose() {
    accelSub?.cancel(); 
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = AppColors.primary;
    final progress = (stepCount / 5000).clamp(0.0, 1.0);
    final double distanceKm = (stepCount * 0.75) / 1000;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),
      body: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: 0.08, 
              child: Image.asset(
                'assets/images/welcomescreen.jpg',
                fit: BoxFit.cover,
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          if (Navigator.canPop(context)) {
                            Navigator.pop(context);
                          } else {
                            Get.offAll(() => const HomeScreen());
                          }
                        }, 
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          color: Colors.transparent, 
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.arrow_back_ios_new_rounded, color: primaryColor, size: 18),
                              const SizedBox(width: 8),
                              Text(
                                "Tracker",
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
                      if (loadingLocation || isSaving)
                        SizedBox(
                          width: 16, height: 16,
                          child: CircularProgressIndicator(color: primaryColor, strokeWidth: 2),
                        ),
                    ],
                  ),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 5),
                        Text(
                          "Travel Tracker & Steps",
                          style: TextStyle(
                            fontSize: 24, 
                            fontWeight: FontWeight.bold, 
                            color: Colors.grey.shade900
                          ),
                        ),
                        Text(
                          "Pantau langkah kaki dan jarak eksplorasimu secara berkala.",
                          style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                        ),
                        
                        const SizedBox(height: 20),

                        AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: isShaking ? Colors.orange.shade100 : Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isShaking ? Colors.orange : Colors.blue.shade200,
                              width: 1.5
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                isShaking ? Icons.vibration_rounded : Icons.phone_android_rounded,
                                color: isShaking ? Colors.orange.shade800 : Colors.blue.shade800,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      isShaking ? "HP Sedang Digoncang! 📳" : "Sensor Goncangan Aktif",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                        color: isShaking ? Colors.orange.shade900 : Colors.blue.shade900,
                                      ),
                                    ),
                                    Text(
                                      "Goyangkan HP untuk memperbarui koordinat GPS otomatis.",
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: isShaking ? Colors.orange.shade700 : Colors.blue.shade700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),

                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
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
                          child: Column(
                            children: [
                              Icon(Icons.directions_walk_rounded, size: 48, color: primaryColor),
                              const SizedBox(height: 10),
                              const Text(
                                "Langkah Kaki Hari Ini",
                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.grey),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "$stepCount Langkah",
                                style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.black87),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                "Status: $travelStatus",
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.teal),
                              ),
                              const SizedBox(height: 16),
                              
                              LinearProgressIndicator(
                                value: progress,
                                minHeight: 10,
                                backgroundColor: primaryColor.withOpacity(0.1),
                                color: primaryColor,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "Target Eksplorasi: ${(progress * 100).toStringAsFixed(0)}%",
                                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                                  ),
                                  Text(
                                    "$stepCount / 5000",
                                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                                  ),
                                ],
                              ),
                              const Divider(height: 24),
                              
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                children: [
                                  Column(
                                    children: [
                                      const Text("Estimasi Jarak", style: TextStyle(color: Colors.grey, fontSize: 12)),
                                      const SizedBox(height: 4),
                                      Text(
                                        "${distanceKm.toStringAsFixed(2)} Km", 
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)
                                      ),
                                    ],
                                  ),
                                  Container(width: 1, height: 30, color: Colors.grey.shade200),
                                  Column(
                                    children: [
                                      const Text("Kalori Terbakar", style: TextStyle(color: Colors.grey, fontSize: 12)),
                                      const SizedBox(height: 4),
                                      Text(
                                        "${(stepCount * 0.04).toStringAsFixed(1)} Kcal", 
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        Container(
                          width: double.infinity,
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
                              Row(
                                children: [
                                  const Icon(Icons.my_location_rounded, size: 20, color: Colors.teal),
                                  const SizedBox(width: 8),
                                  const Text(
                                    "Titik Koordinat Wisata",
                                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                  ),
                                  const Spacer(),
                                  IconButton(
                                    icon: const Icon(Icons.refresh_rounded, size: 20, color: Colors.grey),
                                    onPressed: loadingLocation ? null : loadLocation,
                                  )
                                ],
                              ),
                              const SizedBox(height: 4),
                              if (loadingLocation)
                                const Center(
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(vertical: 10),
                                    child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.5)),
                                  ),
                                )
                              else
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text("Latitude: $latitude", style: const TextStyle(fontFamily: 'Courier', fontSize: 13, color: Colors.black87)),
                                    Text("Longitude: $longitude", style: const TextStyle(fontFamily: 'Courier', fontSize: 13, color: Colors.black87)),
                                  ],
                                ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: SizedBox(
                                height: 48,
                                child: ElevatedButton.icon(
                                  onPressed: isSaving ? null : saveTrackingData,
                                  icon: const Icon(Icons.bookmark_add_rounded, color: Colors.white, size: 18),
                                  label: Text(
                                    isSaving ? "Menyimpan..." : "Simpan Progres",
                                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: primaryColor,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                    elevation: 0,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 1,
                              child: SizedBox(
                                height: 48,
                                child: OutlinedButton.icon(
                                  onPressed: resetSteps,
                                  icon: const Icon(Icons.replay_rounded, size: 16, color: Colors.redAccent),
                                  label: const Text("Reset", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.redAccent)),
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(color: Colors.redAccent),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),

                        // 📄 TAMBAHAN BARU: Menampilkan list riwayat di bawah tombol
                        const SizedBox(height: 30),
                        Text(
                          "Riwayat Eksplorasi Tersimpan",
                          style: TextStyle(
                            fontSize: 16, 
                            fontWeight: FontWeight.bold, 
                            color: Colors.grey.shade800
                          ),
                        ),
                        const SizedBox(height: 10),
                        
                        if (savedHistoryList.isEmpty)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Center(
                              child: Text(
                                "Belum ada riwayat progres yang disimpan.",
                                style: TextStyle(color: Colors.grey, fontSize: 13),
                              ),
                            ),
                          )
                        else
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: savedHistoryList.length,
                            itemBuilder: (context, index) {
                              final currentHistory = savedHistoryList[index];
                              // Split data string history untuk UI yang lebih rapi
                              final parts = currentHistory.split(' | ');
                              final datetime = parts.isNotEmpty ? parts[0] : '';
                              final steps = parts.length > 1 ? parts[1] : '';
                              final coords = parts.length > 2 ? parts[2] : '';

                              return Card(
                                elevation: 0,
                                color: Colors.white,
                                margin: const EdgeInsets.only(bottom: 10),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: primaryColor.withOpacity(0.1),
                                    child: Icon(Icons.history_toggle_off_rounded, color: primaryColor),
                                  ),
                                  title: Text(
                                    steps,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const SizedBox(height: 2),
                                      Text(coords, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                                      Text(datetime, style: const TextStyle(fontSize: 11, color: Colors.teal, fontWeight: FontWeight.w600)),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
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
}