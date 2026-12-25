import 'package:duevia/models/deadline.dart';
import 'package:duevia/models/deadline_document.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DeadlineRepository {
  DeadlineRepository({
    this.databaseName = 'duevia.db',
    DatabaseFactory? databaseFactory,
    this.inMemory = false,
    this.databasePath,
  }) : databaseFactoryOverride = databaseFactory;

  final String databaseName;
  final bool inMemory;
  final String? databasePath;
  final DatabaseFactory? databaseFactoryOverride;
  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;

    final factory = databaseFactoryOverride ?? databaseFactory;
    final path =
        databasePath ??
        (inMemory
            ? inMemoryDatabasePath
            : join(await getDatabasesPath(), databaseName));
    _database = await factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 2,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE deadlines (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              title TEXT NOT NULL,
              category TEXT NOT NULL,
              due_date TEXT NOT NULL,
              application_date TEXT,
              description TEXT,
              priority TEXT NOT NULL,
              notes TEXT,
              completed INTEGER NOT NULL
            )
          ''');
          await _createDocumentTable(db);
        },
        onUpgrade: (db, oldVersion, newVersion) async {
          if (oldVersion < 2) {
            await _createDocumentTable(db);
          }
        },
      ),
    );
    return _database!;
  }

  Future<int> create(Deadline deadline) async {
    final db = await database;
    return db.insert(
      'deadlines',
      _toMap(deadline),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Deadline>> getAll() async {
    final db = await database;
    final rows = await db.query('deadlines', orderBy: 'due_date ASC');
    return rows.map(_fromMap).toList();
  }

  Future<Deadline?> getById(int id) async {
    final db = await database;
    final rows = await db.query(
      'deadlines',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : _fromMap(rows.first);
  }

  Future<int> update(Deadline deadline) async {
    if (deadline.id == null) {
      return create(deadline);
    }
    final db = await database;
    return db.update(
      'deadlines',
      _toMap(deadline),
      where: 'id = ?',
      whereArgs: [deadline.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await database;
    await db.delete(
      'deadline_documents',
      where: 'deadline_id = ?',
      whereArgs: [id],
    );
    return db.delete('deadlines', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteAll() async {
    final db = await database;
    await db.delete('deadline_documents');
    await db.delete('deadlines');
  }

  static Future<void> _createDocumentTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS deadline_documents (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        deadline_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        submitted INTEGER NOT NULL,
        FOREIGN KEY (deadline_id) REFERENCES deadlines(id) ON DELETE CASCADE
      )
    ''');
  }

  Future<int> createDocument(DeadlineDocument document) async {
    final db = await database;
    return db.insert('deadline_documents', {
      'deadline_id': document.deadlineId,
      'name': document.name,
      'submitted': document.submitted ? 1 : 0,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<DeadlineDocument>> getDocuments(int deadlineId) async {
    final db = await database;
    final rows = await db.query(
      'deadline_documents',
      where: 'deadline_id = ?',
      whereArgs: [deadlineId],
      orderBy: 'id ASC',
    );
    return rows
        .map(
          (row) => DeadlineDocument(
            id: row['id'] as int,
            deadlineId: row['deadline_id'] as int,
            name: row['name'] as String,
            submitted: row['submitted'] == 1,
          ),
        )
        .toList();
  }

  Future<int> updateDocument(DeadlineDocument document) async {
    final db = await database;
    return db.update(
      'deadline_documents',
      {'name': document.name, 'submitted': document.submitted ? 1 : 0},
      where: 'id = ?',
      whereArgs: [document.id],
    );
  }

  Future<int> deleteDocument(int id) async {
    final db = await database;
    return db.delete('deadline_documents', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }

  Map<String, dynamic> _toMap(Deadline deadline) => {
    'title': deadline.title,
    'category': deadline.category,
    'due_date': deadline.dueDate.toIso8601String(),
    'application_date': deadline.applicationDate?.toIso8601String(),
    'description': deadline.description,
    'priority': deadline.priority,
    'notes': deadline.notes,
    'completed': deadline.completed ? 1 : 0,
  };

  Deadline _fromMap(Map<String, dynamic> row) {
    return Deadline(
      row['title'] as String,
      row['category'] as String,
      DateTime.parse(row['due_date'] as String),
      id: row['id'] as int,
      applicationDate: row['application_date'] == null
          ? null
          : DateTime.parse(row['application_date'] as String),
      description: row['description'] as String?,
      priority: row['priority'] as String? ?? 'Medium',
      notes: row['notes'] as String?,
      completed: row['completed'] == 1,
    );
  }
}
