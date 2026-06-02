class UserModel {
  final int? id;
  final String name;
  final String email;
  final String password;
  final String? photo;

  UserModel({
    this.id,
    required this.name,
    required this.email,
    required this.password,
    this.photo,
  });

  Map<String, dynamic> toMap() {
    return {
      // 🌟 Perbaikan: Jangan masukkan 'id' ke Map jika nilainya null. 
      // Biarkan SQLite yang mengisinya secara otomatis (AUTOINCREMENT).
      if (id != null) 'id': id,
      'name': name,
      'email': email,
      'password': password,
      'photo': photo ?? '', // Berikan default string kosong jika photo null
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as int?,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      password: map['password'] ?? '',
      photo: map['photo'] as String?,
    );
  }
}