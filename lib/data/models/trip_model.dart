class TripModel {
  final int? id;
  final int userId;        // Relasi ke user yang memiliki rencana trip ini
  final String destination; // Nama tempat wisata / kota tujuan (pengganti name)
  final String? country;    // Nama negara (pengganti type)
  final String? travelDate; // Tanggal keberangkatan (pengganti age, bertipe String/ISO8601)
  final double? budget;     // Estimasi budget perjalanan (bertipe double/REAL)
  final String? imagePath;  // Foto dokumentasi / cover destinasi

  TripModel({
    this.id,
    required this.userId,
    required this.destination,
    this.country,
    this.travelDate,
    this.budget,
    this.imagePath,
  });

  // Mengonversi objek TripModel menjadi Map untuk disimpan ke dalam SQLite
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'userId': userId,
      'destination': destination,
      'country': country ?? '',
      'travelDate': travelDate ?? '',
      'budget': budget ?? 0.0,
      'imagePath': imagePath ?? '',
    };
  }

  // Membuat objek TripModel dari Map data hasil query SQLite
  factory TripModel.fromMap(Map<String, dynamic> map) {
    return TripModel(
      id: map['id'] as int?,
      userId: map['userId'] as int? ?? 0,
      destination: map['destination'] as String? ?? '',
      country: map['country'] as String?,
      travelDate: map['travelDate'] as String?,
      // Menangani konversi angka agar aman bertipe double (baik dari integer/double di SQLite)
      budget: (map['budget'] as num?)?.toDouble(),
      imagePath: map['imagePath'] as String?,
    );
  }
}