import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class CurrencyController extends GetxController {
  // State reactive menggunakan GetX (.obs)
  var usdToIdrRate = 16300.0.obs; // Angka default jika API gagal
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchLatestRates(); // buat otomatis update kurs terbaru 
  }

  Future<void> fetchLatestRates() async {
    try {
      isLoading.value = true;
      
      // Mengambil data kurs USD ke IDR dari Frankfurter API
      final url = Uri.parse('https://api.frankfurter.app/latest?from=USD&to=IDR');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        // Ambil data nominal IDR dari json response
        double currentRate = data['rates']['IDR'].toDouble();
        usdToIdrRate.value = currentRate;
      }
    } catch (e) {
      Get.printError(info: "Gagal mengambil data API Kurs: $e");
    } finally {
      isLoading.value = false;
    }
  }

  // ✅ PENGGANTI FUNGSI KONVERSI LAMA (Sekarang dinamis sesuai pasar global)
  double idrToUsd(double idr) {
    return idr / usdToIdrRate.value;
  }

  double usdToIdr(double usd) {
    return usd * usdToIdrRate.value;
  }

  // ✅ BONUS: Perbaikan Konversi Waktu Dunia Nyata (Bukan teks manual lagi)
  String convertToZone(DateTime currentTime, String zone) {
    // Berbasis UTC untuk akurasi konversi waktu internasional
    DateTime utcTime = currentTime.toUtc();
    
    switch (zone) {
      case "WIB":
        return "${utcTime.add(const Duration(hours: 7)).hour}:${utcTime.minute.toString().padLeft(2, '0')} WIB";
      case "WITA":
        return "${utcTime.add(const Duration(hours: 8)).hour}:${utcTime.minute.toString().padLeft(2, '0')} WITA";
      case "London":
        return "${utcTime.add(const Duration(hours: 1)).hour}:${utcTime.minute.toString().padLeft(2, '0')} BST (London)";
      default:
        return "${currentTime.hour}:${currentTime.minute.toString().padLeft(2, '0')}";
    }
  }
}