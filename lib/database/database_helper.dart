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

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  // Create database tables for a new installation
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

    await _createMedicalEventsTable(db);
  }

  // Upgrade an existing database
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _createMedicalEventsTable(db);
    }
  }

  // Create medical events table
  Future<void> _createMedicalEventsTable(Database db) async {
    await db.execute('''
      CREATE TABLE medical_events (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        patientId INTEGER,
        title TEXT NOT NULL,
        type TEXT NOT NULL,
        eventDate TEXT NOT NULL,
        description TEXT NOT NULL,
        doctorName TEXT NOT NULL,
        hospitalName TEXT NOT NULL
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

  // Retrieve the latest patient
  Future<Map<String, dynamic>?> getLatestPatient() async {
    final db = await instance.database;

    final result = await db.query('patients', orderBy: 'id DESC', limit: 1);

    if (result.isNotEmpty) {
      return result.first;
    }

    return null;
  }

  // Insert a new medical event
  Future<int> insertMedicalEvent(Map<String, dynamic> event) async {
    final db = await instance.database;

    return await db.insert('medical_events', event);
  }

  // Retrieve medical events, newest first
  Future<List<Map<String, dynamic>>> getMedicalEvents({int? patientId}) async {
    final db = await instance.database;

    return await db.query(
      'medical_events',
      where: patientId != null ? 'patientId = ?' : null,
      whereArgs: patientId != null ? [patientId] : null,
      orderBy: 'eventDate DESC, id DESC',
    );
  }

  // Update an existing medical event
  Future<int> updateMedicalEvent(int id, Map<String, dynamic> event) async {
    final db = await instance.database;

    return await db.update(
      'medical_events',
      event,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Delete a medical event
  Future<int> deleteMedicalEvent(int id) async {
    final db = await instance.database;

    return await db.delete('medical_events', where: 'id = ?', whereArgs: [id]);
  }
}
