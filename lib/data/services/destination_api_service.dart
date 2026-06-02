import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/destination_model.dart';

class DestinationApiService {
  // API Endpoint publik berisi destinasi wisata global terpilih
  static const String _baseUrl = 'https://raw.githubusercontent.com/fanzru/mock-api/main/globly_destinations.json';

  static Future<List<DestinationModel>> fetchRecommendations() async {
    try {
      final response = await http.get(Uri.parse(_baseUrl));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => DestinationModel.fromJson(json)).toList();
      } else {
        throw Exception('Gagal memuat destinasi wisata');
      }
    } catch (e) {
      // Jika API terkendala, kembalikan data fallback agar aplikasi tidak kosong/crash
      return _getFallbackDestinations();
    }
  }

  // Data cadangan jika traveler sedang offline
  static List<DestinationModel> _getFallbackDestinations() {
    return [
      DestinationModel(
        id: "1",
        name: "Kyoto",
        country: "Jepang",
        imageUrl: "https://images.unsplash.com/photo-1493976040374-85c8e12f0c0e",
        rating: 4.9,
        description: "Kota budaya bersejarah dengan ribuan kuil klasik berpemandangan indah.",
      ),
      DestinationModel(
        id: "2",
        name: "Paris",
        country: "Prancis",
        imageUrl: "https://images.unsplash.com/photo-1502602898657-3e91760cbb34",
        rating: 4.8,
        description: "Kota penuh romansa, seni kelas dunia, dan Menara Eiffel yang megah.",
      ),
    ];
  }
}