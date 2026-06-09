// lib/features/finances/finances_page.dart
// ignore_for_file: use_key_in_widget_constructors

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../controllers/finances_controller.dart';
import '../../core/constants/colors.dart';

class FinancesPage extends StatefulWidget {
  const FinancesPage({super.key});

  @override
  State<FinancesPage> createState() => _FinancesPageState();
}

class _FinancesPageState extends State<FinancesPage> {
  late final CurrencyController currencyController; 
  final TextEditingController amountController = TextEditingController();
  
  // Controller untuk form catatan
  final TextEditingController noteTitleController = TextEditingController();
  final TextEditingController noteAmountController = TextEditingController();
  String selectedNoteCurrency = "IDR"; 

  final box = GetStorage();

  // State untuk Data Dropdown Negara
  List<Map<String, dynamic>> countriesData = [];
  String? selectedSourceCurrency = "USD";
  String? selectedTargetCurrency = "IDR";
  String? selectedSourceFlag = "🇺🇸";
  String? selectedTargetFlag = "🇮🇩";
  bool isLoadingCountries = true;

  // State untuk Hasil Konversi & Catatan Keuangan
  String result = "";
  List<dynamic> financialNotes = [];

  @override
  void initState() {
    super.initState();
    currencyController = Get.put(CurrencyController()); 
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      fetchCountriesAndCurrencies();
    });
    loadFinancialNotes();
  }

  // 🌍 Tarik Data Negara dan Filter Hanya yang Tersedia di API Kurs Real-time
  Future<void> fetchCountriesAndCurrencies() async {
    try {
      try {
        await currencyController.fetchLatestRates().timeout(const Duration(seconds: 5));
      } catch (timeoutError) {
        debugPrint("Ambil data kurs timeout, menggunakan data lokal/default.");
      }

      final response = await http.get(Uri.parse('https://restcountries.com/v3.1/all')).timeout(const Duration(seconds: 7));
      
      List<Map<String, dynamic>> parsedCountries = [];
      List<String> allowedCurrencies = currencyController.allRates.keys.toList();
      
      if (allowedCurrencies.isEmpty) {
        allowedCurrencies = [
          "USD", "IDR", "SGD", "MYR", "THB", "JPY", "KRW", "EUR", "AUD", "GBP", 
          "SAR", "HKD", "CNY", "CAD", "CHF", "NZD", "TWD", "AED", "PHP"
        ];
      }

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);

        for (var country in data) {
          final currencies = country['currencies'] as Map<String, dynamic>?;
          final flag = country['flag'] as String?;
          final name = country['name']?['common'] as String?;

          if (currencies != null && currencies.isNotEmpty && flag != null && name != null) {
            final currencyCode = currencies.keys.first;
            final currencyName = currencies[currencyCode]['name'] ?? currencyCode;

            if (allowedCurrencies.contains(currencyCode) || currencyCode == "EUR") {
              if (!parsedCountries.any((element) => element['code'] == currencyCode)) {
                parsedCountries.add({
                  'code': currencyCode,
                  'name': "$flag $currencyCode - $currencyName",
                  'flag': flag
                });
              }
            }
          }
        }
      }

      if (parsedCountries.isEmpty) {
        parsedCountries = [
          {'code': 'IDR', 'name': '🇮🇩 IDR - Indonesian Rupiah', 'flag': '🇮🇩'},
          {'code': 'USD', 'name': '🇺🇸 USD - US Dollar', 'flag': '🇺🇸'},
          {'code': 'SGD', 'name': '🇸🇬 SGD - Singapore Dollar', 'flag': '🇸🇬'},
          {'code': 'MYR', 'name': '🇲🇾 MYR - Malaysian Ringgit', 'flag': '🇲🇾'},
          {'code': 'THB', 'name': '🇹🇭 THB - Thai Baht', 'flag': '🇹🇭'},
          {'code': 'JPY', 'name': '🇯🇵 JPY - Japanese Yen', 'flag': '🇯🇵'},
          {'code': 'KRW', 'name': '🇰🇷 KRW - South Korean Won', 'flag': '🇰🇷'},
          {'code': 'EUR', 'name': '🇪🇺 EUR - Euro', 'flag': '🇪🇺'},
          {'code': 'AUD', 'name': '🇦🇺 AUD - Australian Dollar', 'flag': '🇦🇺'},
          {'code': 'GBP', 'name': '🇬🇧 GBP - British Pound', 'flag': '🇬🇧'},
          {'code': 'CNY', 'name': '🇨🇳 CNY - Chinese Yuan', 'flag': '🇨🇳'},
          {'code': 'SAR', 'name': '🇸🇦 SAR - Saudi Riyal', 'flag': '🇸🇦'},
        ];
      }

      parsedCountries.sort((a, b) => a['code'].compareTo(b['code']));

      if (mounted) {
        setState(() {
          countriesData = parsedCountries;
        });
      }
    } catch (e) {
      debugPrint("Gagal memuat data mata uang secara dinamis: $e");
      if (countriesData.isEmpty) {
        countriesData = [
          {'code': 'IDR', 'name': '🇮🇩 IDR - Indonesian Rupiah', 'flag': '🇮🇩'},
          {'code': 'USD', 'name': '🇺🇸 USD - US Dollar', 'flag': '🇺🇸'},
          {'code': 'SGD', 'name': '🇸🇬 SGD - Singapore Dollar', 'flag': '🇸🇬'},
          {'code': 'MYR', 'name': '🇲🇾 MYR - Malaysian Ringgit', 'flag': '🇲🇾'},
        ];
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoadingCountries = false;
        });
      }
    }
  }

  void processConversion() {
    double? amount = double.tryParse(amountController.text.trim());

    if (amount == null || amount <= 0) {
      setState(() => result = "Silakan masukkan nominal angka yang valid");
      return;
    }

    double convertedValue = currencyController.convertCurrency(
      amount: amount,
      fromCurrency: selectedSourceCurrency!,
      toCurrency: selectedTargetCurrency!,
    );

    setState(() {
      result = "$selectedSourceFlag ${amount.toStringAsFixed(2)} $selectedSourceCurrency =\n"
          "$selectedTargetFlag ${convertedValue.toStringAsFixed(2)} $selectedTargetCurrency";
    });
  }

  void loadFinancialNotes() {
    setState(() {
      financialNotes = box.read('financial_notes') ?? [];
    });
  }

  void addFinancialNote() {
    String title = noteTitleController.text.trim();
    double? amount = double.tryParse(noteAmountController.text.trim());

    if (title.isEmpty || amount == null) {
      Get.snackbar(
        "Gagal Menambahkan", "Judul catatan dan nominal wajib diisi!",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white
      );
      return;
    }

    final now = DateTime.now();
    final dateString = "${now.day}/${now.month}/${now.year}";

    final newNote = {
      'title': title,
      'amount': amount.toStringAsFixed(2),
      'currency': selectedNoteCurrency, 
      'date': dateString,
    };

    setState(() {
      financialNotes.insert(0, newNote);
      box.write('financial_notes', financialNotes);
      noteTitleController.clear();
      noteAmountController.clear();
    });

    Navigator.pop(context);
    Get.snackbar(
      "Berhasil disimpan", "Catatan belanja barumu berhasil dimasukkan! 📑",
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white
    );
  }

  void deleteFinancialNote(int index) {
    setState(() {
      financialNotes.removeAt(index);
      box.write('financial_notes', financialNotes);
    });
  }

  void showAddNoteSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => StatefulBuilder( 
        builder: (context, setSheetState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + MediaQuery.of(context).padding.bottom + 20, 
            left: 24, 
            right: 24, 
            top: 24
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Buat Catatan Finansial", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.grey),
                  )
                ],
              ),
              const SizedBox(height: 20),
              TextField(
                controller: noteTitleController, 
                style: const TextStyle(fontSize: 14),
                decoration: _inputStyle("Nama Barang / Pengeluaran (Contoh: Tiket MRT)")
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextField(
                      controller: noteAmountController, 
                      style: const TextStyle(fontSize: 14),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true), 
                      decoration: _inputStyle("Nominal")
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: DropdownButtonFormField<String>(
                      value: selectedNoteCurrency,
                      dropdownColor: Colors.white,
                      style: const TextStyle(fontSize: 14, color: Colors.black87),
                      decoration: _inputStyle("Valuta"),
                      items: (currencyController.allRates.keys.isEmpty 
                          ? ["IDR", "USD", "SGD", "MYR", "THB", "JPY", "KRW", "EUR"] 
                          : currencyController.allRates.keys).map((code) {
                        return DropdownMenuItem<String>(
                          value: code,
                          child: Text(code, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setSheetState(() => selectedNoteCurrency = val);
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: addFinancialNote,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  child: const Text("Tambahkan Catatan", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = AppColors.primary;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      extendBodyBehindAppBar: true, 
      appBar: AppBar(
        title: const Text(
          "Globly Finances",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 0.5),
        ),
        backgroundColor: Colors.transparent, 
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Colors.white),
            onPressed: () => fetchCountriesAndCurrencies(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        children: [
          // ─── BACKGROUND IMAGE ASSETS (Header Curved) ───
          ClipPath(
            clipper: HeaderCurveClipper(),
            child: Container(
              width: double.infinity,
              height: 280,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: const AssetImage('assets/images/welcomescreen.jpg'),
                  fit: BoxFit.cover,
                  // Mengurangi sedikit kecerahan gambar agar text putih di atasnya tetap terbaca jelas
                  colorFilter: ColorFilter.mode(
                    Colors.black.withOpacity(0.35),
                    BlendMode.srcOver,
                  ),
                ),
              ),
            ),
          ),

          // ─── KONTEN UTAMA HALAMAN ───
          SafeArea(
            child: isLoadingCountries
                ? Center(child: CircularProgressIndicator(color: primaryColor))
                : RefreshIndicator(
                    onRefresh: fetchCountriesAndCurrencies,
                    color: primaryColor,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ===== PANEL UPDATE KURS LIVE HARI INI =====
                          Obx(() {
                            double currentUsdToIdr = currencyController.convertCurrency(amount: 1.0, fromCurrency: "USD", toCurrency: "IDR");
                            return Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                              margin: const EdgeInsets.only(bottom: 20),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: Colors.white.withOpacity(0.25)),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.bolt_rounded, color: Colors.amber, size: 20),
                                  const SizedBox(width: 8),
                                  Text(
                                    "Kurs Live Hari Ini: 1 USD = Rp ${currentUsdToIdr.toStringAsFixed(2)}",
                                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.white),
                                  ),
                                ],
                              ),
                            );
                          }),

                          // ===== CARD KALKULATOR UTAMA =====
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.04), 
                                  blurRadius: 16, 
                                  offset: const Offset(0, 8)
                                )
                              ],
                            ),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: primaryColor.withOpacity(0.1),
                                        shape: BoxShape.circle
                                      ),
                                      child: Icon(Icons.currency_exchange_rounded, size: 24, color: primaryColor),
                                    ),
                                    const SizedBox(width: 12),
                                    const Text(
                                      "Kalkulator Kurs",
                                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                                    )
                                  ],
                                ),
                                const SizedBox(height: 20),
                                
                                TextField(
                                  controller: amountController,
                                  style: const TextStyle(fontSize: 15),
                                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                  decoration: _inputStyle("Masukkan Nominal Uang"),
                                ),
                                const SizedBox(height: 14),

                                DropdownButtonFormField<String>(
                                  value: selectedSourceCurrency,
                                  dropdownColor: Colors.white,
                                  style: const TextStyle(fontSize: 14, color: Colors.black87),
                                  decoration: _inputStyle("Dari Mata Uang"),
                                  items: countriesData.map((country) {
                                    return DropdownMenuItem<String>(
                                      value: country['code'],
                                      child: Text(country['name']),
                                    );
                                  }).toList(),
                                  onChanged: (val) {
                                    if (val != null) {
                                      setState(() {
                                        selectedSourceCurrency = val;
                                        selectedSourceFlag = countriesData.firstWhere((e) => e['code'] == val, orElse: () => {'flag': '🏳️'})['flag'];
                                      });
                                    }
                                  },
                                ),
                                const SizedBox(height: 14),

                                DropdownButtonFormField<String>(
                                  value: selectedTargetCurrency,
                                  dropdownColor: Colors.white,
                                  style: const TextStyle(fontSize: 14, color: Colors.black87),
                                  decoration: _inputStyle("Ke Mata Uang"),
                                  items: countriesData.map((country) {
                                    return DropdownMenuItem<String>(
                                      value: country['code'],
                                      child: Text(country['name']),
                                    );
                                  }).toList(),
                                  onChanged: (val) {
                                    if (val != null) {
                                      setState(() {
                                        selectedTargetCurrency = val;
                                        selectedTargetFlag = countriesData.firstWhere((e) => e['code'] == val, orElse: () => {'flag': '🏳️'})['flag'];
                                      });
                                    }
                                  },
                                ),
                                const SizedBox(height: 20),

                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton.icon(
                                    onPressed: processConversion,
                                    icon: const Icon(Icons.calculate_rounded, color: Colors.white, size: 18),
                                    label: const Text("Konversi Nilai Kurs", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 14)),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: primaryColor,
                                      padding: const EdgeInsets.symmetric(vertical: 14),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                      elevation: 0,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          
                          const SizedBox(height: 20),

                          if (result.isNotEmpty)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              margin: const EdgeInsets.only(bottom: 20),
                              decoration: BoxDecoration(
                                color: primaryColor.withOpacity(0.06),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: primaryColor.withOpacity(0.12)),
                              ),
                              child: Text(
                                result,
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: primaryColor, height: 1.4),
                              ),
                            ),

                          // ===== BAGIAN NOTES KEUANGAN =====
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Catatan Pengeluaran & Anggaran",
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.grey.shade800),
                              ),
                              IconButton(
                                onPressed: showAddNoteSheet,
                                icon: Icon(Icons.add_circle_rounded, color: primaryColor, size: 28),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                              )
                            ],
                          ),
                          const SizedBox(height: 12),

                          if (financialNotes.isEmpty)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: Colors.grey.shade100),
                              ),
                              child: Column(
                                children: [
                                  Icon(Icons.speaker_notes_off_rounded, color: Colors.grey.shade400, size: 36),
                                  const SizedBox(height: 10),
                                  Text("Belum ada catatan anggaran keuangan.", style: TextStyle(color: Colors.grey.shade500, fontSize: 13)),
                                ],
                              ),
                            )
                          else
                            ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: financialNotes.length,
                              itemBuilder: (context, index) {
                                final item = financialNotes[index];
                                String noteCurrency = item['currency'] ?? 'IDR';
                                double rawAmount = double.tryParse(item['amount'] ?? '0') ?? 0.0;

                                double subAmountInIdr = currencyController.convertCurrency(
                                  amount: rawAmount, 
                                  fromCurrency: noteCurrency, 
                                  toCurrency: "IDR"
                                );

                                return Container(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(18),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.02), 
                                        blurRadius: 10, 
                                        offset: const Offset(0, 4)
                                      )
                                    ],
                                    border: Border.all(color: Colors.grey.shade100),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF1F5F9),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Icon(Icons.shopping_bag_rounded, color: Colors.grey.shade700, size: 20),
                                      ),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              item['title'] ?? '', 
                                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black87)
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              "${item['date']} • Setara: Rp ${subAmountInIdr.toStringAsFixed(0)}", 
                                              style: TextStyle(fontSize: 11, color: Colors.grey.shade500, fontWeight: FontWeight.w500)
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: [
                                          Text(
                                            "$rawAmount $noteCurrency",
                                            style: TextStyle(fontWeight: FontWeight.bold, color: primaryColor, fontSize: 14),
                                          ),
                                          const SizedBox(height: 2),
                                          GestureDetector(
                                            onTap: () => deleteFinancialNote(index),
                                            child: Container(
                                              padding: const EdgeInsets.all(4),
                                              child: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 18),
                                            ),
                                          )
                                        ],
                                      )
                                    ],
                                  ),
                                );
                              },
                            ),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    amountController.dispose();
    noteTitleController.dispose();
    noteAmountController.dispose();
    super.dispose();
  }

  InputDecoration _inputStyle(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: Colors.grey.shade500, fontSize: 13, fontWeight: FontWeight.w500),
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: AppColors.primary, width: 1.5),
      ),
    );
  }
}

class HeaderCurveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();
    path.lineTo(0, size.height - 50);
    path.quadraticBezierTo(
      size.width / 2, 
      size.height, 
      size.width, 
      size.height - 50
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}