class AIChatModel {
  final int? id;
  final int userId;      // Relasi ke user yang melakukan chat
  final String prompt;    // Pertanyaan/request itinerary dari user
  final String response;  // Jawaban rekomendasi wisata dari Gemini AI
  final String createdAt; // Waktu obrolan (Format ISO8601 String)

  AIChatModel({
    this.id,
    required this.userId,
    required this.prompt,
    required this.response,
    required this.createdAt,
  });

  // 📥 Mengonversi objek AIChatModel menjadi Map untuk disimpan ke SQLite
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'userId': userId,
      'prompt': prompt,
      'response': response,
      'createdAt': createdAt,
    };
  }

  // 📤 Membuat objek AIChatModel dari data Map hasil query SQLite
  factory AIChatModel.fromMap(Map<String, dynamic> map) {
    return AIChatModel(
      id: map['id'] as int?,
      userId: map['userId'] as int? ?? 0,
      prompt: map['prompt'] as String? ?? '',
      response: map['response'] as String? ?? '',
      createdAt: map['createdAt'] as String? ?? '',
    );
  }
}