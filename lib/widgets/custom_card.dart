// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../core/constants/colors.dart';

class CustomCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final bool useGradient;

  const CustomCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.useGradient = false,
  });

  @override
  Widget build(BuildContext context) {
    // 🍊 Menggunakan skema warna Oranye utama Globly Travel untuk gradasinya
    final gradientColors = [
      AppColors.primary,
      AppColors.primary.withOpacity(0.75),
    ];

    final cardDecoration = BoxDecoration(
      color: useGradient ? null : AppColors.card,
      gradient: useGradient
          ? LinearGradient(
              colors: gradientColors, // 👈 Sudah diganti dari biru ke oranye jingga
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            )
          : null,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(
        color: useGradient ? Colors.transparent : AppColors.border,
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.04),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ],
    );

    // Jika bisa diklik (clickable), gunakan Material & InkWell agar efek ripple tetap kelihatan indah
    if (onTap != null) {
      return Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: padding,
            decoration: cardDecoration,
            child: child,
          ),
        ),
      );
    }

    // Jika card biasa tanpa aksi klik
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: padding,
      decoration: cardDecoration,
      child: child,
    );
  }
}