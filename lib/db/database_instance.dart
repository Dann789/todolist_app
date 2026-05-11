import 'package:intl/intl.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:todolist_app/models/tugas_model.dart';

class DatabaseInstance {
  static final DatabaseInstance _instance = DatabaseInstance._internal();
  factory DatabaseInstance() => _instance;
  DatabaseInstance._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('todolist.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE user (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL,
        password TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE tugas (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        judul TEXT NOT NULL,
        deskripsi TEXT,
        tanggal_jatuh_tempo TEXT,
        kategori TEXT,
        status BOOLEAN DEFAULT 0,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP,
        updated_at TEXT DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    await db.insert('user', {'username': 'user', 'password': 'user'});
  }

  Future<List<TugasModel>> getAllTugas() async {
    final db = await database;
    final data = await db.query('tugas');
    return data.map((e) => TugasModel.fromMap(e)).toList();
  }

  Future<int> insertTugas(Map<String, dynamic> row) async {
    final db = await database;
    return await db.insert('tugas', row);
  }

  Future<int> updateStatusTugas(int idTugas, bool status) async {
    final db = await database;
    final query = await db.update(
      'tugas',
      {
        'status': status ? 1 : 0,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [idTugas],
    );
    return query;
  }

  Future<List<int>> getTugasSelesaiPerHari7HariTerakhir() async {
    final db = await database;
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1)); // Senin
    List<int> result = List.filled(7, 0);

    for (int i = 0; i < 7; i++) {
      final date = startOfWeek.add(Duration(days: i));
      final dateStr = DateFormat('yyyy-MM-dd').format(date);
      final count =
          Sqflite.firstIntValue(
            await db.rawQuery(
              '''
      SELECT COUNT(*) FROM tugas
      WHERE status = 1
      AND date(updated_at) = ?
      ''',
              [dateStr],
            ),
          ) ??
          0;
      result[i] = count;
    }
    return result;
  }

  Future<Map<String, dynamic>?> getUserData(String username, String password) async {
    final db = await database;
    final data = await db.query(
      'user',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
    );
    if (data.isNotEmpty) {
      return data.first;
    }
    return null;
  }

  Future<String> login(String username, String password) async {
    final db = await database;
    final data = await db.query(
      'user',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
    );
    return data.toString();
  }

  Future<String> updatePassword(int idUser, String newPassword) async {
    final db = await database;
    final query = await db.update(
      'user',
      {'password': newPassword},
      where: 'id = ?',
      whereArgs: [idUser],
    );
    return query.toString();
  }
}
