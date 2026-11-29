import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  // Singleton instance
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  // Get database instance
  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('aurel_health.db');
    return _database!;
  }

  // Initialize database
  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  // Create patient table
  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE patients (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        dateOfBirth TEXT NOT NULL,
        gender TEXT NOT NULL,
        bloodGroup TEXT NOT NULL,
        phone TEXT NOT NULL,
        email TEXT NOT NULL,
        allergies TEXT NOT NULL,
        medicalConditions TEXT NOT NULL,
        emergencyContact TEXT NOT NULL
      )
    ''');
  }

  // Insert a new patient
  Future<int> insertPatient(Map<String, dynamic> patient) async {
    final db = await instance.database;

    return await db.insert('patients', patient);
  }

  // Retrieve patient by ID
  Future<Map<String, dynamic>?> getPatient(int id) async {
    final db = await instance.database;

    final result = await db.query('patients', where: 'id = ?', whereArgs: [id]);

    if (result.isNotEmpty) {
      return result.first;
    }

    return null;
  }

  // Update existing patient
  Future<int> updatePatient(int id, Map<String, dynamic> patient) async {
    final db = await instance.database;

    return await db.update(
      'patients',
      patient,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<Map<String, dynamic>?> getLatestPatient() async {
    final db = await instance.database;

    final result = await db.query('patients', orderBy: 'id DESC', limit: 1);

    if (result.isNotEmpty) {
      return result.first;
    }

    return null;
  }
}
