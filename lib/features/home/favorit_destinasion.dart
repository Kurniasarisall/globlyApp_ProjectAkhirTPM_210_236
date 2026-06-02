import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/favorite_controller.dart';

class FavoriteScreen extends StatelessWidget {
  const FavoriteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final FavoriteController favController = Get.put(FavoriteController());

    return Scaffold(
      appBar: AppBar(
        title: const Text("Destinasi Impianku 🧡", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Obx(() {
        if (favController.favoriteTrips.isEmpty) {
          return const Center(
            child: Text("Belum ada destinasi favorit. Yuk jelajahi dan sukai beberapa!"),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: favController.favoriteTrips.length,
          itemBuilder: (context, index) {
            final trip = favController.favoriteTrips[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(trip.imagePath ?? '', width: 60, height: 60, fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => const Icon(Icons.landscape)),
                ),
                title: Text(trip.destination, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(trip.country ?? ''),
                trailing: const Icon(Icons.bookmark_added_rounded, color: Colors.orange),
              ),
            );
          },
        );
      }),
    );
  }
}