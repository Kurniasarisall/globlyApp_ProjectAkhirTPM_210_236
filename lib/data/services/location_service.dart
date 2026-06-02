// lib/data/services/location_service.dart
import 'package:geolocator/geolocator.dart';

class LocationService {
  // ✅ 1. Mengambil lokasi satu kali (Fungsi lamamu, tetap dipertahankan)
  static Future<Position?> getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return null;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) return null;

    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  // ✅ 2. [BARU] Aliran Data Lokasi Real-Time (Stream)
  // Fungsi ini akan terus memantau pergerakan HP setiap jarak berubah minimal 2 meter
  static Stream<Position> getLocationStream() {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 2, // Memicu update setiap user bergerak sejauh 2 meter
      ),
    );
  }

  // ✅ 3. [BARU] Kalkulator Jarak Nyata (Menghitung Jarak antara 2 Titik Koordinat)
  // Mengembalikan hasil dalam satuan meter
  static double hitungJarakAntara(
    double startLat, 
    double startLng, 
    double endLat, 
    double endLng
  ) {
    return Geolocator.distanceBetween(startLat, startLng, endLat, endLng);
  }
}