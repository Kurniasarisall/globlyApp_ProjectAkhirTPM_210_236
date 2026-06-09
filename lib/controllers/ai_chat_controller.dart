// lib/controllers/ai_chat_controller.dart
import 'package:get/get.dart';
import '../data/services/api_service.dart';

class AIChatController extends GetxController {
  // State reactive menggunakan GetX
  var chatHistory = <Map<String, dynamic>>[].obs;
  var isLoading = false.obs;
  final int currentUserId = 1; 

  @override
  void onInit() {
    super.onInit();
    // Kita matikan sementara load database lama biar layar kamu BERSIH TOTAL!
    chatHistory.clear(); 
  }

  // Fungsi Mengirim Pesan Langsung (Bypass database agar tidak nyangkut error lama)
  Future<void> kirimPesanKeGemini(String pesanUser) async {
    if (pesanUser.trim().isEmpty) return;

    try {
      isLoading.value = true;

      // 1. Masukkan ketikan user ke layar chat secara instan
      chatHistory.insert(0, {
        'id': null,
        'userId': currentUserId,
        'prompt': pesanUser,
        'response': 'Globly sedang mengetik...', 
        'createdAt': DateTime.now().toIso8601String(),
      });

      // 2. Ambil jawaban langsung dari ApiService proxy kita
      String jawabanAI = await ApiService.ask(pesanUser);

      // 3. Update teks "sedang mengetik" tadi langsung dengan jawaban asli dari AI
      chatHistory[0] = {
        'id': null,
        'userId': currentUserId,
        'prompt': pesanUser,
        'response': jawabanAI,
        'createdAt': DateTime.now().toIso8601String(),
      };
      
    } catch (e) {
      // Jika beneran gagal koneksi, tampilkan teks error baru yang jelas di layar
      if(chatHistory.isNotEmpty) {
        chatHistory[0] = {
          'id': null,
          'userId': currentUserId,
          'prompt': pesanUser,
          'response': "Gagal terhubung ke AI. Detail error: $e",
          'createdAt': DateTime.now().toIso8601String(),
        };
      }
    } finally {
      isLoading.value = false;
    }
  }

  // Fungsi pembersihan layar
  Future<void> hapusSemuaChat() async {
    chatHistory.clear();
    Get.snackbar("Sukses", "Layar percakapan berhasil dibersihkan");
  }
}