// lib/features/convert/time_screen.dart
// ignore_for_file: use_key_in_widget_constructors, unused_local_variable

import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:get/get.dart'; 

import '../../core/constants/colors.dart';         
import '../home/home_screen.dart'; // 🏠 Memastikan HomeScreen ter-import dengan benar

class TimeScreen extends StatefulWidget {
  @override
  State<TimeScreen> createState() => _TimeScreenState();
}

class _TimeScreenState extends State<TimeScreen> {
  Timer? _localTimer;
  DateTime _currentTimeWIB = DateTime.now();
  
  // State untuk API Waktu Negara Tujuan
  String selectedDestination = "Asia/Riyadh"; 
  String destinationCity = "Makkah";
  String destinationTimeStr = "-- : -- : --";
  String destinationDateStr = "Memuat tanggal...";
  String adviceStatus = "Memuat data...";
  String adviceText = "Silakan tunggu, sistem sedang mencocokkan waktu melalui server API.";
  bool isLoading = false;

  // Database Pemetaan Dropdown ke Endpoint TimeAPI
  final List<Map<String, String>> _destinationList = [
    {"zone": "Asia/Riyadh", "city": "Makkah", "label": "Makkah (Arab Saudi)"},
    {"zone": "Asia/Seoul", "city": "Seoul", "label": "Seoul (Korea Selatan)"},
    {"zone": "Asia/Tokyo", "city": "Tokyo", "label": "Tokyo (Jepang)"},
    {"zone": "Europe/Paris", "city": "Paris", "label": "Paris (Prancis)"},
    {"zone": "Europe/Amsterdam", "city": "Amsterdam", "label": "Amsterdam (Belanda)"},
    {"zone": "Europe/London", "city": "London", "label": "London (Inggris Raya)"},
    {"zone": "Australia/Sydney", "city": "Sydney", "label": "Sydney (Australia)"},
    {"zone": "America/New_York", "city": "New York", "label": "New York (Amerika Serikat)"},
    {"zone": "Asia/Makassar", "city": "WITA", "label": "Bali / Komodo (WITA)"},
    {"zone": "Asia/Jayapura", "city": "WIT", "label": "Raja Ampat (WIT)"},
  ];

  @override
  void initState() {
    super.initState();
    
    _localTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _currentTimeWIB = DateTime.now();
        });
      }
    });

    _fetchDestinationTime(selectedDestination);
  }

  @override
  void dispose() {
    _localTimer?.cancel();
    super.dispose();
  }

  Future<void> _fetchDestinationTime(String timeZoneId) async {
    if (!mounted) return;
    setState(() {
      isLoading = true;
    });

    try {
      final url = Uri.parse("https://timeapi.io/api/time/current/zone?timeZone=$timeZoneId");
      final response = await http.get(url);

      if (response.statusCode == 200 && mounted) {
        final Map<String, dynamic> data = json.decode(response.body);
        
        int hour = data['hour'] ?? 0;
        int minute = data['minute'] ?? 0;
        int second = data['second'] ?? 0;
        
        String jam = hour.toString().padLeft(2, '0');
        String menit = minute.toString().padLeft(2, '0');
        String detik = second.toString().padLeft(2, '0');

        setState(() {
          destinationTimeStr = "$jam:$menit:$detik";
          destinationDateStr = data['date'] ?? "";
          _generateJetLagAdvice(hour);
          isLoading = false;
        });
      } else {
        _handleFetchError();
      }
    } catch (e) {
      _handleFetchError();
    }
  }

  void _handleFetchError() {
    if (!mounted) return;
    setState(() {
      destinationTimeStr = "Error API";
      destinationDateStr = "Gagal memuat";
      adviceStatus = "Koneksi Terputus";
      adviceText = "Gagal mengambil data dari server waktu internasional. Periksa koneksi internet Anda.";
      isLoading = false;
    });
  }

  void _generateJetLagAdvice(int hour) {
    if (hour >= 22 || hour < 5) {
      adviceStatus = "Malam Hari";
      adviceText = "Waktunya istirahat total di hotel atau kurangi screen time agar tidak terkena dampak jet lag.";
    } else if (hour >= 5 && hour < 11) {
      adviceStatus = "Pagi Hari";
      adviceText = "Waktu terbaik untuk mendarat. Cari kedai kopi terdekat dan nikmati udara pagi kota tujuan.";
    } else if (hour >= 11 && hour < 15) {
      adviceStatus = "Siang Hari";
      adviceText = "Matahari sedang terik di destinasi ini. Sangat disarankan mengunjungi destinasi wisata dalam ruangan.";
    } else {
      adviceStatus = "Sore Hari";
      adviceText = "Memasuki golden hour. Waktu yang tepat untuk berjalan santai di luar atau proses check-in hotel.";
    }
  }

  String _formatLocalTime(DateTime time) {
    String jam = time.hour.toString().padLeft(2, '0');
    String menit = time.minute.toString().padLeft(2, '0');
    String detik = time.second.toString().padLeft(2, '0');
    return "$jam:$menit:$detik";
  }

  String _formatLocalDate(DateTime time) {
    List<String> months = ["Jan", "Feb", "Mar", "Apr", "Mei", "Jun", "Jul", "Agu", "Sep", "Okt", "Nov", "Des"];
    return "${time.day} ${months[time.month - 1]} ${time.year}";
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
                                "World Clock",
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
                          "Konverter Waktu Global",
                          style: TextStyle(
                            fontSize: 24, 
                            fontWeight: FontWeight.bold, 
                            color: Colors.grey.shade900
                          ),
                        ),
                        Text(
                          "Pantau perbedaan waktu dunia dan rencanakan perjalananmu.",
                          style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                        ),
                        
                        const SizedBox(height: 20),

                        // =========================================================
                        // PANEL 1: LIVE WORLD CLOCK COMPARE
                        // =========================================================
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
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
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.public, color: primaryColor, size: 20),
                                  const SizedBox(width: 8),
                                  const Text(
                                    "Live Time Synchronizer",
                                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87),
                                  ),
                                ],
                              ),
                              const Divider(height: 24, thickness: 0.8, color: Colors.black12),

                              Row(
                                children: [
                                  // Kiri: Waktu Lokal Jakarta
                                  Expanded(
                                    child: Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Colors.grey.shade50,
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(color: Colors.grey.shade200),
                                      ),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const Text("Waktu Lokal Anda", style: TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.w500)),
                                          const SizedBox(height: 4),
                                          const Text("Jakarta", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87)),
                                          const SizedBox(height: 8),
                                          Text(
                                            _formatLocalTime(_currentTimeWIB),
                                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87, fontFamily: 'monospace'),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(_formatLocalDate(_currentTimeWIB), style: const TextStyle(fontSize: 10, color: Colors.black54)),
                                        ],
                                      ),
                                    ),
                                  ),

                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 6),
                                    child: Icon(Icons.sync, color: primaryColor, size: 22),
                                  ),

                                  // Kanan: Hasil Konversi API
                                  Expanded(
                                    child: Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: primaryColor.withOpacity(0.06),
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(color: primaryColor.withOpacity(0.2)),
                                      ),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const Text("Zona Waktu Tujuan", style: TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.w500)),
                                          const SizedBox(height: 4),
                                          Text(
                                            destinationCity,
                                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: primaryColor),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 8),
                                          isLoading 
                                            ? SizedBox(
                                                height: 20, 
                                                width: 20, 
                                                child: CircularProgressIndicator(strokeWidth: 2, color: primaryColor)
                                              )
                                            : Text(
                                                destinationTimeStr,
                                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: primaryColor, fontFamily: 'monospace'),
                                              ),
                                          const SizedBox(height: 4),
                                          Text(destinationDateStr, style: const TextStyle(fontSize: 10, color: Colors.black54), maxLines: 1),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),

                        // =========================================================
                        // PANEL 2: DROPDOWN SELECTOR
                        // =========================================================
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
                              const Text(
                                "Pilih Destinasi Internasional",
                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87),
                              ),
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade50,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: Colors.grey.shade200),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    value: selectedDestination,
                                    isExpanded: true,
                                    dropdownColor: Colors.white, 
                                    icon: Icon(Icons.map, color: primaryColor),
                                    items: _destinationList.map((item) {
                                      return DropdownMenuItem<String>(
                                        value: item['zone'],
                                        child: Text(
                                          item['label']!,
                                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black87),
                                        ),
                                      );
                                    }).toList(),
                                    onChanged: (val) {
                                      if (val != null) {
                                        final selectedItem = _destinationList.firstWhere((element) => element['zone'] == val);
                                        setState(() {
                                          selectedDestination = val;
                                          destinationCity = selectedItem['city']!;
                                        });
                                        _fetchDestinationTime(val);
                                      }
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),

                        // =========================================================
                        // PANEL 3: JET LAG ADVICE
                        // =========================================================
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
                                  Icon(Icons.wb_sunny_rounded, color: Colors.orange.shade600, size: 20),
                                  const SizedBox(width: 8),
                                  Text(
                                    "Kondisi Destinasi: $adviceStatus",
                                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                adviceText,
                                style: TextStyle(fontSize: 13, color: Colors.grey.shade700, height: 1.4),
                              ),
                            ],
                          ),
                        ),
                        
                        const SizedBox(height: 25),
                        
                        Center(
                          child: Text(
                            "Status Server: ${isLoading ? 'Sinkronisasi...' : 'Terhubung'}",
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
}