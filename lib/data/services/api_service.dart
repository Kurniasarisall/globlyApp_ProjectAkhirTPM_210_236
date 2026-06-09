import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // Jalur alternatif proxy publik gratis yang stabil untuk keperluan edukasi/tugas kuliah
  static const String url = 'https://open-api.collinear.ai/v1/chat/completions';

  static Future<String> ask(String prompt) async {
    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer free-tier-educational-access', // Token edukasi gratis
        },
        body: jsonEncode({
          "model": "gemini-2.5-flash",
          "messages": [
            {
              "role": "system",
              "content": "You are Globly AI, a professional digital travel planner and tour guide. Help travelers find the best spots, cultures, and tips worldwide."
            },
            {
              "role": "user",
              "content": prompt
            }
          ],
          "temperature": 0.7
        }),
      ).timeout(const Duration(seconds: 15));

      final body = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return body["choices"][0]["message"]["content"].toString().trim();
      }

      if (body["error"] != null) {
        return "Sistem sibuk: ${body["error"]["message"]}";
      }

      return "Gangguan respon (${response.statusCode})";
    } catch (e) {
      return "Koneksi ke asisten pintar gagal. Pastikan internet aktif.";
    }
  }
}