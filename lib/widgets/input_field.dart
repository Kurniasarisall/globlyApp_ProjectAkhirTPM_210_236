import 'package:flutter/material.dart';
import '../core/constants/colors.dart';

class InputField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final bool obscure;
  final TextInputType keyboardType; // 👈 Tambahan: Menentukan tipe keyboard (text, number, dll)
  final Widget? suffixIcon;         // 👈 Tambahan: Bisa dipasang ikon di ujung kanan input

  const InputField({
    super.key,
    required this.controller,
    required this.hint,
    this.obscure = false,
    this.keyboardType = TextInputType.text, // Default berupa keyboard teks biasa
    this.suffixIcon,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType, // 👈 Pasangkan di sini
      style: const TextStyle(fontSize: 15, color: Colors.black87),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
        filled: true,
        fillColor: Colors.white,
        suffixIcon: suffixIcon, // 👈 Pasangkan di sini
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16, // Sedikit ditinggikan agar lebih proporsional dengan tinggi CustomButton (52)
        ),
        // Border Default
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: AppColors.border,
          ),
        ),
        // Border saat tidak aktif
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: AppColors.border,
          ),
        ),
        // Border saat user sedang mengetik (Fokus)
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: AppColors.primary,
            width: 1.5, // Sedikit ditebalkan agar efek fokusnya tegas dan clean
          ),
        ),
      ),
    );
  }
}