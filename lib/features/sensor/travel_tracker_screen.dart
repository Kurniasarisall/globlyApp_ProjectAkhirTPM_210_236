// lib/features/tracker/travel_tracker_screen.dart
// ignore_for_file: deprecated_member_use

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../../data/services/location_service.dart';
import '../../core/constants/colors.dart'; // 🍊 Menggunakan warna utama dari project-mu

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

  String travelStatus = "Santai / Istirahat ☕";
  String latitude = "-";
  String longitude = "-";
  bool loadingLocation = false;

  @override
  void initState() {
    super.initState();
    listenAccelerometerSteps();
    loadLocation();
  }

  // 🎯 Deteksi pola langkah kaki berbasis akselerometer perangkat
  void listenAccelerometerSteps() {
    accelSub = accelerometerEvents.listen((event) {
      // Menghitung magnitude total dari 3 axis (X, Y, Z)
      final magnitude = (event.x * event.x) + (event.y * event.y) + (event.z * event.z);
      
      if (!mounted) return;

      setState(() {
        // Deteksi langkah kaki sederhana berdasarkan threshold entakan gaya gravitasi dinamis
        if (magnitude > 12.5 && !isStepDetected) {
          stepCount++;
          isStepDetected = true; // Mengunci entakan agar tidak terhitung ganda
        } else if (magnitude < 10.5) {
          isStepDetected = false; // Reset kunci pengaman saat kondisi kembali stabil
        }

        // Klasifikasi status mobilitas traveler berdasarkan intensitas pergerakan
        if (magnitude < 11) {
          travelStatus = "Santai / Istirahat ☕";
        } else if (magnitude < 16) {
          travelStatus = "Sedang Berjalan kaki 🚶";
        } else {
          travelStatus = "Berlari / Kendaraan 🏃‍♂️";
        }
      });
    });
  }

  // 🚀 Memanfaatkan LocationService secara konsisten dan terpusat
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

  void resetSteps() {
    setState(() {
      stepCount = 0;
    });
  }

  @override
  void dispose() {
    accelSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = AppColors.primary; // 🍊 Menggunakan warna Jingga utama Globly
    
    // Target harian langkah kaki eksplorasi traveler (5000 langkah)
    final progress = (stepCount / 5000).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: const Color(0xfff5f7fb),
      appBar: AppBar(
        title: const Text(
          "Travel Tracker & Steps",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // ===== CARD PEDOMETER SENSOR (LANGKAH KAKI) =====
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 20),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.grey.shade100),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10),
                ],
              ),
              child: Column(
                children: [
                  Icon(Icons.directions_walk_rounded, size: 45, color: primaryColor),
                  const SizedBox(height: 10),
                  const Text(
                    "Langkah Kaki Hari Ini",
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.grey),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "$stepCount Langkah",
                    style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Status: $travelStatus",
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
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
                  TextButton.icon(
                    onPressed: resetSteps,
                    icon: const Icon(Icons.replay_rounded, color: Colors.redAccent, size: 18),
                    label: const Text("Reset Langkah", style: TextStyle(color: Colors.redAccent, fontSize: 13)),
                  )
                ],
              ),
            ),

            // ===== CARD KOORDINAT TRACKING =====
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.grey.shade100),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10),
                ],
              ),
              child: Column(
                children: [
                  const Icon(Icons.my_location_rounded, size: 40, color: Colors.teal),
                  const SizedBox(height: 10),
                  const Text(
                    "Titik Koordinat Wisata",
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 14),
                  if (loadingLocation)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: CircularProgressIndicator(color: primaryColor),
                    )
                  else ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Column(
                          children: [
                            const Text("Latitude", style: TextStyle(color: Colors.grey, fontSize: 12)),
                            const SizedBox(height: 4),
                            Text(latitude, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, fontFamily: 'Courier')),
                          ],
                        ),
                        Container(width: 1, height: 30, color: Colors.grey.shade200),
                        Column(
                          children: [
                            const Text("Longitude", style: TextStyle(color: Colors.grey, fontSize: 12)),
                            const SizedBox(height: 4),
                            Text(longitude, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, fontFamily: 'Courier')),
                          ],
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: OutlinedButton.icon(
                      onPressed: loadingLocation ? null : loadLocation,
                      icon: const Icon(Icons.refresh, size: 18),
                      label: const Text("Perbarui Lokasi GPS", style: TextStyle(fontWeight: FontWeight.bold)),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: primaryColor,
                        side: BorderSide(color: primaryColor.withOpacity(0.5)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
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