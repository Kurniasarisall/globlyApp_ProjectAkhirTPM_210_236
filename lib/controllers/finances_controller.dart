// lib/controllers/finances_controller.dart
import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class CurrencyController extends GetxController {
  // Menampung semua kurs dunia terhadap EUR (Base Frankfurter)
  var allRates = <String, dynamic>{}.obs; 
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchLatestRates(); // Otomatis update kurs terbaru saat aktif
  }

  Future<void> fetchLatestRates() async {
    try {
      isLoading.value = true;
      
      // Menggunakan base EUR gratis yang menyediakan data paling lengkap & real-time
      final url = Uri.parse('https://api.frankfurter.app/latest');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        if (data['rates'] != null) {
          final Map<String, dynamic> fetchedRates = Map<String, dynamic>.from(data['rates']);
          
          // Karena base-nya EUR, maka nilai EUR terhadap EUR adalah 1.0
          fetchedRates['EUR'] = 1.0;
          
          allRates.value = fetchedRates;
        }
      }
    } catch (e) {
      Get.printError(info: "Gagal mengambil data API Kurs: $e");
    } finally {
      isLoading.value = false;
    }
  }

  /// Fungsi menjembatani konversi dari mata uang APAPUN ke mata uang APAPUN via Cross-Rate
  double convertCurrency({
    required double amount,
    required String fromCurrency,
    required String toCurrency,
  }) {
    if (fromCurrency == toCurrency) return amount;
    if (allRates.isEmpty) return 0.0;

    // Ambil rate masing-masing terhadap EUR
    double fromRateInEUR = allRates[fromCurrency]?.toDouble() ?? 1.0;
    double toRateInEUR = allRates[toCurrency]?.toDouble() ?? 1.0;

    // Rumus silang mata uang: (Nominal / Rate Asal) * Rate Tujuan
    double amountInEUR = amount / fromRateInEUR;
    return amountInEUR * toRateInEUR;
  }
}