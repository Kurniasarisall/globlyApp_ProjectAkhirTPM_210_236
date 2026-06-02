// lib/controllers/ai_chat_controller.dart
import 'package:get/get.dart';
import '../data/database/db_helper.dart';
import '../data/services/api_service.dart';

class AIChatController extends GetxController {
  // State reactive menggunakan GetX
  var chatHistory = <Map<String, dynamic>>[].obs;
  var isLoading = false.obs;
  
  // Id user yang sedang login (bisa kamu integrasikan dengan AuthController milikmu nanti)
  final int currentUserId = 1; 

  @override
  void onInit() {
    super.onInit();
    loadChatsFromDatabase(); // Otomatis muat riwayat chat lama saat halaman chat dibuka
  }

  // 📥 1. Mengambil riwayat chat dari SQLite lokal
  Future<void> loadChatsFromDatabase() async {
    try {
      final savedChats = await DBHelper.instance.getAIChats(currentUserId);
      chatHistory.assignAll(savedChats);
    } catch (e) {
      Get.printError(info: "Gagal memuat riwayat chat: $e");
    }
  }

  // 🚀 2. Fungsi Mengirim Pesan (Kolaborasi API Gemini + SQLite)
  Future<void> kirimPesanKeGemini(String pesanUser) async {
    if (pesanUser.trim().isEmpty) return;

    try {
      isLoading.value = true;

      // Jalankan fungsi ApiService yang kamu buat tadi untuk nembak server Google
      String jawabanAI = await ApiService.dapatkanRekomendasiTravel(pesanUser);

      // Simpan obrolan sukses ke Database SQLite lokal HP
      await DBHelper.instance.insertAIChat(currentUserId, pesanUser, jawabanAI);

      // Refresh data di UI secara instan dengan mengambil data terbaru dari database
      await loadChatsFromDatabase();
      
    } catch (e) {
      Get.snackbar(
        "Koneksi Gagal", 
        "Gagal mendapatkan respon dari Globly AI",
        snackPosition: SnackPosition.BOTTOM
      );
    } finally {
      isLoading.value = false;
    }
  }

  // 🗑️ 3. Menghapus semua riwayat chat
  Future<void> hapusSemuaChat() async {
    await DBHelper.instance.clearAIChats(currentUserId);
    chatHistory.clear();
    Get.snackbar("Sukses", "Riwayat percakapan berhasil dibersihkan");
  }
}