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
      version: 8,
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
    await _createMedicationsTable(db);
    await _createInvestigationsTable(db);
    await _createDocumentsTable(db);

    await _createHandoffsTable(db);
    await _createReferralsTable(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _createMedicalEventsTable(db);
    }

    if (oldVersion < 4) {
      await _createMedicationsTable(db);
    }

    if (oldVersion < 5) {
      await _createInvestigationsTable(db);
    }
    if (oldVersion < 6) {
      await _createDocumentsTable(db);
    }
    if (oldVersion < 7) {
      await _createHandoffsTable(db);
    }
    if (oldVersion < 8) {
      await _createReferralsTable(db);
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

  // Create medications table.
  Future<void> _createMedicationsTable(Database db) async {
    await db.execute('''
    CREATE TABLE IF NOT EXISTS medications (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      patientId INTEGER,
      name TEXT NOT NULL,
      dosage TEXT NOT NULL,
      frequency TEXT NOT NULL,
      startDate TEXT NOT NULL,
      endDate TEXT NOT NULL,
      instructions TEXT NOT NULL
    )
  ''');
  }

  // Create investigations table.
  Future<void> _createInvestigationsTable(Database db) async {
    await db.execute('''
    CREATE TABLE IF NOT EXISTS investigations (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      patientId INTEGER,
      title TEXT NOT NULL,
      type TEXT NOT NULL,
      investigationDate TEXT NOT NULL,
      result TEXT NOT NULL,
      doctorName TEXT NOT NULL,
      hospitalName TEXT NOT NULL,
      notes TEXT NOT NULL
    )
  ''');
  }

  // Create documents table.
  Future<void> _createDocumentsTable(Database db) async {
    await db.execute('''
    CREATE TABLE IF NOT EXISTS documents (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      patientId INTEGER,
      title TEXT NOT NULL,
      fileName TEXT NOT NULL,
      fileType TEXT NOT NULL,
      fileBytes BLOB NOT NULL,
      uploadDate TEXT NOT NULL
    )
  ''');
  }

  // Create handoffs table.
  Future<void> _createHandoffsTable(Database db) async {
    await db.execute('''
    CREATE TABLE IF NOT EXISTS handoffs (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      patientId INTEGER NOT NULL,
      title TEXT NOT NULL,
      summary TEXT NOT NULL,
      createdDate TEXT NOT NULL,
      additionalNotes TEXT NOT NULL
    )
  ''');
  }

  Future<void> _createReferralsTable(Database db) async {
    await db.execute('''
    CREATE TABLE IF NOT EXISTS referrals (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      patientId INTEGER NOT NULL,
      doctorName TEXT NOT NULL,
      specialty TEXT NOT NULL,
      hospitalName TEXT NOT NULL,
      referralDate TEXT NOT NULL,
      followUpDate TEXT NOT NULL,
      reason TEXT NOT NULL,
      status TEXT NOT NULL,
      notes TEXT NOT NULL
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

  // Insert a new medication.
  Future<int> insertMedication(Map<String, dynamic> medication) async {
    final db = await instance.database;

    return await db.insert('medications', medication);
  }

  // Retrieve medications, newest first.
  Future<List<Map<String, dynamic>>> getMedications({int? patientId}) async {
    final db = await instance.database;

    return await db.query(
      'medications',
      where: patientId != null ? 'patientId = ?' : null,
      whereArgs: patientId != null ? [patientId] : null,
      orderBy: 'id DESC',
    );
  }

  // Update an existing medication.
  Future<int> updateMedication(int id, Map<String, dynamic> medication) async {
    final db = await instance.database;

    return await db.update(
      'medications',
      medication,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Delete a medication.
  Future<int> deleteMedication(int id) async {
    final db = await instance.database;

    return await db.delete('medications', where: 'id = ?', whereArgs: [id]);
  }

  // Insert a new investigation.
  Future<int> insertInvestigation(Map<String, dynamic> investigation) async {
    final db = await instance.database;

    return await db.insert('investigations', investigation);
  }

  // Retrieve investigations, newest first.
  Future<List<Map<String, dynamic>>> getInvestigations({int? patientId}) async {
    final db = await instance.database;

    return await db.query(
      'investigations',
      where: patientId != null ? 'patientId = ?' : null,
      whereArgs: patientId != null ? [patientId] : null,
      orderBy: 'investigationDate DESC, id DESC',
    );
  }

  // Update an existing investigation.
  Future<int> updateInvestigation(
    int id,
    Map<String, dynamic> investigation,
  ) async {
    final db = await instance.database;

    return await db.update(
      'investigations',
      investigation,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Delete an investigation.
  Future<int> deleteInvestigation(int id) async {
    final db = await instance.database;

    return await db.delete('investigations', where: 'id = ?', whereArgs: [id]);
  }

  // Insert a new document.
  Future<int> insertDocument(Map<String, dynamic> document) async {
    final db = await instance.database;

    return await db.insert('documents', document);
  }

  // Retrieve documents, newest first.
  Future<List<Map<String, dynamic>>> getDocuments({int? patientId}) async {
    final db = await instance.database;

    return await db.query(
      'documents',
      where: patientId != null ? 'patientId = ?' : null,
      whereArgs: patientId != null ? [patientId] : null,
      orderBy: 'uploadDate DESC, id DESC',
    );
  }

  // Delete a document.
  Future<int> deleteDocument(int id) async {
    final db = await instance.database;

    return await db.delete('documents', where: 'id = ?', whereArgs: [id]);
  }

  // Insert a new handoff.
  Future<int> insertHandoff(Map<String, dynamic> handoff) async {
    final db = await instance.database;

    return await db.insert('handoffs', handoff);
  }

  // Retrieve handoffs, newest first.
  Future<List<Map<String, dynamic>>> getHandoffs({int? patientId}) async {
    final db = await instance.database;

    return await db.query(
      'handoffs',
      where: patientId != null ? 'patientId = ?' : null,
      whereArgs: patientId != null ? [patientId] : null,
      orderBy: 'createdDate DESC, id DESC',
    );
  }

  // Update an existing handoff.
  Future<int> updateHandoff(int id, Map<String, dynamic> handoff) async {
    final db = await instance.database;

    return await db.update(
      'handoffs',
      handoff,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Delete a handoff.
  Future<int> deleteHandoff(int id) async {
    final db = await instance.database;

    return await db.delete('handoffs', where: 'id = ?', whereArgs: [id]);
  }

  // Insert a new referral
  Future<int> insertReferral(Map<String, dynamic> referral) async {
    final db = await instance.database;

    return await db.insert('referrals', referral);
  }

  // Get all referrals or referrals for a specific patient
  Future<List<Map<String, dynamic>>> getReferrals({int? patientId}) async {
    final db = await instance.database;

    return await db.query(
      'referrals',
      where: patientId != null ? 'patientId = ?' : null,
      whereArgs: patientId != null ? [patientId] : null,
      orderBy: 'followUpDate ASC, id DESC',
    );
  }

  // Update an existing referral
  Future<int> updateReferral(int id, Map<String, dynamic> referral) async {
    final db = await instance.database;

    return await db.update(
      'referrals',
      referral,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Delete a referral
  Future<int> deleteReferral(int id) async {
    final db = await instance.database;

    return await db.delete('referrals', where: 'id = ?', whereArgs: [id]);
  }

  Future<Map<String, int>> getDashboardCounts() async {
    final db = await database;

    // Today's date in YYYY-MM-DD format.
    final now = DateTime.now();
    final today =
        '${now.year.toString().padLeft(4, '0')}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';

    // Count all saved medical history entries.
    final historyResult = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM medical_events',
    );

    // Count medications that are active today.
    final medicationResult = await db.rawQuery(
      '''
    SELECT COUNT(*) AS total
    FROM medications
    WHERE date(startDate) <= date(?)
      AND date(endDate) >= date(?)
    ''',
      [today, today],
    );

    // Count all saved investigations.
    final investigationResult = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM investigations',
    );

    // Count all uploaded documents.
    final documentResult = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM documents',
    );

    // Find the latest patient.
    final patientResult = await db.query(
      'patients',
      columns: ['id'],
      orderBy: 'id DESC',
      limit: 1,
    );

    int upcomingReferrals = 0;

    // Count pending follow-ups for the latest patient.
    if (patientResult.isNotEmpty) {
      final patientId = patientResult.first['id'] as int;

      final referralResult = await db.rawQuery(
        '''
      SELECT COUNT(*) AS total
      FROM referrals
      WHERE patientId = ?
        AND status = 'Pending'
        AND date(followUpDate) >= date(?)
      ''',
        [patientId, today],
      );

      upcomingReferrals = referralResult.first['total'] as int;
    }

    return {
      'medicalHistory': historyResult.first['total'] as int,
      'activeMedications': medicationResult.first['total'] as int,
      'investigations': investigationResult.first['total'] as int,
      'documents': documentResult.first['total'] as int,
      'upcomingReferrals': upcomingReferrals,
    };
  }
}
