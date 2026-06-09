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

    return Scaffold(
      backgroundColor: Colors.transparent, // Diubah ke transparan agar background asset terlihat
      appBar: AppBar(
        backgroundColor: Colors.white.withOpacity(0.8), // Mengikuti gaya kaca transparan Dashboard
        elevation: 0,
        title: Text(
          "Globly AI Assistant",
          style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.primary, fontSize: 22),
        ),
        centerTitle: true,
        iconTheme: IconThemeData(color: AppColors.primary),
        actions: [
          // 🗑️ Tombol hapus riwayat chat di pojok kanan atas
          IconButton(
            icon: Icon(Icons.delete_sweep_outlined, color: AppColors.primary, size: 26),
            onPressed: () {
              Get.defaultDialog(
                title: "Hapus Obrolan?",
                middleText: "Semua riwayat chat dengan Globly AI akan hilang permanen.",
                textConfirm: "Hapus",
                textCancel: "Batal",
                confirmTextColor: Colors.white,
                buttonColor: AppColors.primary,
                onConfirm: () {
                  chatController.hapusSemuaChat();
                  Get.back();
                },
              );
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          // ===== BACKGROUND ASSET =====
          Positioned.fill(
            child: Image.asset(
              'assets/images/welcomescreen.jpg', 
              fit: BoxFit.cover,
              errorBuilder: (c, e, s) => Container(color: const Color.fromARGB(255, 244, 246, 251)), 
            ),
          ),
          // ===== LAYER GRADIENT TRANSPARAN =====
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withOpacity(0.85),
                    const Color(0xFFF4F6FB).withOpacity(0.90),
                    const Color(0xFFF4F6FB),
                  ],
                ),
              ),
            ),
          ),

          // ===== UTAMA UI CHAT =====
          SafeArea(
            child: Column(
              children: [
                // HEADER TIP INFO
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  color: Colors.white.withOpacity(0.6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.explore_outlined, size: 16, color: AppColors.primary),
                      const SizedBox(width: 6),
                      Text(
                        "Tanya itinerary, kuliner, & destinasi impianmu ✈️",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12, 
                          color: Colors.grey.shade800, 
                          fontWeight: FontWeight.bold
                        ),
                      ),
                    ],
                  ),
                ),

                // LIST CHAT REAKTIF (Membaca SQLite via GetX)
                Expanded(
                  child: Obx(() {
                    if (chatController.chatHistory.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.chat_bubble_outline_rounded, size: 60, color: AppColors.primary.withOpacity(0.4)),
                            const SizedBox(height: 12),
                            Text(
                              "Belum ada obrolan.\nMulai rencanakan trip hebatmu bersama Globly!",
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.grey[700], fontSize: 14, fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                      );
                    }

                    // 🔥 PERBAIKAN LOGIKA: Kita pecah data db agar user & ai dipisah per baris
                    // Karena di controller di-order by 'id DESC', data teratas adalah chat terbaru.
                    final List<Map<String, dynamic>> flatMessages = [];
                    for (var chat in chatController.chatHistory) {
                      // Masukkan response AI dulu (karena kita pakai reverse: true, item pertama loop akan berada di bawah)
                      flatMessages.add({'text': chat['response'], 'isUser': false});
                      // Masukkan prompt User
                      flatMessages.add({'text': chat['prompt'], 'isUser': true});
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      reverse: true, // ✅ Menjaga scroll otomatis mulai dari bawah
                      itemCount: flatMessages.length,
                      itemBuilder: (context, index) {
                        final msg = flatMessages[index];
                        return _buildChatBubble(
                          text: msg['text'] as String,
                          isUser: msg['isUser'] as bool,
                          context: context,
                        );
                      },
                    );
                  }),
                ),

                // LOADING INDICATOR (Saat Gemini sedang berpikir)
                Obx(() {
                  if (!chatController.isLoading.value) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.0,
                            valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary), 
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          "Globly AI sedang meracik rekomendasi...",
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade700, fontWeight: FontWeight.w500),
                        )
                      ],
                    ),
                  );
                }),

                // INPUT AREA FIXED
                Container(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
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
                              chatController.kirimPesanKeGemini(value.trim());
                              inputController.clear();
                            }
                          },
                          style: const TextStyle(fontSize: 15),
                          decoration: InputDecoration(
                            hintText: "Rencanakan liburanmu ke mana saja...",
                            hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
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
                          color: AppColors.primary, 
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
                          icon: const Icon(Icons.send, color: Colors.white, size: 18),
                        ),
                      ),
                    ],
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
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        decoration: BoxDecoration(
          color: isUser ? AppColors.primary : Colors.white, 
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: isUser ? const Radius.circular(16) : Radius.zero,
            bottomRight: isUser ? Radius.zero : const Radius.circular(16),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: SelectableText(
          text,
          style: TextStyle(
            fontSize: 14.5,
            height: 1.45,
            color: isUser ? Colors.white : Colors.black87,
          ),
        ),
      ),
    );
  }
}