import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // 🔑 Disarankan untuk memindahkan API Key ke env / tempat yang lebih aman di masa depan
  static const String apiKey = 'AIzaSyAe7xKnAsW3sORd_l0uUVTcvo3pGOqFoEc';
  static const String url =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent';

  /// Fungsi untuk meminta rekomendasi atau menyusun itinerary perjalanan ke AI Globly
  static Future<String> dapatkanRekomendasiTravel(String promptUser) async {
    if (apiKey.trim().isEmpty) {
      return 'Sistem AI Globly belum dikonfigurasi (API key kosong).';
    }

    try {
      // 🌍 SYSTEM PROMPT: Mengunci AI agar bertingkah laku sebagai Asisten Travel Globly
      const String systemInstruction = 
          "Kamu adalah Globly AI, seorang asisten perencana travel dan pemandu wisata digital profesional. "
          "Tugasmu adalah membantu user merencanakan perjalanan, merekomendasikan destinasi wisata, kuliner, "
          "estimasi budget, serta menyusun itinerary liburan yang seru dan efisien. "
          "Jawablah dengan ramah, informatif, ringkas, dan gunakan emoji yang relevan dengan dunia traveling. "
          "Jika pengguna bertanya hal di luar konteks liburan, perjalanan, wisata, atau budaya suatu daerah, "
          "tolaklah dengan sopan dan ingatkan mereka untuk fokus berdiskusi tentang rencana perjalanan.";

      final response = await http
          .post(
            Uri.parse('$url?key=$apiKey'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              "contents": [
                {
                  "parts": [
                    {"text": promptUser},
                  ],
                },
              ],
              // 🛠️ Menambahkan instruksi sistem agar AI patuh pada aturan Globly
              "systemInstruction": {
                "parts": [
                  {"text": systemInstruction}
                ]
              },
              "generationConfig": {
                "temperature": 0.7, // 0.7 pas untuk jawaban yang kreatif tapi tetap logis
                "maxOutputTokens": 1200 // Ditingkatkan sedikit agar muat untuk itinerary teks panjang
              },
            }),
          )
          .timeout(const Duration(seconds: 15)); // Ditambah ke 15 detik karena respons itinerary biasanya panjang

      final body = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return body["candidates"][0]["content"]["parts"][0]["text"]
            .toString()
            .trim();
      }

      if (response.statusCode == 429) {
        return "Kuota pencarian Globly AI sedang penuh. Silakan coba beberapa saat lagi.";
      }

      if (body["error"] != null) {
        return "Globly AI Error: ${body["error"]["message"]}";
      }

      return "Gagal terhubung dengan Globly AI (Status: ${response.statusCode})";
    } catch (e) {
      return "Koneksi internet bermasalah. Gagal memuat rekomendasi travel.";
    }
  }
}