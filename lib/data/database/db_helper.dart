// db_helper.dart
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/user_model.dart';
import '../models/trip_model.dart'; 

class DBHelper {
  DBHelper._internal();

  static final DBHelper instance = DBHelper._internal();

  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  Future<Database> _initDB() async {
    final path = join(await getDatabasesPath(), 'globly_travel.db');

    return openDatabase(
      path,
      version: 2, // 🌟 Naikkan ke versi 2 karena kita menambahkan tabel baru untuk riwayat Gemini
      onCreate: (db, version) async {
        // ================= TABEL USER =================
        await db.execute('''
          CREATE TABLE users(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            email TEXT NOT NULL UNIQUE,
            password TEXT NOT NULL,
            photo TEXT DEFAULT ''
          )
        ''');

        // ================= TABEL TRIPS =================
        await db.execute('''
          CREATE TABLE trips(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            userId INTEGER NOT NULL,
            destination TEXT NOT NULL,
            country TEXT,
            travelDate TEXT,
            budget REAL,
            imagePath TEXT DEFAULT '',
            FOREIGN KEY (userId) REFERENCES users(id) ON DELETE CASCADE
          )
        ''');

        // ================= TABEL GEMINI AI CHATS [BARU] =================
        await db.execute('''
          CREATE TABLE ai_chats(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            userId INTEGER NOT NULL,
            prompt TEXT NOT NULL,      -- Pertanyaan rekomendasi dari user
            response TEXT NOT NULL,     -- Jawaban dari Gemini AI
            createdAt TEXT NOT NULL,    -- Tanggal & waktu obrolan
            FOREIGN KEY (userId) REFERENCES users(id) ON DELETE CASCADE
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        // Jika user melakukan update dari versi database 1 ke 2, otomatis buat tabel chat
        if (oldVersion < 2) {
          await db.execute('''
            CREATE TABLE ai_chats(
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              userId INTEGER NOT NULL,
              prompt TEXT NOT NULL,
              response TEXT NOT NULL,
              createdAt TEXT NOT NULL,
              FOREIGN KEY (userId) REFERENCES users(id) ON DELETE CASCADE
            )
          ''');
        }
      },
    );
  }

  // ================= UTILITY METHOD: RESET PASSWORD SQLITE =================
  Future<int> updatePassword(String email, String encryptedPassword) async {
    final db = await database;
    return await db.update(
      'users',
      {'password': encryptedPassword},
      where: 'email = ?',
      whereArgs: [email],
    );
  }

  // ================= USER OPERATIONS =================

  Future<int> insertUser(UserModel user) async {
    final db = await database;
    return db.insert('users', user.toMap());
  }

  // 🚀 BARU: Mengambil seluruh daftar user untuk kebutuhan sinkronisasi / fallback AuthController
  Future<List<UserModel>> getUsers() async {
    final db = await database;
    final result = await db.query('users');
    return result.map((e) => UserModel.fromMap(e)).toList();
  }

  Future<bool> emailExists(String email) async {
    final db = await database;
    final result = await db.query(
      'users',
      columns: ['id'],
      where: 'email = ?',
      whereArgs: [email],
      limit: 1,
    );
    return result.isNotEmpty;
  }

  Future<UserModel?> getUserByEmail(String email) async {
    final db = await database;
    final result = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
      limit: 1,
    );
    if (result.isEmpty) return null;
    return UserModel.fromMap(result.first);
  }

  Future<UserModel?> getUserById(int id) async {
    final db = await database;
    final result = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (result.isEmpty) return null;
    return UserModel.fromMap(result.first);
  }

  Future<UserModel?> login(String email, String password) async {
    final db = await database;
    final result = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
      limit: 1,
    );
    if (result.isEmpty) return null;
    return UserModel.fromMap(result.first);
  }

  Future<void> updateUserPhoto(int id, String photoPath) async {
    final db = await database;
    await db.update(
      'users',
      {'photo': photoPath},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> updateUser(UserModel user) async {
    final db = await database;
    await db.update(
      'users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  Future<void> deleteUser(int id) async {
    final db = await database;
    await db.delete(
      'users',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ================= TRIPS OPERATIONS =================

  Future<int> insertTrip(TripModel trip) async {
    final db = await database;
    return db.insert('trips', trip.toMap());
  }

  Future<List<TripModel>> getTrips(int userId) async {
    final db = await database;
    final result = await db.query(
      'trips',
      where: 'userId = ?',
      whereArgs: [userId],
    );
    return result.map((e) => TripModel.fromMap(e)).toList();
  }

  Future<TripModel?> getTripById(int id) async {
    final db = await database;
    final result = await db.query(
      'trips',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (result.isEmpty) return null;
    return TripModel.fromMap(result.first);
  }

  Future<void> updateTrip(TripModel trip) async {
    final db = await database;
    await db.update(
      'trips',
      trip.toMap(),
      where: 'id = ?',
      whereArgs: [trip.id],
    );
  }

  Future<void> deleteTrip(int id) async {
    final db = await database;
    await db.delete(
      'trips',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ================= GEMINI AI OPERATIONS [BARU] =================

  // ✅ Menyimpan pesan riwayat diskusi travel dengan Gemini AI
  Future<int> insertAIChat(int userId, String prompt, String response) async {
    final db = await database;
    return await db.insert('ai_chats', {
      'userId': userId,
      'prompt': prompt,
      'response': response,
      'createdAt': DateTime.now().toIso8601String(),
    });
  }

  // ✅ Mengambil semua riwayat obrolan AI milik user tertentu (diurutkan dari yang terbaru)
  Future<List<Map<String, dynamic>>> getAIChats(int userId) async {
    final db = await database;
    return await db.query(
      'ai_chats',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'id DESC', // Yang paling baru ngobrol muncul paling atas di list
    );
  }

  // ✅ Membersihkan total riwayat percakapan AI jika pengguna ingin menghapusnya
  Future<void> clearAIChats(int userId) async {
    final db = await database;
    await db.delete(
      'ai_chats',
      where: 'userId = ?',
      whereArgs: [userId],
    );
  }
}