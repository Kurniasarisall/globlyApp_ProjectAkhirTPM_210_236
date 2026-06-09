class DestinationModel {
  final String id;
  final String name;
  final String country;
  final String imageUrl;
  final double rating;
  final String description;
  
  // 🌟 PROPERTI UNTUK MENAMPUNG DATA REST COUNTRIES API
  final String currencyName;
  final String currencySymbol;
  final String timeZone;
  final String culinary; // Makanan Khas

  DestinationModel({
    required this.id,
    required this.name,
    required this.country,
    required this.imageUrl,
    required this.rating,
    required this.description,
    required this.currencyName,
    required this.currencySymbol,
    required this.timeZone,
    required this.culinary,
  });

  factory DestinationModel.fromJson(Map<String, dynamic> json) {
    String countryName = json['name']?['common'] ?? 'Unknown';
    
    // 🏛️ Ambil Ibu Kota (Gunakan fallback nama negara jika kosong)
    String capitalCity = (json['capital'] as List?)?.isNotEmpty == true 
        ? json['capital'][0].toString()
        : countryName; 
    
    // 💰 Parsing data mata uang secara dinamis (Super aman dari null)
    String curName = 'Standard Currency';
    String curSymbol = '🪙';
    
    if (json['currencies'] != null && json['currencies'] is Map) {
      var currenciesMap = json['currencies'] as Map;
      if (currenciesMap.isNotEmpty) {
        var currencyKey = currenciesMap.keys.first;
        if (currenciesMap[currencyKey] != null) {
          curName = currenciesMap[currencyKey]['name'] ?? 'Standard Currency';
          curSymbol = currenciesMap[currencyKey]['symbol'] ?? '🪙';
        }
      }
    }

    // ⏰ Mengambil data timezone pertama dari list negara (Aman dari casting error)
    String zone = 'UTC+00:00';
    if (json['timezones'] != null && json['timezones'] is List) {
      List timezonesList = json['timezones'] as List;
      if (timezonesList.isNotEmpty) {
        zone = timezonesList[0].toString();
      }
    }

    // ⭐ Kalkulasi Rating Pintar (Hasil dipastikan di antara 4.0 - 5.0)
    double calculatedRating = 4.2 + (countryName.length % 8) * 0.1;
    if (calculatedRating > 5.0) calculatedRating = 5.0;

    return DestinationModel(
      id: json['cca3'] ?? DateTime.now().millisecondsSinceEpoch.toString(), // Kode negara 3 huruf (cth: IDR, JPN)
      name: capitalCity, // Diarahkan ke Ibu Kota negara tersebut
      country: countryName, 
      imageUrl: json['flags']?['png'] ?? 'https://images.unsplash.com/photo-1526772662000-3f88f10405ff', 
      rating: double.parse(calculatedRating.toStringAsFixed(1)), // Membujurkan agar pasti 1 angka di belakang koma
      currencyName: curName,
      currencySymbol: curSymbol,
      timeZone: zone,
      description: "Welcome to $capitalCity! Discover the historical landmarks, amazing cultures, and great tourist spots around $countryName. This country uses $curName ($curSymbol) as its official currency.",
      culinary: _generateCulinary(countryName), 
    );
  }

  // 🍲 Helper pencocokan makanan khas otomatis berdasarkan nama negara
  static String _generateCulinary(String country) {
    switch (country.toLowerCase()) {
      case 'indonesia': return 'Nasi Goreng & Rendang 🍛';
      case 'japan': return 'Sushi & Ramen 🍣';
      case 'italy': return 'Pizza & Gelato 🍕';
      case 'france': return 'Croissant & Ratatouille 🥐';
      case 'south korea': return 'Kimchi & Tteokbokki 🥢';
      case 'egypt': return 'Koshari & Kebab 🧆';
      case 'united kingdom': return 'Fish and Chips 🐟🍟';
      case 'united states': return 'Burger & Apple Pie 🍔';
      case 'brazil': return 'Feijoada & Coxinha 🍲';
      case 'australia': return 'Meat Pies & Lamingtons 🥧';
      default: return 'Traditional Local Food 🍽️';
    }
  }
}