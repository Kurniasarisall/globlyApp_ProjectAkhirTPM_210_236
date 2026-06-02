// lib/features/ai_chat/chat_screen.dart
// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../controllers/ai_chat_controller.dart';
import '../../../core/constants/colors.dart';

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // 🚀 Suntikkan GetX Controller ke dalam Halaman
    final AIChatController chatController = Get.put(AIChatController());
    final TextEditingController inputController = TextEditingController();
    final ScrollController scrollController = ScrollController();

    // Fungsi utilitas untuk scroll otomatis ke pesan terbawah
    void scrollToBottom() {
      Future.delayed(const Duration(milliseconds: 150), () {
        if (!scrollController.hasClients) return;
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      });
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),
      appBar: AppBar(
        backgroundColor: AppColors.primary, // 🍊 Menggunakan Warna Utama Orange Hangat
        elevation: 0,
        title: const Text(
          "Globly AI Assistant",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          // 🗑️ Tombol hapus riwayat chat di pojok kanan atas
          IconButton(
            icon: const Icon(Icons.delete_sweep, color: Colors.white),
            onPressed: () => chatController.hapusSemuaChat(),
          ),
        ],
      ),
      body: Column(
        children: [
          // HEADER TIP (Tema Travel - Orange Soft Accent)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 10),
            color: AppColors.primary.withOpacity(0.08),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.explore_outlined, size: 16, color: AppColors.primary),
                const SizedBox(width: 6),
                Text(
                  "Tanya itinerary, kuliner, & destinasi impianmu ✈️",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13, 
                    color: AppColors.primary, 
                    fontWeight: FontWeight.w500
                  ),
                ),
              ],
            ),
          ),

          // LIST CHAT REAKTIF (Membaca SQLite via GetX)
          Expanded(
            child: Obx(() {
              // Jika riwayat chat kosong
              if (chatController.chatHistory.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.chat_bubble_outline, size: 50, color: Colors.grey[400]),
                      const SizedBox(height: 12),
                      Text(
                        "Belum ada obrolan.\nMulai rencanakan trip hebatmu!",
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey[500], fontSize: 14),
                      ),
                    ],
                  ),
                );
              }

              // Otomatis gulir ke bawah saat ada data/pesan baru masuk
              WidgetsBinding.instance.addPostFrameCallback((_) => scrollToBottom());

              return ListView.builder(
                controller: scrollController,
                padding: const EdgeInsets.all(14),
                itemCount: chatController.chatHistory.length,
                itemBuilder: (context, index) {
                  final chat = chatController.chatHistory[index];
                  final promptUser = chat['prompt'] as String;
                  final responseAI = chat['response'] as String;

                  return Column(
                    children: [
                      // Balon Chat User (Kanan)
                      _buildChatBubble(
                        text: promptUser,
                        isUser: true,
                        context: context,
                      ),
                      // Balon Chat AI (Kiri)
                      _buildChatBubble(
                        text: responseAI,
                        isUser: false,
                        context: context,
                      ),
                    ],
                  );
                },
              );
            }),
          ),

          // LOADING INDICATOR (Saat Gemini sedang berpikir)
          Obx(() {
            if (!chatController.isLoading.value) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary), // 🍊 Loader Orange
                ),
              ),
            );
          }),

          // INPUT AREA FIXED
          Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: inputController,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (value) {
                      if (value.trim().isNotEmpty) {
                        chatController.kirimPesanKeGemini(value);
                        inputController.clear();
                      }
                    },
                    decoration: InputDecoration(
                      hintText: "Rencanakan liburanmu ke mana saja...",
                      hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
                      filled: true,
                      fillColor: const Color(0xFFF1F3F7),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // Tombol Kirim Bertema Orange Globly
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.primary, // 🍊 Tombol Kirim Orange
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    onPressed: () {
                      final text = inputController.text.trim();
                      if (text.isNotEmpty) {
                        chatController.kirimPesanKeGemini(text);
                        inputController.clear();
                      }
                    },
                    icon: const Icon(Icons.send, color: Colors.white, size: 20),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Widget Pembantu untuk Membuat Balon Obrolan Estetik
  static Widget _buildChatBubble({
    required String text, 
    required bool isUser, 
    required BuildContext context
  }) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          color: isUser ? AppColors.primary : Colors.white, // 🍊 User Orange, AI Putih Bersih
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: isUser ? const Radius.circular(16) : Radius.zero,
            bottomRight: isUser ? Radius.zero : const Radius.circular(16),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: SelectableText(
          text,
          style: TextStyle(
            fontSize: 14.5,
            height: 1.5,
            color: isUser ? Colors.white : Colors.black87,
          ),
        ),
      ),
    );
  }
}