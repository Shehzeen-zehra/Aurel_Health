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
      version: 9,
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
    await _createUsersTable(db);
    await _createSessionTable(db);
    await _addUserIdColumns(db);
  }

  Future<void> _addUserIdColumns(Database db) async {
    final tables = [
      'patients',
      'medical_events',
      'medications',
      'investigations',
      'documents',
      'handoffs',
      'referrals',
    ];

    for (final table in tables) {
      await db.execute('ALTER TABLE $table ADD COLUMN userId INTEGER');
    }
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
    if (oldVersion < 9) {
      await _createUsersTable(db);
      await _createSessionTable(db);
      await _addUserIdColumns(db);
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

  Future<void> _createUsersTable(Database db) async {
    await db.execute('''
    CREATE TABLE IF NOT EXISTS users (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      email TEXT NOT NULL UNIQUE,
      passwordHash TEXT NOT NULL,
      passwordSalt TEXT NOT NULL,
      createdAt TEXT NOT NULL
    )
  ''');
  }

  Future<void> _createSessionTable(Database db) async {
    await db.execute('''
    CREATE TABLE IF NOT EXISTS user_session (
      id INTEGER PRIMARY KEY CHECK (id = 1),
      userId INTEGER NOT NULL
    )
  ''');
  }

  // Insert a new patient

  // Register a new account and automatically log it in.
  Future<int> registerUser({
    required String name,
    required String email,
    required String passwordHash,
    required String passwordSalt,
  }) async {
    final db = await database;

    return await db.transaction((txn) async {
      final existingUsers = await txn.query('users');

      final userId = await txn.insert('users', {
        'name': name.trim(),
        'email': email.trim().toLowerCase(),
        'passwordHash': passwordHash,
        'passwordSalt': passwordSalt,
        'createdAt': DateTime.now().toIso8601String(),
      });

      // Assign existing records to the first registered account.
      if (existingUsers.isEmpty) {
        final tables = [
          'patients',
          'medical_events',
          'medications',
          'investigations',
          'documents',
          'handoffs',
          'referrals',
        ];

        for (final table in tables) {
          await txn.update(table, {'userId': userId}, where: 'userId IS NULL');
        }
      }

      await txn.insert('user_session', {
        'id': 1,
        'userId': userId,
      }, conflictAlgorithm: ConflictAlgorithm.replace);

      return userId;
    });
  }

  // Find an account using its email.
  Future<Map<String, dynamic>?> getUserByEmail(String email) async {
    final db = await database;

    final result = await db.query(
      'users',
      where: 'LOWER(email) = ?',
      whereArgs: [email.trim().toLowerCase()],
      limit: 1,
    );

    return result.isEmpty ? null : result.first;
  }

  // Save the currently logged-in account.
  Future<void> saveUserSession(int userId) async {
    final db = await database;

    await db.insert('user_session', {
      'id': 1,
      'userId': userId,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // Get the currently logged-in user.
  Future<Map<String, dynamic>?> getLoggedInUser() async {
    final db = await database;

    final result = await db.rawQuery('''
      SELECT users.*
      FROM users
      INNER JOIN user_session
      ON users.id = user_session.userId
      WHERE user_session.id = 1
      LIMIT 1
    ''');

    return result.isEmpty ? null : result.first;
  }

  // Get the current account ID.
  Future<int?> getCurrentUserId() async {
    final user = await getLoggedInUser();
    return user?['id'] as int?;
  }

  // Require a logged-in user before accessing medical records.
  Future<int> _requireCurrentUserId() async {
    final userId = await getCurrentUserId();

    if (userId == null) {
      throw StateError('No user is currently logged in.');
    }

    return userId;
  }

  // Log out the current account.
  Future<void> logoutUser() async {
    final db = await database;

    await db.delete('user_session', where: 'id = ?', whereArgs: [1]);
  }

  Future<int> insertPatient(Map<String, dynamic> patient) async {
    final db = await database;
    final userId = await _requireCurrentUserId();

    return await db.insert('patients', {...patient, 'userId': userId});
  }

  // Retrieve patient by ID
  Future<Map<String, dynamic>?> getPatient(int id) async {
    final db = await database;
    final userId = await _requireCurrentUserId();

    final result = await db.query(
      'patients',
      where: 'id = ? AND userId = ?',
      whereArgs: [id, userId],
    );

    return result.isNotEmpty ? result.first : null;
  }

  // Update existing patient
  Future<int> updatePatient(int id, Map<String, dynamic> patient) async {
    final db = await database;
    final userId = await _requireCurrentUserId();

    return await db.update(
      'patients',
      {...patient, 'userId': userId},
      where: 'id = ? AND userId = ?',
      whereArgs: [id, userId],
    );
  }

  // Retrieve the latest patient
  Future<Map<String, dynamic>?> getLatestPatient() async {
    final db = await database;
    final userId = await _requireCurrentUserId();

    final result = await db.query(
      'patients',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'id DESC',
      limit: 1,
    );

    return result.isNotEmpty ? result.first : null;
  }

  // Insert a new medical event
  Future<int> insertMedicalEvent(Map<String, dynamic> event) async {
    final db = await database;
    final userId = await _requireCurrentUserId();

    return await db.insert('medical_events', {...event, 'userId': userId});
  }

  // Retrieve medical events
  Future<List<Map<String, dynamic>>> getMedicalEvents({int? patientId}) async {
    final db = await database;
    final userId = await _requireCurrentUserId();

    return await db.query(
      'medical_events',
      where: patientId != null ? 'userId = ? AND patientId = ?' : 'userId = ?',
      whereArgs: patientId != null ? [userId, patientId] : [userId],
      orderBy: 'eventDate DESC, id DESC',
    );
  }

  // Update a medical event
  Future<int> updateMedicalEvent(int id, Map<String, dynamic> event) async {
    final db = await database;
    final userId = await _requireCurrentUserId();

    return await db.update(
      'medical_events',
      {...event, 'userId': userId},
      where: 'id = ? AND userId = ?',
      whereArgs: [id, userId],
    );
  }

  // Delete a medical event
  Future<int> deleteMedicalEvent(int id) async {
    final db = await database;
    final userId = await _requireCurrentUserId();

    return await db.delete(
      'medical_events',
      where: 'id = ? AND userId = ?',
      whereArgs: [id, userId],
    );
  }

  // Insert a medication
  Future<int> insertMedication(Map<String, dynamic> medication) async {
    final db = await database;
    final userId = await _requireCurrentUserId();

    return await db.insert('medications', {...medication, 'userId': userId});
  }

  // Retrieve medications
  Future<List<Map<String, dynamic>>> getMedications({int? patientId}) async {
    final db = await database;
    final userId = await _requireCurrentUserId();

    return await db.query(
      'medications',
      where: patientId != null ? 'userId = ? AND patientId = ?' : 'userId = ?',
      whereArgs: patientId != null ? [userId, patientId] : [userId],
      orderBy: 'id DESC',
    );
  }

  // Update a medication
  Future<int> updateMedication(int id, Map<String, dynamic> medication) async {
    final db = await database;
    final userId = await _requireCurrentUserId();

    return await db.update(
      'medications',
      {...medication, 'userId': userId},
      where: 'id = ? AND userId = ?',
      whereArgs: [id, userId],
    );
  }

  // Delete a medication
  Future<int> deleteMedication(int id) async {
    final db = await database;
    final userId = await _requireCurrentUserId();

    return await db.delete(
      'medications',
      where: 'id = ? AND userId = ?',
      whereArgs: [id, userId],
    );
  }

  // Insert a new investigation
  Future<int> insertInvestigation(Map<String, dynamic> investigation) async {
    final db = await database;
    final userId = await _requireCurrentUserId();

    return await db.insert('investigations', {
      ...investigation,
      'userId': userId,
    });
  }

  // Get investigations
  Future<List<Map<String, dynamic>>> getInvestigations({int? patientId}) async {
    final db = await database;
    final userId = await _requireCurrentUserId();

    return await db.query(
      'investigations',
      where: patientId != null ? 'userId = ? AND patientId = ?' : 'userId = ?',
      whereArgs: patientId != null ? [userId, patientId] : [userId],
      orderBy: 'investigationDate DESC, id DESC',
    );
  }

  // Update investigation
  Future<int> updateInvestigation(
    int id,
    Map<String, dynamic> investigation,
  ) async {
    final db = await database;
    final userId = await _requireCurrentUserId();

    return await db.update(
      'investigations',
      {...investigation, 'userId': userId},
      where: 'id = ? AND userId = ?',
      whereArgs: [id, userId],
    );
  }

  // Delete investigation
  Future<int> deleteInvestigation(int id) async {
    final db = await database;
    final userId = await _requireCurrentUserId();

    return await db.delete(
      'investigations',
      where: 'id = ? AND userId = ?',
      whereArgs: [id, userId],
    );
  }

  // Insert a new document
  Future<int> insertDocument(Map<String, dynamic> document) async {
    final db = await database;
    final userId = await _requireCurrentUserId();

    return await db.insert('documents', {...document, 'userId': userId});
  }

  // Get documents
  Future<List<Map<String, dynamic>>> getDocuments({int? patientId}) async {
    final db = await database;
    final userId = await _requireCurrentUserId();

    return await db.query(
      'documents',
      where: patientId != null ? 'userId = ? AND patientId = ?' : 'userId = ?',
      whereArgs: patientId != null ? [userId, patientId] : [userId],
      orderBy: 'uploadDate DESC, id DESC',
    );
  }

  // Delete document
  Future<int> deleteDocument(int id) async {
    final db = await database;
    final userId = await _requireCurrentUserId();

    return await db.delete(
      'documents',
      where: 'id = ? AND userId = ?',
      whereArgs: [id, userId],
    );
  }

  // Insert a new handoff
  Future<int> insertHandoff(Map<String, dynamic> handoff) async {
    final db = await database;
    final userId = await _requireCurrentUserId();

    return await db.insert('handoffs', {...handoff, 'userId': userId});
  }

  // Get handoffs
  Future<List<Map<String, dynamic>>> getHandoffs({int? patientId}) async {
    final db = await database;
    final userId = await _requireCurrentUserId();

    return await db.query(
      'handoffs',
      where: patientId != null ? 'userId = ? AND patientId = ?' : 'userId = ?',
      whereArgs: patientId != null ? [userId, patientId] : [userId],
      orderBy: 'createdDate DESC, id DESC',
    );
  }

  // Update handoff
  Future<int> updateHandoff(int id, Map<String, dynamic> handoff) async {
    final db = await database;
    final userId = await _requireCurrentUserId();

    return await db.update(
      'handoffs',
      {...handoff, 'userId': userId},
      where: 'id = ? AND userId = ?',
      whereArgs: [id, userId],
    );
  }

  // Delete handoff
  Future<int> deleteHandoff(int id) async {
    final db = await database;
    final userId = await _requireCurrentUserId();

    return await db.delete(
      'handoffs',
      where: 'id = ? AND userId = ?',
      whereArgs: [id, userId],
    );
  }

  // Insert a new referral
  Future<int> insertReferral(Map<String, dynamic> referral) async {
    final db = await database;
    final userId = await _requireCurrentUserId();

    return await db.insert('referrals', {...referral, 'userId': userId});
  }

  // Get referrals
  Future<List<Map<String, dynamic>>> getReferrals({int? patientId}) async {
    final db = await database;
    final userId = await _requireCurrentUserId();

    return await db.query(
      'referrals',
      where: patientId != null ? 'userId = ? AND patientId = ?' : 'userId = ?',
      whereArgs: patientId != null ? [userId, patientId] : [userId],
      orderBy: 'referralDate DESC, id DESC',
    );
  }

  // Update referral
  Future<int> updateReferral(int id, Map<String, dynamic> referral) async {
    final db = await database;
    final userId = await _requireCurrentUserId();

    return await db.update(
      'referrals',
      {...referral, 'userId': userId},
      where: 'id = ? AND userId = ?',
      whereArgs: [id, userId],
    );
  }

  // Delete referral
  Future<int> deleteReferral(int id) async {
    final db = await database;
    final userId = await _requireCurrentUserId();

    return await db.delete(
      'referrals',
      where: 'id = ? AND userId = ?',
      whereArgs: [id, userId],
    );
  }

  Future<Map<String, int>> getDashboardCounts() async {
    final db = await database;
    final userId = await _requireCurrentUserId();

    // Today's date in YYYY-MM-DD format.
    final now = DateTime.now();
    final today =
        '${now.year.toString().padLeft(4, '0')}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';

    // Count medical history entries.
    final historyResult = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM medical_events WHERE userId = ?',
      [userId],
    );

    // Count active medications.
    final medicationResult = await db.rawQuery(
      '''
    SELECT COUNT(*) AS total
    FROM medications
    WHERE userId = ?
      AND date(startDate) <= date(?)
      AND (endDate IS NULL OR date(endDate) >= date(?))
    ''',
      [userId, today, today],
    );

    // Count investigations.
    final investigationResult = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM investigations WHERE userId = ?',
      [userId],
    );

    // Count documents.
    final documentResult = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM documents WHERE userId = ?',
      [userId],
    );

    // Find this user's latest patient.
    final patientResult = await db.query(
      'patients',
      columns: ['id'],
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'id DESC',
      limit: 1,
    );

    int upcomingReferrals = 0;

    // Count pending follow-ups for this user's latest patient.
    if (patientResult.isNotEmpty) {
      final patientId = patientResult.first['id'] as int;

      final referralResult = await db.rawQuery(
        '''
      SELECT COUNT(*) AS total
      FROM referrals
      WHERE userId = ?
        AND patientId = ?
        AND status = 'Pending'
        AND date(followUpDate) >= date(?)
      ''',
        [userId, patientId, today],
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
