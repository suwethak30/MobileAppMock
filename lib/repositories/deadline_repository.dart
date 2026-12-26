import 'dart:async';
import 'dart:convert';

import 'package:duevia/models/deadline.dart';
import 'package:duevia/models/deadline_document.dart';
import 'package:duevia/models/deadline_stats.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

class DeadlineRepository {
  DeadlineRepository({
    this.databaseName = 'duevia.db',
    DatabaseFactory? databaseFactory,
    this.inMemory = false,
    this.databasePath,
  }) : databaseFactoryOverride = databaseFactory;

  static const _webDeadlinesKey = 'duevia_web_deadlines_v1';
  static const _webDocumentsKey = 'duevia_web_documents_v1';

  final String databaseName;
  final bool inMemory;
  final String? databasePath;
  final DatabaseFactory? databaseFactoryOverride;
  Database? _database;
  bool _usePrefsFallback = false;
  final List<Deadline> _memoryDeadlines = [];
  final List<DeadlineDocument> _memoryDocuments = [];
  int _nextMemoryDeadlineId = 1;
  int _nextMemoryDocumentId = 1;
  final StreamController<void> _changesController =
      StreamController<void>.broadcast();

  Stream<void> get onChanges => _changesController.stream;

  void _notifyChanged() {
    if (!_changesController.isClosed) {
      _changesController.add(null);
    }
  }

  bool get _shouldUsePrefsStorage =>
      _usePrefsFallback || (kIsWeb && databaseFactoryOverride == null);

  Future<Database?> _getDatabaseOrFallback() async {
    if (_shouldUsePrefsStorage) return null;
    if (_database != null) return _database!;

    try {
      final factory = databaseFactoryOverride ?? databaseFactory;
      final path =
          databasePath ??
          (inMemory
              ? inMemoryDatabasePath
              : join(await getDatabasesPath(), databaseName));
      _database = await factory.openDatabase(
        path,
        options: OpenDatabaseOptions(
          version: 3,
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
            await _ensureDeadlineColumns(db);
            if (oldVersion < 2) {
              await _createDocumentTable(db);
            }
          },
        ),
      );
      return _database!;
    } catch (error) {
      if (databaseFactoryOverride != null) rethrow;
      debugPrint('SQLite unavailable, using SharedPreferences storage: $error');
      _usePrefsFallback = true;
      return null;
    }
  }

  Future<Database> get database async {
    final db = await _getDatabaseOrFallback();
    if (db == null) {
      throw StateError('SQLite is not active; using fallback storage.');
    }
    return db;
  }

  Future<int> create(Deadline deadline) async {
    final db = await _getDatabaseOrFallback();
    if (db == null) {
      final id = await _createFallback(deadline);
      _notifyChanged();
      return id;
    }
    final id = await db.insert(
      'deadlines',
      _toMap(deadline),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    _notifyChanged();
    return id;
  }

  Future<List<Deadline>> getAll() async {
    final db = await _getDatabaseOrFallback();
    if (db == null) {
      return _getAllFallback();
    }
    final rows = await db.query('deadlines', orderBy: 'due_date ASC');
    return rows.map(_fromMap).toList();
  }

  Future<Deadline?> getById(int id) async {
    final db = await _getDatabaseOrFallback();
    if (db == null) {
      final all = await _getAllFallback();
      for (final item in all) {
        if (item.id == id) return item;
      }
      return null;
    }
    final rows = await db.query(
      'deadlines',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : _fromMap(rows.first);
  }

  Future<DeadlineDashboardStats> getDashboardStats({DateTime? now}) async {
    final deadlines = await getAll();
    return DeadlineDashboardStats.fromDeadlines(
      deadlines,
      now: now ?? DateTime.now(),
    );
  }

  Future<int> update(Deadline deadline) async {
    if (deadline.id == null) {
      return create(deadline);
    }
    final db = await _getDatabaseOrFallback();
    if (db == null) {
      final updated = await _updateFallback(deadline);
      _notifyChanged();
      return updated;
    }
    final count = await db.update(
      'deadlines',
      _toMap(deadline),
      where: 'id = ?',
      whereArgs: [deadline.id],
    );
    _notifyChanged();
    return count;
  }

  Future<int> delete(int id) async {
    final db = await _getDatabaseOrFallback();
    if (db == null) {
      final deleted = await _deleteFallback(id);
      _notifyChanged();
      return deleted;
    }
    await db.delete(
      'deadline_documents',
      where: 'deadline_id = ?',
      whereArgs: [id],
    );
    final count = await db.delete(
      'deadlines',
      where: 'id = ?',
      whereArgs: [id],
    );
    _notifyChanged();
    return count;
  }

  Future<void> deleteAll() async {
    final db = await _getDatabaseOrFallback();
    if (db == null) {
      await _deleteAllFallback();
      _notifyChanged();
      return;
    }
    await db.delete('deadline_documents');
    await db.delete('deadlines');
    _notifyChanged();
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

  static Future<void> _ensureDeadlineColumns(Database db) async {
    final columns = await db.rawQuery('PRAGMA table_info(deadlines)');
    final names = columns.map((column) => column['name'] as String).toSet();

    if (!names.contains('application_date')) {
      await db.execute(
        'ALTER TABLE deadlines ADD COLUMN application_date TEXT',
      );
    }
    if (!names.contains('description')) {
      await db.execute('ALTER TABLE deadlines ADD COLUMN description TEXT');
    }
    if (!names.contains('priority')) {
      await db.execute(
        "ALTER TABLE deadlines ADD COLUMN priority TEXT NOT NULL DEFAULT 'Medium'",
      );
    }
    if (!names.contains('notes')) {
      await db.execute('ALTER TABLE deadlines ADD COLUMN notes TEXT');
    }
    if (!names.contains('completed')) {
      await db.execute(
        'ALTER TABLE deadlines ADD COLUMN completed INTEGER NOT NULL DEFAULT 0',
      );
    }
  }

  Future<int> createDocument(DeadlineDocument document) async {
    final db = await _getDatabaseOrFallback();
    if (db == null) {
      return _createDocumentFallback(document);
    }
    return db.insert('deadline_documents', {
      'deadline_id': document.deadlineId,
      'name': document.name,
      'submitted': document.submitted ? 1 : 0,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<DeadlineDocument>> getDocuments(int deadlineId) async {
    final db = await _getDatabaseOrFallback();
    if (db == null) {
      return _getDocumentsFallback(deadlineId);
    }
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
    final db = await _getDatabaseOrFallback();
    if (db == null) {
      return _updateDocumentFallback(document);
    }
    return db.update(
      'deadline_documents',
      {'name': document.name, 'submitted': document.submitted ? 1 : 0},
      where: 'id = ?',
      whereArgs: [document.id],
    );
  }

  Future<int> deleteDocument(int id) async {
    final db = await _getDatabaseOrFallback();
    if (db == null) {
      return _deleteDocumentFallback(id);
    }
    return db.delete('deadline_documents', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
    await _changesController.close();
  }

  Future<List<Deadline>> _getAllFallback() async {
    if (inMemory) {
      final copy = [..._memoryDeadlines];
      copy.sort((a, b) => a.dueDate.compareTo(b.dueDate));
      return copy;
    }
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_webDeadlinesKey);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    final list = decoded
        .map((item) => _fromJsonMap(item as Map<String, dynamic>))
        .toList();
    list.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return list;
  }

  Future<void> _saveAllFallback(List<Deadline> deadlines) async {
    if (inMemory) {
      _memoryDeadlines
        ..clear()
        ..addAll(deadlines);
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(deadlines.map((d) => d.toJson()).toList());
    await prefs.setString(_webDeadlinesKey, encoded);
  }

  Future<int> _createFallback(Deadline deadline) async {
    final all = await _getAllFallback();
    final nextId = inMemory
        ? _nextMemoryDeadlineId++
        : all.fold<int>(
                0,
                (maxId, item) =>
                    (item.id ?? 0) > maxId ? (item.id ?? 0) : maxId,
              ) +
              1;
    final saved = deadline.copyWith(id: deadline.id ?? nextId);
    all.removeWhere((item) => item.id == saved.id);
    all.add(saved);
    await _saveAllFallback(all);
    return saved.id!;
  }

  Future<int> _updateFallback(Deadline deadline) async {
    final all = await _getAllFallback();
    final index = all.indexWhere((item) => item.id == deadline.id);
    if (index == -1) return 0;
    all[index] = deadline;
    await _saveAllFallback(all);
    return 1;
  }

  Future<int> _deleteFallback(int id) async {
    final all = await _getAllFallback();
    final before = all.length;
    all.removeWhere((item) => item.id == id);
    await _saveAllFallback(all);

    final docs = await _loadAllDocumentsFallback();
    docs.removeWhere((doc) => doc.deadlineId == id);
    await _saveAllDocumentsFallback(docs);
    return before - all.length;
  }

  Future<void> _deleteAllFallback() async {
    await _saveAllFallback([]);
    await _saveAllDocumentsFallback([]);
  }

  Future<List<DeadlineDocument>> _loadAllDocumentsFallback() async {
    if (inMemory) return [..._memoryDocuments];
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_webDocumentsKey);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map(
          (item) => DeadlineDocument(
            id: item['id'] as int,
            deadlineId: item['deadlineId'] as int,
            name: item['name'] as String,
            submitted: item['submitted'] as bool? ?? false,
          ),
        )
        .toList();
  }

  Future<void> _saveAllDocumentsFallback(
    List<DeadlineDocument> documents,
  ) async {
    if (inMemory) {
      _memoryDocuments
        ..clear()
        ..addAll(documents);
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(
      documents
          .map(
            (doc) => {
              'id': doc.id,
              'deadlineId': doc.deadlineId,
              'name': doc.name,
              'submitted': doc.submitted,
            },
          )
          .toList(),
    );
    await prefs.setString(_webDocumentsKey, encoded);
  }

  Future<int> _createDocumentFallback(DeadlineDocument document) async {
    final docs = await _loadAllDocumentsFallback();
    final nextId = inMemory
        ? _nextMemoryDocumentId++
        : docs.fold<int>(
                0,
                (maxId, item) =>
                    (item.id ?? 0) > maxId ? (item.id ?? 0) : maxId,
              ) +
              1;
    final saved = document.copyWith(id: document.id ?? nextId);
    docs.removeWhere((item) => item.id == saved.id);
    docs.add(saved);
    await _saveAllDocumentsFallback(docs);
    return saved.id!;
  }

  Future<List<DeadlineDocument>> _getDocumentsFallback(int deadlineId) async {
    final docs = await _loadAllDocumentsFallback();
    return docs.where((doc) => doc.deadlineId == deadlineId).toList()
      ..sort((a, b) => (a.id ?? 0).compareTo(b.id ?? 0));
  }

  Future<int> _updateDocumentFallback(DeadlineDocument document) async {
    final docs = await _loadAllDocumentsFallback();
    final index = docs.indexWhere((doc) => doc.id == document.id);
    if (index == -1) return 0;
    docs[index] = document;
    await _saveAllDocumentsFallback(docs);
    return 1;
  }

  Future<int> _deleteDocumentFallback(int id) async {
    final docs = await _loadAllDocumentsFallback();
    final before = docs.length;
    docs.removeWhere((doc) => doc.id == id);
    await _saveAllDocumentsFallback(docs);
    return before - docs.length;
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

  Deadline _fromJsonMap(Map<String, dynamic> row) {
    return Deadline(
      row['title'] as String,
      row['category'] as String,
      DateTime.parse(row['dueDate'] as String),
      id: row['id'] as int?,
      applicationDate: row['applicationDate'] == null
          ? null
          : DateTime.parse(row['applicationDate'] as String),
      description: row['description'] as String?,
      priority: row['priority'] as String? ?? 'Medium',
      notes: row['notes'] as String?,
      completed: row['completed'] as bool? ?? false,
    );
  }
}
