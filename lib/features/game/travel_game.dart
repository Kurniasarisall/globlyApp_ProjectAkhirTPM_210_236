// ignore_for_file: deprecated_member_use

import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

class TravelGameScreen extends StatefulWidget {
  const TravelGameScreen({super.key});

  @override
  State<TravelGameScreen> createState() => _TravelGameScreenState();
}

class _TravelGameScreenState extends State<TravelGameScreen> {
  // --- STATE SELEKSI BAGASI (SUB-KONSEP GLOBAL) ---
  String? selectedGear; // 'suitcase' atau 'backpack'
  String gearEmoji = "";

  // --- STATE GAMEPLAY ---
  bool isPlaying = false;
  int score = 0;
  int highScore = 0;
  double playerX = 0.0; // Posisi koper (-1.0 paling kiri, 1.0 paling kanan)
  
  // Posisi Souvenir/Item yang jatuh
  double itemX = 0.0;
  double itemY = -1.0; // -1.0 atas langit, 1.0 bawah tanah
  String currentItemEmoji = "📸";
  
  Timer? gameTimer;
  final Random random = Random();

  void selectGear(String gear) {
    setState(() {
      selectedGear = gear;
      gearEmoji = gear == 'suitcase' ? "🧳" : "🎒";
    });
  }

  void startGame() {
    setState(() {
      isPlaying = true;
      score = 0;
      playerX = 0.0;
      resetItem();
    });

    // Game loop berjalan konstan tiap 30ms
    gameTimer = Timer.periodic(const Duration(milliseconds: 30), (timer) {
      setState(() {
        itemY += 0.06; // Kecepatan jatuhnya suvenir travel
      });

      // Deteksi tabrakan presisi dengan koper di bawah layar
      if (itemY >= 0.85) {
        if ((itemX - playerX).abs() < 0.28) {
          setState(() {
            score += 10;
            if (score > highScore) highScore = score;
          });
          resetItem();
        } 
        else if (itemY >= 1.1) {
          gameOver();
        }
      }
    });
  }

  void resetItem() {
    itemY = -1.0; 
    itemX = (random.nextDouble() * 1.6) - 0.8; // Posisi X acak acak di dalam border arena
    
    // List item bernuansa petualangan keliling dunia / Globly Souvenirs
    List<String> travelItems = ["📸", "🛂", "🕶️", "🗺️", "🗽", "🗼", "🍕", "🌴"];
    currentItemEmoji = travelItems[random.nextInt(travelItems.length)];
  }

  void moveLeft() {
    if (!isPlaying) return;
    setState(() {
      if (playerX > -0.85) playerX -= 0.20;
    });
  }

  void moveRight() {
    if (!isPlaying) return;
    setState(() {
      if (playerX < 0.85) playerX += 0.20;
    });
  }

  void gameOver() {
    gameTimer?.cancel();
    setState(() {
      isPlaying = false;
    });
    
    // Dialog game over disesuaikan dengan tema kehilangan perlengkapan
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text("Yahh, Ketinggalan! ✈️", style: TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.center),
        content: Text(
          "Barang bawaan kamu jatuh dan gagal masuk ke bagasi!\n\nSkor Souvenir: $score Poin",
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 15),
        ),
        actions: [
          Center(
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0056D2),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              ),
              child: const Text("Transit & Main Lagi", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          )
        ],
      ),
    );
  }

  @override
  void dispose() {
    gameTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF0056D2);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),
      appBar: AppBar(
        title: const Text(
          "Globly Mini-Game",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: primaryColor,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // --- VIEW 1: PILIHAN GEAR SEBELUM MULAI ---
            if (selectedGear == null) ...[
              const Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Pilih Wadah Bagasimu! 🌍",
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 6),
                    Text(
                      "Siapkan ruang koper untuk menangkap item wisata yang jatuh",
                      style: TextStyle(color: Colors.grey, fontSize: 13),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => selectGear('suitcase'),
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: Colors.blue.shade200, width: 2),
                        ),
                        child: const Column(
                          children: [
                            Text("🧳", style: TextStyle(fontSize: 55)),
                            SizedBox(height: 10),
                            Text("Koper Roda", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => selectGear('backpack'),
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: Colors.indigo.shade200, width: 2),
                        ),
                        child: const Column(
                          children: [
                            Text("🎒", style: TextStyle(fontSize: 55)),
                            SizedBox(height: 10),
                            Text("Ransel Hiking", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const Spacer(),
            ] 
            
            // --- VIEW 2: ARENA GAMEPLAY UTAMA ---
            else ...[
              // Score Indicator Bar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Souvenirs: $score 🗺️", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  Text("High Score: $highScore 🏆", style: const TextStyle(fontSize: 14, color: Colors.grey, fontWeight: FontWeight.bold)),
                  IconButton(
                    icon: const Icon(Icons.swap_horiz_rounded, color: Colors.blueGrey),
                    onPressed: () {
                      gameTimer?.cancel();
                      setState(() {
                        selectedGear = null;
                        isPlaying = false;
                      });
                    },
                    tooltip: "Ganti Wadah",
                  )
                ],
              ),
              const SizedBox(height: 10),

              // Arena Grafis Lapangan Bandara / Langit Penerbangan
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.blue.shade900, Colors.blue.shade400],
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(color: primaryColor.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4))
                    ]
                  ),
                  child: isPlaying
                      ? Stack(
                          children: [
                            // Titik Jatuh Souvenir Ikonik
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 0),
                              alignment: Alignment(itemX, itemY),
                              child: Text(currentItemEmoji, style: const TextStyle(fontSize: 34)),
                            ),

                            // Posisi Koper Pengguna (Player)
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 0),
                              alignment: Alignment(playerX, 0.92),
                              child: Text(gearEmoji, style: const TextStyle(fontSize: 55)),
                            ),
                          ],
                        )
                      : Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(gearEmoji, style: const TextStyle(fontSize: 80)),
                              const SizedBox(height: 14),
                              const Text(
                                "Souvenir Hunter Challenge",
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                "Geser kanan-kiri untuk mengoleksi item!",
                                style: TextStyle(color: Colors.white70, fontSize: 13),
                              ),
                              const SizedBox(height: 20),
                              ElevatedButton.icon(
                                onPressed: startGame,
                                icon: const Icon(Icons.flight_takeoff_rounded, color: primaryColor),
                                label: const Text("MULAI PACKING", style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold)),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 14),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 20),

              // Panel Kontrol Kemudi Kemudi Manual Penerbangan
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  InkWell(
                    onTap: moveLeft,
                    borderRadius: BorderRadius.circular(50),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: const BoxDecoration(color: primaryColor, shape: BoxShape.circle),
                      child: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 26),
                    ),
                  ),
                  const Text("KONTROL BAGASI", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
                  InkWell(
                    onTap: moveRight,
                    borderRadius: BorderRadius.circular(50),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: const BoxDecoration(color: primaryColor, shape: BoxShape.circle),
                      child: const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 26),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
            ],
          ],
        ),
      ),
    );
  }
}