import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/destination_model.dart';

class DestinationApiService {
  // 🔥 URL DIUBAH: Kita filter lewat query (?fields=...) agar server hanya mengirim data yang kita butuhkan saja. 
  // Ini jauh lebih ringan, anti-timeout, dan 100% lolos dari eror parsing data rusak!
  static const String _baseUrl = 'https://restcountries.com/v3.1/all?fields=name,capital,flags,currencies,timezones';

  static Future<List<DestinationModel>> fetchRecommendations() async {
    try {
      debugPrint("📡 Menghubungkan ke REST Countries API...");
      final response = await http.get(Uri.parse(_baseUrl)).timeout(const Duration(seconds: 20));

      if (response.statusCode == 200) {
        final List<dynamic> rawData = json.decode(response.body);
        List<DestinationModel> loadedDestinations = [];

        for (var jsonItem in rawData) {
          try {
            // Melakukan konversi JSON dari API asli ke format Model kita
            DestinationModel destination = DestinationModel.fromJson(jsonItem as Map<String, dynamic>);
            
            // Validasi: pastikan nama negaranya tidak kosong
            if (destination.country.isNotEmpty) {
              loadedDestinations.add(destination);
            }
          } catch (itemError) {
            // Jika ada 1 negara yang struktur datanya aneh, skip negara itu dan lanjut ke negara berikutnya
            debugPrint("⚠️ Melewati 1 negara karena tidak lengkap: $itemError");
          }
        }

        // Urutkan alfabetis A-Z sesuai nama negaranya
        loadedDestinations.sort((a, b) => a.country.compareTo(b.country));
        
        debugPrint("🚀 BERHASIL! Memuat ${loadedDestinations.length} negara asli dari API.");
        return loadedDestinations;
      } else {
        debugPrint("❌ Server Merespons dengan Kode Eror: ${response.statusCode}");
        return [];
      }
    } catch (e) {
      debugPrint("❌ Gagal total saat fetch API karena: $e");
      return []; // Mengembalikan list kosong agar pemicu Fallback di HomeScreen/See All aktif
    }
  }
}