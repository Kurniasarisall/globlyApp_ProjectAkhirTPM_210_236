import 'package:get/get.dart';
import 'package:hive/hive.dart';
import '../data/database/db_helper.dart';
import '../data/models/trip_model.dart';
import '../core/utils/helpers.dart';

class FavoriteController extends GetxController {
  var favoriteTrips = <TripModel>[].obs;
  late int currentUserId;

  @override
  void onInit() {
    super.onInit();
    final authBox = Hive.box('authBox');
    currentUserId = authBox.get('user_id', defaultValue: 0);
    loadFavorites();
  }

  // Ambil data dari SQLite untuk menu tengah
  Future<void> loadFavorites() async {
    if (currentUserId != 0) {
      final list = await DBHelper.instance.getTrips(currentUserId);
      favoriteTrips.assignAll(list);
    }
  }

  // Fungsi toggle pencet suka/simpan
  Future<void> tambahKeFavorit(Map<String, dynamic> destination) async {
    if (currentUserId == 0) {
      Helpers.showMessage("Silakan login terlebih dahulu");
      return;
    }

    // Cek apakah sudah di-like sebelumnya
    bool isExist = favoriteTrips.any((element) => element.destination == destination['name']);

    if (isExist) {
      Helpers.showMessage("Destinasi ini sudah ada di daftar favoritmu! ✨");
      return;
    }

    // Simpan ke database SQLite menggunakan data objek default bawaan grid
    final newTrip = TripModel(
      userId: currentUserId,
      destination: destination['name'],
      country: destination['country'],
      travelDate: DateTime.now().toString().split(' ')[0], // Otomatis pakai tanggal hari ini
      budget: 0.0,
      imagePath: destination['image'],
    );

    await DBHelper.instance.insertTrip(newTrip);
    await loadFavorites(); // Refresh UI
    Helpers.showMessage("🍊 Berhasil disimpan ke Favorit!");
  }
}