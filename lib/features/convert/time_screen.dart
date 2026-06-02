// lib/features/convert/time_screen.dart
// ignore_for_file: deprecated_member_use, use_key_in_widget_constructors, unused_local_variable

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/currency_controller.dart'; // ✅ Hubungkan ke fungsi convertToZone-mu
import '../../data/services/alarm_service.dart';     // ✅ Jalankan TravelReminderService
import '../../core/constants/colors.dart';           // 🍊 Ambil warna Oranye Globly

class TimeScreen extends StatefulWidget {
  @override
  State<TimeScreen> createState() => _TimeScreenState();
}

// ✅ FIX 1: Kelas '_CloseTimeScreenState' yang merusak kompilasi & tidak terpakai SUDAH DIHAPUS!

class _TimeScreenState extends State<TimeScreen> {
  // Panggil controller untuk memanfaatkan fungsi zona waktu
  final CurrencyController _timeController = Get.find<CurrencyController>();

  TimeOfDay selectedTime = TimeOfDay.now();
  String selectedZoneResult = "WIB";
  String conversionResult = "";

  TimeOfDay? reminderTime;
  final destinationController = TextEditingController();
  final notesController = TextEditingController();

  // ===== LOGIKA WORLD TIME CONVERTER =====
  void pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: selectedTime,
    );

    if (picked != null) {
      setState(() {
        selectedTime = picked;
        conversionResult = ""; 
      });
    }
  }

  void convertTime() {
    final sekarang = DateTime.now();
    final waktuFormasi = DateTime(
      sekarang.year,
      sekarang.month,
      sekarang.day,
      selectedTime.hour,
      selectedTime.minute,
    );

    final hasilSelesai = _timeController.convertToZone(waktuFormasi, selectedZoneResult);

    setState(() {
      conversionResult = hasilSelesai;
    });
  }

  // ===== LOGIKA TRAVEL REMINDER =====
  void pickReminderTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (picked != null) {
      setState(() => reminderTime = picked);
    }
  }

  void saveTravelReminder() {
    if (reminderTime == null || destinationController.text.trim().isEmpty) {
      Get.rawSnackbar(
        message: "Destinasi dan waktu pengingat wajib diisi!",
        backgroundColor: Colors.redAccent,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    // ✅ FIX 2 & 3: Menambahkan parameter 'id' yang diminta, dan menghapus argumen 'context' yang berlebih
    TravelReminderService.addReminder(
      TravelReminderModel(
        // ganti .toString() dengan mengambil angka mentahnya saja
        id: DateTime.now().millisecondsSinceEpoch, 
        reminderTime: reminderTime!,
        destination: destinationController.text.trim(),
        notes: notesController.text.isEmpty
            ? "Persiapkan dokumen perjalananmu!"
            : notesController.text.trim(),
      ),
    );

    Get.rawSnackbar(
      title: "Trip Saved! ✈️",
      message: "Pengingat trip ke ${destinationController.text.trim()} berhasil dijadwalkan!",
      backgroundColor: AppColors.primary,
      snackPosition: SnackPosition.BOTTOM,
    );

    destinationController.clear();
    notesController.clear();
    setState(() => reminderTime = null);
  }

  @override
  void dispose() {
    destinationController.dispose();
    notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FB),
      appBar: AppBar(
        title: const Text(
          "Globly Time & Reminder",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: AppColors.primary, 
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // ===== PANEL 1: WORLD TIME CONVERTER =====
            _buildCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.public, color: AppColors.primary),
                      const SizedBox(width: 8),
                      const Text("World Time Converter",
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const Divider(height: 24),
                  
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: pickTime,
                      icon: Icon(Icons.access_time, color: AppColors.primary),
                      label: Text(
                        "Set Waktu Jam: ${selectedTime.format(context)}",
                        style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w600),
                      ),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        side: BorderSide(color: Colors.grey.shade300),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  DropdownButtonFormField<String>(
                    value: selectedZoneResult,
                    decoration: _inputDecoration("Konversi Ke Zona Waktu Dunia"),
                    items: const [
                      DropdownMenuItem(value: "WIB", child: Text("WIB - Jakarta (Indonesia Barat)")),
                      DropdownMenuItem(value: "WITA", child: Text("WITA - Bali / Komodo (Indonesia Tengah)")),
                      DropdownMenuItem(value: "London", child: Text("BST - London (Inggris Raya)")),
                    ],
                    onChanged: (val) => setState(() => selectedZoneResult = val!),
                  ),
                  const SizedBox(height: 16),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: convertTime,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text("Hitung Waktu Internasional", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),

                  if (conversionResult.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.primary.withOpacity(0.15)),
                      ),
                      child: Text(
                        "Hasil: $conversionResult",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary),
                      ),
                    ),
                  ]
                ],
              ),
            ),

            const SizedBox(height: 20),

            // ===== PANEL 2: TRAVEL REMINDER CARD =====
            _buildCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.flight_takeoff, color: AppColors.primary),
                      const SizedBox(width: 8),
                      const Text("Globly Travel Reminder",
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const Divider(height: 24),

                  TextField(
                    controller: destinationController,
                    decoration: _inputDecoration("Kota / Destinasi Tujuan (cth: Tokyo)"),
                  ),
                  const SizedBox(height: 14),

                  TextField(
                    controller: notesController,
                    decoration: _inputDecoration("Catatan Tiket / Logistik (cth: Paspor & Visa)"),
                  ),
                  const SizedBox(height: 14),

                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: pickReminderTime,
                      icon: Icon(Icons.notifications_active_outlined, color: AppColors.primary),
                      label: Text(
                        reminderTime == null
                            ? "Pilih Jam Pengingat Keberangkatan"
                            : "Alarm Diset: ${reminderTime!.format(context)}",
                        style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w600),
                      ),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        side: BorderSide(color: Colors.grey.shade300),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: saveTravelReminder,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text("Simpan Jadwal Pengingat", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: Colors.grey.shade600, fontSize: 13),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.primary, width: 1.5),
      ),
    );
  }
}