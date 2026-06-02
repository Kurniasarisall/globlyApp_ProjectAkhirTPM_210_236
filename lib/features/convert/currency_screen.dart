// lib/features/convert/currency_screen.dart
// ignore_for_file: deprecated_member_use, use_key_in_widget_constructors

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/currency_controller.dart'; // ✅ Hubungkan ke controller-mu
import '../../core/constants/colors.dart';

class CurrencyScreen extends StatefulWidget {
  const CurrencyScreen({super.key});

  @override
  _CurrencyScreenState createState() => _CurrencyScreenState();
}

class _CurrencyScreenState extends State<CurrencyScreen> {
  // Inisialisasi/Temukan CurrencyController yang sudah dibuat
  final CurrencyController currencyController = Get.put(CurrencyController());
  final TextEditingController amountController = TextEditingController();

  String conversionDirection = "USD_TO_IDR"; // Pilihan arah konversi
  String result = "";

  void processConversion() {
    double? amount = double.tryParse(amountController.text.trim());

    if (amount == null || amount <= 0) {
      setState(() {
        result = "Silakan masukkan nominal angka yang valid";
      });
      return;
    }

    if (conversionDirection == "USD_TO_IDR") {
      // Menggunakan fungsi usdToIdr dari controllermu
      double converted = currencyController.usdToIdr(amount);
      setState(() {
        result = "\$${amount.toStringAsFixed(2)} USD =\n"
            "Rp ${converted.toStringAsFixed(2)} IDR";
      });
    } else {
      // Menggunakan fungsi idrToUsd dari controllermu
      double converted = currencyController.idrToUsd(amount);
      setState(() {
        result = "Rp ${amount.toStringAsFixed(0)} IDR =\n"
            "\$${converted.toStringAsFixed(2)} USD";
      });
    }
  }

  @override
  void dispose() {
    amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),
      appBar: AppBar(
        title: const Text(
          "Globly Live Converter",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        actions: [
          // Tombol refresh untuk menarik data kurs API terbaru secara manual
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => currencyController.fetchLatestRates(),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // ===== PANEL KURS SEKARANG (REAL-TIME DARI API) =====
            Obx(() {
              if (currencyController.isLoading.value) {
                return const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                );
              }
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                // ✅ FIX: Diubah dari EdgeInsets.bottom menjadi EdgeInsets.only
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.trending_up, color: Colors.green),
                    const SizedBox(width: 10),
                    Text(
                      "Kurs Live Hari Ini: 1 USD = Rp ${currencyController.usdToIdrRate.value.toStringAsFixed(2)}",
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                  ],
                ),
              );
            }),

            // ===== PANEL UTAMA KALKULATOR =====
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // INPUT NOMINAL
                  TextField(
                    controller: amountController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: inputStyle("Masukkan Nominal Angka"),
                  ),
                  const SizedBox(height: 16),

                  // DROPDOWN PILIHAN ARAH KURS
                  DropdownButtonFormField<String>(
                    value: conversionDirection,
                    decoration: inputStyle("Pilih Mode Konversi"),
                    items: const [
                      DropdownMenuItem(value: "USD_TO_IDR", child: Text("USD ke IDR (Dolar ke Rupiah)")),
                      DropdownMenuItem(value: "IDR_TO_USD", child: Text("IDR ke USD (Rupiah ke Dolar)")),
                    ],
                    onChanged: (val) => setState(() => conversionDirection = val!),
                  ),
                  const SizedBox(height: 22),

                  // TOMBOL HITUNG
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: processConversion,
                      icon: const Icon(Icons.calculate, color: Colors.white),
                      label: const Text(
                        "Konversi Kurs Sekarang",
                        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 0,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ===== DISPLAY HASIL =====
            if (result.isNotEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.primary.withOpacity(0.15)),
                ),
                child: Column(
                  children: [
                    Icon(Icons.monetization_on_outlined, size: 38, color: AppColors.primary),
                    const SizedBox(height: 12),
                    Text(
                      result,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                        height: 1.4,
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

  InputDecoration inputStyle(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: Colors.grey.shade700, fontSize: 13),
      filled: true,
      fillColor: Colors.grey.shade50,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: AppColors.primary, width: 1.5),
      ),
    );
  }
}