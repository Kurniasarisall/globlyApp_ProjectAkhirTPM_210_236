// ignore_for_file: avoid_print
//biometric_service.dart
import 'package:local_auth/local_auth.dart';
import 'package:flutter/foundation.dart';

class BiometricService {
  static final LocalAuthentication _auth = LocalAuthentication();

  static Future<bool> isAvailable() async {
    try {
      final canCheck = await _auth.canCheckBiometrics;
      final supported = await _auth.isDeviceSupported();

      // Cukup cek canCheckBiometrics && isDeviceSupported
      // TIDAK pakai getAvailableBiometrics().isNotEmpty karena
      // di beberapa device Android list bisa kosong meski fingerprint terdaftar
      return canCheck && supported;
    } catch (e) {
      debugPrint('isAvailable error: $e');
      return false;
    }
  }

  static Future<void> debugBiometric() async {
    final canCheck = await _auth.canCheckBiometrics;
    final supported = await _auth.isDeviceSupported();
    final available = await _auth.getAvailableBiometrics();

    debugPrint('===== BIOMETRIC DEBUG =====');
    debugPrint('canCheckBiometrics: $canCheck');
    debugPrint('isDeviceSupported: $supported');
    debugPrint('availableBiometrics: $available');
    debugPrint('===========================');
  }

  static Future<bool> authenticate({
    String reason = 'Gunakan sidik jari Anda untuk masuk',
  }) async {
    try {
      // Cek dulu apakah biometric tersedia
      final available = await isAvailable();
      if (!available) {
        debugPrint(
          'Biometric tidak tersedia atau belum didaftarkan di perangkat',
        );
        return false;
      }

      return await _auth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          // false = OS tampilkan fingerprint dulu, baru fallback ke PIN jika gagal
          // Lebih kompatibel di semua device Android daripada biometricOnly: true
          biometricOnly: false,
          stickyAuth: true,
          sensitiveTransaction: false,
          useErrorDialogs: true,
        ),
      );
    } catch (e) {
      debugPrint('Biometric authenticate error: $e');
      return false;
    }
  }
}
