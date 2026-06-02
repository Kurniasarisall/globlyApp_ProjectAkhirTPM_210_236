// lib/utils/helpers.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../constants/colors.dart'; 

class Helpers {
  // ✅ Hanya butuh 1 parameter (pesan String)
  static void showMessage(String msg) {
    Get.rawSnackbar(
      messageText: Text(
        msg,
        style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w600),
      ),
      backgroundColor: AppColors.warm, 
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      duration: const Duration(seconds: 3),
    );
  }

  // ✅ Hanya butuh 1 parameter (Widget Halaman tujuan)
  static void navigate(Widget page) {
    Get.to(() => page, transition: Transition.cupertino); 
  }

  // ✅ Hanya butuh 1 parameter (Widget Halaman tujuan)
  static void replace(Widget page) {
    Get.off(() => page, transition: Transition.fade);
  }
}