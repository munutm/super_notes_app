// =============================================================================
// DATABASE_HELPER.DART - SQLITE LOCAL DATABASE
// =============================================================================
// This class manages local SQLite database operations using sqflite package.
// SQLite provides persistent, structured data storage on device.
//
// SQFLITE FEATURES:
// ------------------
// - SQL query support (SELECT, INSERT, UPDATE, DELETE)
// - Transactions for data integrity
// - Indexed tables for performance
// - Works offline (local storage)
// - Encryption possible with sqflite_sqlcipher
//
// CLEAN ARCHITECTURE:
// --------------------
// DatabaseHelper is a "Data Source" in Clean Architecture.
// Data Layer: DataSources -> Repositories -> Domain Layer
// DatabaseHelper is the actual implementation that talks to SQLite.
// =============================================================================

// BASIC: path Package
// ---------------------
// The 'path' package provides cross-platform path manipulation.
// join() combines path segments correctly for any platform.
import 'package:path/path.dart';

// ADVANCED: sqflite Package
// ---------------------------
// sqflite is THE SQLite plugin for Flutter.
// Database - Represents an open database connection
// getDatabasesPath() - Gets platform-appropriate database directory
// openDatabase() - Opens or creates a database
// ConflictAlgorithm - Handling for insert/update conflicts
import 'package:sqflite/sqflite.dart';

import 'package:injectable/injectable.dart';

// Model import for Note class used in queries
import '../models/note_model.dart';

// =============================================================================
// DatabaseHelper CLASS
// =============================================================================
// ADVANCED: Singleton + Lazy Singleton Hybrid Pattern
// -----------------------------------------------------
// This class uses BOTH:
// 1. Dart Singleton Pattern (factory constructor, static instance)
// 2. Injectable @lazySingleton annotation
//
// This is redundant but common in legacy code. With Injectable,
// you only need @lazySingleton - no need for factory/static pattern.
// The manual singleton is kept for direct instantiation (without DI).
@lazySingleton
class DatabaseHelper {
  // ADVANCED: Private Static Instance
  // ------------------------------------
  // '_instance' holds the single instance of DatabaseHelper.
  // 'static' - Shared across all instances (class-level)
  // 'final' - Can only be assigned once
  // Initialization uses private named constructor '_internal()'
  static final DatabaseHelper _instance = DatabaseHelper._internal();

  // ADVANCED: Nullable Static Database
  // -------------------------------------
  // '_database' caches the open database connection.
  // Static so it's shared. Nullable (?) because not initialized immediately.
  // This enables lazy initialization (opened only when needed).
  static Database? _database;

  // ADVANCED: Factory Constructor
  // -------------------------------
  // 'factory' constructor returns existing instance instead of creating new.
  // This is the classic Dart singleton pattern.
  // Every 'new DatabaseHelper()' or 'DatabaseHelper()' returns same instance.
  //
  // FACTORY vs REGULAR CONSTRUCTOR:
  // ---------------------------------
  // Regular: Always creates new instance
  // Factory: Can return existing instance, different subtype, or null
  factory DatabaseHelper() => _instance;

  // ADVANCED: Private Named Constructor
  // --------------------------------------
  // '_internal' is a private constructor (underscore makes it private).
  // Only accessible within this library.
  // Used by the factory pattern to create the actual instance.
  // The actual name 'internal' is arbitrary - could be '_create', '_init', etc.
  DatabaseHelper._internal();

  // ===========================================================================
  // DATABASE GETTER - LAZY INITIALIZATION
  // ===========================================================================
  // ADVANCED: Async Getter with Lazy Init
  // ----------------------------------------
  // This getter ensures database is opened only once.
  // Returns cached instance if already opened.
  // This is the "lazy initialization" pattern.
  //
  // ASYNC GETTER:
  // ---------------
  // 'Future<Database> get database async { ... }'
  // Returns a Future, can use await inside.
  // Called as: final db = await database;
  Future<Database> get database async {
    // Return cached database if already initialized
    if (_database != null) return _database!;

    // Initialize database and cache the result
    _database = await _initDatabase();
    return _database!;
  }

  // ===========================================================================
  // DATABASE INITIALIZATION
  // ===========================================================================
  // ADVANCED: Opening SQLite Database
  // ------------------------------------
  // Creates or opens the database file.
  // Called only once, result is cached.
  Future<Database> _initDatabase() async {
    // BASIC: getDatabasesPath()
    // ---------------------------
    // Returns platform-specific databases directory:
    // - Android: /data/data/<package>/databases
    // - iOS: Library/Application Support
    // This ensures proper storage location per platform.

    // BASIC: join() from path package
    // ---------------------------------
    // Combines path segments with correct separator.
    // Works on all platforms (handles / vs \).
    // join('/path', 'to', 'file.db') => '/path/to/file.db'
    String path = join(await getDatabasesPath(), 'notes_database.db');

    // ADVANCED: openDatabase()
    // --------------------------
    // Opens existing database or creates new one.
    //
    // PARAMETERS:
    // - path: Full path to database file
    // - version: Schema version (for migrations)
    // - onCreate: Callback when database is created
    // - onUpgrade: Callback when version increases (migrations)
    // - onDowngrade: Callback when version decreases
    // - onOpen: Called every time database is opened
    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  // ===========================================================================
  // TABLE CREATION
  // ===========================================================================
  // BASIC: onCreate Callback
  // --------------------------
  // Called only when database is FIRST created.
  // Used to create tables and initial schema.
  // NOT called on subsequent opens.
  Future<void> _onCreate(Database db, int version) async {
    // BASIC: Raw SQL Execution
    // --------------------------
    // db.execute() runs raw SQL statements.
    // Triple quotes (''') allow multi-line strings in Dart.
    //
    // SQL TABLE CREATION:
    // ---------------------
    // CREATE TABLE tablename (
    //   column_name TYPE [constraints],
    //   ...
    // )
    //
    // COLUMN TYPES in SQLite:
    // - TEXT: String values
    // - INTEGER: Whole numbers
    // - REAL: Floating point numbers
    // - BLOB: Binary data
    //
    // CONSTRAINTS:
    // - PRIMARY KEY: Unique identifier
    // - NOT NULL: Cannot be empty
    // - UNIQUE: No duplicates
    // - DEFAULT value: Default if not provided
    await db.execute('''
      CREATE TABLE notes(
        id TEXT PRIMARY KEY,
        title TEXT,
        content TEXT,
        createdAt TEXT,
        isSecret INTEGER,
        signaturePath TEXT
      )
    ''');
    // NOTE: SQLite doesn't have built-in boolean type.
    // Use INTEGER: 0 = false, 1 = true.
    // Dates stored as TEXT in ISO8601 format for sorting.
  }

  // ===========================================================================
  // INSERT OPERATION
  // ===========================================================================
  // BASIC: Future<void> Return Type
  // ---------------------------------
  // Async operation that doesn't return a value.
  // Caller can still await to know when complete.
  Future<void> insertNote(Note note) async {
    final db = await database;

    // ADVANCED: db.insert()
    // -----------------------
    // High-level insert method (alternative to raw SQL).
    //
    // PARAMETERS:
    // - Table name: 'notes'
    // - Data: Map<String, dynamic> from note.toMap()
    // - conflictAlgorithm: What to do if PRIMARY KEY exists
    //
    // CONFLICT ALGORITHMS:
    // ----------------------
    // ConflictAlgorithm.replace - Delete old, insert new (upsert)
    // ConflictAlgorithm.ignore - Keep old, skip new
    // ConflictAlgorithm.fail - Throw error (default)
    // ConflictAlgorithm.rollback - Rollback transaction
    // ConflictAlgorithm.abort - Abort with error
    await db.insert(
      'notes',
      note.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace, // Upsert behavior
    );
  }

  // ===========================================================================
  // READ/QUERY OPERATION
  // ===========================================================================
  // Returns list of all notes, ordered by creation date (newest first).
  Future<List<Note>> getNotes() async {
    final db = await database;

    // ADVANCED: db.query()
    // ----------------------
    // High-level query method.
    // Returns List<Map<String, dynamic>> (raw rows).
    //
    // PARAMETERS:
    // - Table name: 'notes'
    // - columns: Which columns to return (null = all)
    // - where: WHERE clause ('column = ?')
    // - whereArgs: Values for ? placeholders (SQL injection safe)
    // - orderBy: ORDER BY clause
    // - limit: Maximum rows to return
    // - offset: Skip this many rows
    //
    // RAW SQL ALTERNATIVE:
    // db.rawQuery('SELECT * FROM notes ORDER BY createdAt DESC');
    final List<Map<String, dynamic>> maps = await db.query(
      'notes',
      orderBy: 'createdAt DESC', // Newest first
    );

    // BASIC: List.generate()
    // ------------------------
    // Creates a list of specified length using generator function.
    // List.generate(3, (i) => i * 2) => [0, 2, 4]
    //
    // Each map is converted to Note object using factory constructor.
    return List.generate(maps.length, (i) {
      return Note.fromMap(maps[i]);
    });
  }

  // ===========================================================================
  // UPDATE OPERATION
  // ===========================================================================
  // Updates an existing note by its ID.
  Future<void> updateNote(Note note) async {
    final db = await database;

    // ADVANCED: db.update()
    // -----------------------
    // High-level update method.
    //
    // PARAMETERS:
    // - Table name
    // - New values as Map
    // - where: WHERE clause with ? placeholders
    // - whereArgs: Values for placeholders
    //
    // IMPORTANT: Always use whereArgs with ? placeholders!
    // This prevents SQL injection attacks.
    // WRONG: where: "id = '${note.id}'" (vulnerable!)
    // RIGHT: where: 'id = ?', whereArgs: [note.id] (safe)
    await db.update(
      'notes',
      note.toMap(),
      where: 'id = ?',
      whereArgs: [note.id],
    );
  }

  // ===========================================================================
  // DELETE OPERATION
  // ===========================================================================
  // Removes a note by its ID.
  Future<void> deleteNote(String id) async {
    final db = await database;

    // BASIC: db.delete()
    // ---------------------
    // Deletes rows matching the WHERE condition.
    // Returns number of rows deleted.
    await db.delete('notes', where: 'id = ?', whereArgs: [id]);
  }
}

// =============================================================================
// SQFLITE ADVANCED TOPICS
// =============================================================================
//
// TRANSACTIONS:
// ---------------
// await db.transaction((txn) async {
//   await txn.insert('notes', note1.toMap());
//   await txn.insert('notes', note2.toMap());
// });
// If any operation fails, all are rolled back.
//
// BATCH OPERATIONS:
// -------------------
// final batch = db.batch();
// batch.insert('notes', note1.toMap());
// batch.insert('notes', note2.toMap());
// await batch.commit(noResult: true);
// More efficient for bulk inserts.
//
// DATABASE MIGRATIONS:
// ----------------------
// openDatabase(
//   path,
//   version: 2,  // Increased version
//   onUpgrade: (db, oldVersion, newVersion) async {
//     if (oldVersion < 2) {
//       await db.execute('ALTER TABLE notes ADD COLUMN color TEXT');
//     }
//   },
// )
//
// INDEXES:
// ---------
// await db.execute(
//   'CREATE INDEX idx_notes_createdAt ON notes(createdAt)'
// );
// Speeds up queries that filter/sort by createdAt.
//
// FOREIGN KEYS:
// ---------------
// SQLite has foreign keys but they're disabled by default.
// Enable with: db.execute('PRAGMA foreign_keys = ON');
// =============================================================================
