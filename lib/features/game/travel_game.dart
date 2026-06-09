// lib/features/game/travel_game_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
// Menggunakan file warna konstanta milikmu
import '../../core/constants/colors.dart'; 

class TravelGameScreen extends StatefulWidget {
  const TravelGameScreen({super.key});

  @override
  State<TravelGameScreen> createState() => _TravelGameScreenState();
}

class _TravelGameScreenState extends State<TravelGameScreen> {
  // --- STATE UTAMA ---
  bool isPlaying = false;
  int score = 0;
  int highScore = 0;
  
  final int gridRows = 4;
  final int gridCols = 4;
  
  List<String> gameBoard = [];
  List<bool> cardFlipped = []; // true jika kartu sudah match permanen
  
  int? firstSelectedIndex; 
  int? secondSelectedIndex; // Menyimpan kartu kedua agar tetap terbuka saat dicek
  bool isChecking = false; 

  final List<String> travelItems = ["📸", "🛂", "🕶️", "🗺️", "🗽", "🗼", "🍕", "🌴"];

  void initGame() {
    setState(() {
      isPlaying = true;
      score = 0;
      firstSelectedIndex = null;
      secondSelectedIndex = null;
      isChecking = false;
      
      gameBoard = [...travelItems, ...travelItems];
      gameBoard.shuffle();
      cardFlipped = List.generate(gameBoard.length, (index) => false);
    });
  }

  void onCardTap(int index) {
    if (!isPlaying || cardFlipped[index] || isChecking || firstSelectedIndex == index) return;

    setState(() {
      if (firstSelectedIndex == null) {
        // Klik kartu pertama -> Langsung buka
        firstSelectedIndex = index;
      } else {
        // Klik kartu kedua -> Buka dulu kartunya biar user bisa lihat!
        secondSelectedIndex = index;
        isChecking = true;

        if (gameBoard[firstSelectedIndex!] == gameBoard[secondSelectedIndex!]) {
          // JIKA COCOK (MATCH!) 🎉
          cardFlipped[firstSelectedIndex!] = true;
          cardFlipped[secondSelectedIndex!] = true;
          score += 10;
          if (score > highScore) highScore = score;
          
          firstSelectedIndex = null;
          secondSelectedIndex = null;
          isChecking = false;

          if (cardFlipped.every((flipped) => flipped)) {
            gameWin();
          }
        } else {
          // JIKA SALAH 💔 
          // Kartu tetap terbuka selama 800ms agar user bisa menghafal posisinya dengan gampang
          Timer(const Duration(milliseconds: 800), () {
            setState(() {
              firstSelectedIndex = null;
              secondSelectedIndex = null;
              isChecking = false; 
            });
          });
        }
      }
    });
  }

  void gameWin() {
    setState(() {
      isPlaying = false;
    });

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24), side: const BorderSide(color: AppColors.border)),
        title: const Column(
          children: [
            Text("🎉", style: TextStyle(fontSize: 40)),
            SizedBox(height: 8),
            Text(
              "Hebat, Bagasi Penuh!", 
              style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textDark, fontSize: 20), 
              textAlign: TextAlign.center
            ),
          ],
        ),
        content: Text(
          "Kamu berhasil mengumpulkan semua souvenir liburan tepat waktu!\n\nTotal Skor: $score Poin",
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 14, color: AppColors.textSoft, height: 1.4),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Center(
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  initGame();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary, 
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                  elevation: 0,
                ),
                child: const Text("Main Lagi", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
              ),
            ),
          )
        ],
      ),
    );
  }

  // Helper hitung sisa pasangan kartu
  int get remainingPairs {
    int unflipped = cardFlipped.where((element) => !element).length;
    return unflipped ~/ 2;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          "Mini Game Globly",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: AppColors.primary,
        elevation: 0,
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

          // ─── 🎴 LAPISAN TRANSPARAN PUTIH BERSIH ───
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.white.withOpacity(0.85), // Putih transparan atas
                    Colors.white.withOpacity(0.92), // Semakin putih bersih di bawah
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),

          // ─── ISI HALAMAN KONTEN GAME ───
          Column(
            children: [
              // ─── TOP GRADIENT HEADER CARD ───
              Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(24),
                    bottomRight: Radius.circular(24),
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white.withOpacity(0.2)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        children: [
                          const Text("SKOR KAMU", style: TextStyle(fontSize: 11, color: Colors.white70, fontWeight: FontWeight.w600, letterSpacing: 0.5)),
                          const SizedBox(height: 4),
                          Text("$score ", style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
                        ],
                      ),
                      Container(width: 1, height: 30, color: Colors.white30),
                      Column(
                        children: [
                          const Text("REKOR TERTINGGI", style: TextStyle(fontSize: 11, color: Colors.white70, fontWeight: FontWeight.w600, letterSpacing: 0.5)),
                          const SizedBox(height: 4),
                          Text("$highScore ", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // ─── MAIN CONTENT AREA ───
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: !isPlaying
                      ? Center(
                          child: Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: AppColors.border),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.03),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                )
                              ],
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryLight.withOpacity(0.4),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Text("🧳", style: TextStyle(fontSize: 60)),
                                ),
                                const SizedBox(height: 20),
                                const Text(
                                  "Souvenir Matcher",
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22, color: AppColors.textDark),
                                ),
                                const SizedBox(height: 10),
                                const Text(
                                  "Asah memori liburanmu! Pasangkan 2 item oleh-oleh yang sama agar pas masuk ke dalam koper bagasi.",
                                  style: TextStyle(color: AppColors.textSoft, fontSize: 13, height: 1.4),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 28),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton.icon(
                                    onPressed: initGame,
                                    icon: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 26),
                                    label: const Text("MULAI BERMAIN", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14, letterSpacing: 0.5)),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primary,
                                      padding: const EdgeInsets.symmetric(vertical: 14),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                      elevation: 0,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.layers_outlined, size: 16, color: AppColors.textDark),
                                    const SizedBox(width: 6),
                                    Text(
                                      "Sisa Pasangan: $remainingPairs",
                                      style: const TextStyle(color: AppColors.textDark, fontSize: 13, fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                                const Text(
                                  "Ketuk kartu untuk membuka",
                                  style: TextStyle(color: AppColors.textSoft, fontSize: 12, fontStyle: FontStyle.italic),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            // Grid Permainan
                            Expanded(
                              child: GridView.builder(
                                itemCount: gameBoard.length,
                                physics: const NeverScrollableScrollPhysics(),
                                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 4,
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 12,
                                ),
                                itemBuilder: (context, index) {
                                  bool isFlipped = cardFlipped[index];
                                  bool isShowing = isFlipped || firstSelectedIndex == index || secondSelectedIndex == index;

                                  return GestureDetector(
                                    onTap: () => onCardTap(index),
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 250),
                                      curve: Curves.easeInOut,
                                      decoration: BoxDecoration(
                                        color: isFlipped
                                            ? Colors.white.withOpacity(0.4) // Efek kartu transparan tipis setelah ketemu match
                                            : (isShowing ? Colors.white : AppColors.primary),
                                        borderRadius: BorderRadius.circular(18),
                                        border: Border.all(
                                          color: isFlipped 
                                              ? AppColors.border 
                                              : (isShowing ? AppColors.primary : Colors.transparent),
                                          width: 2.5,
                                        ),
                                        boxShadow: isFlipped
                                            ? []
                                            : [
                                                BoxShadow(
                                                  color: isShowing 
                                                      ? Colors.black.withOpacity(0.05)
                                                      : AppColors.primary.withOpacity(0.25),
                                                  blurRadius: 6,
                                                  offset: const Offset(0, 4),
                                                )
                                              ],
                                      ),
                                      child: Center(
                                        child: AnimatedScale(
                                          scale: isShowing ? 1.0 : 0.9,
                                          duration: const Duration(milliseconds: 200),
                                          child: isShowing
                                              ? Text(
                                                  gameBoard[index],
                                                  style: const TextStyle(fontSize: 30),
                                                )
                                              : Padding(
                                                  padding: const EdgeInsets.all(12.0),
                                                  child: Image.asset(
                                                    "assets/images/LogoGlobly.png",
                                                    fit: BoxFit.contain,
                                                  ),
                                                ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              
              // ─── BOTTOM CONTROL BUTTON ───
              if (isPlaying) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 24.0),
                  child: OutlinedButton.icon(
                    onPressed: () {
                      setState(() {
                        isPlaying = false;
                      });
                    },
                    icon: const Icon(Icons.flag_rounded, color: Colors.redAccent, size: 18),
                    label: const Text("Menyerah & Reset", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 13)),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.white.withOpacity(0.8), // Tombol menyerah sedikit solid agar mudah diklik
                      side: BorderSide(color: Colors.redAccent.withOpacity(0.4)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    ),
                  ),
                ),
              ] else ...[
                const SizedBox(height: 24),
              ]
            ],
          ),
        ],
      ),
    );
  }
}