// colors.dart
import 'package:flutter/material.dart';

class AppColors {
  // ===== PRIMARY BRAND (Warm Sunset Orange) =====
  static const Color primary = Color(0xFFFF7D29);      
  static const Color primaryDark = Color(0xFF7B4019);  
  static const Color primaryLight = Color(0xFFFFBF78); 

  // ===== BACKGROUND (Warm Off-White & Cream) =====
  static const Color background = Color(0xFFFDFBF9);    
  static const Color surface = Colors.white;

  // ===== ACCENT & HIGHLIGHT =====
  static const Color accent = Color(0xFFFFBF78);      
  static const Color warm = Color(0xFFFFEEA9);         

  // ===== TEXT (Menggunakan tone berbasis cokelat tua agar natural, bukan abu-abu) =====
  static const Color textDark = Color(0xFF3A2213);     
  static const Color textSoft = Color(0xFF6E5645);     
  static const Color textLight = Color(0xFF9E8776);    

  // ===== CARD & BORDER =====
  static const Color card = Colors.white;
  static const Color border = Color(0xFFF3EDE8);       

  // ===== STATUS =====
  static const Color success = Color(0xFF2EC4B6);     
  static const Color danger = Color(0xFFE76F51);       
  static const Color warning = Color(0xFFFFB74D);

  // ===== GRADIENT (Modern, halus, tidak berlebihan) =====
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFFFF7D29), Color(0xFFFF9E59)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient softGradient = LinearGradient(
    colors: [Color(0xFFFFFDFB), Color(0xFFFFEEA9)], 
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}