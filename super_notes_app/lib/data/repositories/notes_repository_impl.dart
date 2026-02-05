// =============================================================================
// NOTES_REPOSITORY_IMPL.DART - DATA LAYER IMPLEMENTATION
// =============================================================================
// This file implements the NotesRepository interface from Domain layer.
// It's the concrete implementation that talks to actual data sources.
//
// CLEAN ARCHITECTURE DATA LAYER:
// --------------------------------
// Data Layer contains:
// - Repository Implementations (this file)
// - Data Sources (DatabaseHelper, APIs)
// - Models (Note)
//
// RESPONSIBILITY:
// ----------------
// - Implements domain interfaces
// - Coordinates multiple data sources
// - Handles data transformation
// - Manages caching strategies
// =============================================================================

import 'package:injectable/injectable.dart';

// Data sources - actual implementations that access data
import '../../data/datasources/database_helper.dart';
import '../../data/datasources/native_bridge.dart';

// Model for Note data structure
import '../../data/models/note_model.dart';

// Abstract interface we're implementing
import '../../domain/repositories/notes_repository.dart';

// =============================================================================
// NotesRepositoryImpl CLASS
// =============================================================================
// ADVANCED: @LazySingleton with 'as' Parameter
// -----------------------------------------------
// @LazySingleton(as: NotesRepository)
//
// This registers NotesRepositoryImpl as the implementation WHEN
// someone requests NotesRepository.
//
// In generated code:
// gh.lazySingleton<NotesRepository>(() => NotesRepositoryImpl(...));
//
// RESULT:
// getIt<NotesRepository>() returns NotesRepositoryImpl instance
// getIt<NotesRepositoryImpl>() would NOT work (not registered)
//
// WHY THIS MATTERS:
// - Callers depend on abstraction (NotesRepository)
// - DI provides concrete implementation
// - Can swap implementation by changing just this annotation
// - Following Dependency Inversion Principle
@LazySingleton(as: NotesRepository)
class NotesRepositoryImpl implements NotesRepository {
  // ===========================================================================
  // DEPENDENCIES
  // ===========================================================================
  // BASIC: Private Final Fields
  // -----------------------------
  // 'final' - Set once, can't change
  // '_' prefix - Private to this library
  //
  // These are the actual data sources this repository uses.
  // Repository coordinates between multiple data sources.
  final DatabaseHelper _databaseHelper;
  final NativeBridge _nativeBridge;

  // BASIC: Constructor Injection
  // ------------------------------
  // Dependencies passed via constructor.
  // This is "Dependency Injection" - dependencies injected from outside.
  // Benefits:
  // - Clear declaration of what class needs
  // - Easy to pass mocks in tests
  // - Injectable can auto-wire based on types
  //
  // 'this._databaseHelper' is shorthand for:
  // NotesRepositoryImpl(DatabaseHelper helper) : _databaseHelper = helper;
  NotesRepositoryImpl(this._databaseHelper, this._nativeBridge);

  // ===========================================================================
  // INTERFACE IMPLEMENTATION
  // ===========================================================================
  // BASIC: @override Annotation
  // -----------------------------
  // Indicates this method implements an abstract method from parent.
  // Helps catch errors if parent signature changes.
  // Good practice for readability and IDE support.

  // ----- GET NOTES -----
  // BASIC: Arrow Function (Expression Body)
  // ------------------------------------------
  // When method body is single expression, use => syntax.
  // Automatically returns the expression result.
  //
  // Equivalent to:
  // @override
  // Future<List<Note>> getNotes() {
  //   return _databaseHelper.getNotes();
  // }
  @override
  Future<List<Note>> getNotes() => _databaseHelper.getNotes();

  // ----- ADD NOTE -----
  // Delegates to database helper's insert method
  @override
  Future<void> addNote(Note note) => _databaseHelper.insertNote(note);

  // ----- UPDATE NOTE -----
  @override
  Future<void> updateNote(Note note) => _databaseHelper.updateNote(note);

  // ----- DELETE NOTE -----
  @override
  Future<void> deleteNote(String id) => _databaseHelper.deleteNote(id);

  // ----- GET BATTERY LEVEL -----
  // Uses NativeBridge for platform-specific feature
  @override
  Future<int> getBatteryLevel() => _nativeBridge.getBatteryLevel();
}

// =============================================================================
// REPOSITORY PATTERN ADVANCED CONCEPTS
// =============================================================================
//
// MULTIPLE DATA SOURCES:
// ------------------------
// Real apps often have multiple data sources:
// class NotesRepositoryImpl implements NotesRepository {
//   final DatabaseHelper _local;
//   final NotesApi _remote;
//   final CacheManager _cache;
//
//   @override
//   Future<List<Note>> getNotes() async {
//     // Try cache first
//     final cached = await _cache.getNotes();
//     if (cached != null) return cached;
//
//     // Try remote
//     try {
//       final remote = await _remote.fetchNotes();
//       await _local.saveNotes(remote);
//       await _cache.cacheNotes(remote);
//       return remote;
//     } catch (e) {
//       // Fall back to local
//       return await _local.getNotes();
//     }
//   }
// }
//
// DATA TRANSFORMATION:
// ----------------------
// Repository can transform between layers:
// - API returns JSON (ApiNoteDto)
// - Database uses Map (note.toMap())
// - Domain uses Note model
//
// class NotesRepositoryImpl {
//   Future<List<Note>> getNotes() async {
//     final dtos = await _api.fetchNotes(); // List<ApiNoteDto>
//     return dtos.map((dto) => Note.fromDto(dto)).toList(); // List<Note>
//   }
// }
//
// ERROR HANDLING:
// -----------------
// Repository can wrap errors:
// @override
// Future<List<Note>> getNotes() async {
//   try {
//     return await _databaseHelper.getNotes();
//   } on DatabaseException catch (e) {
//     throw NotesException('Failed to load notes: ${e.message}');
//   }
// }
//
// IMPLEMENTS vs EXTENDS:
// ------------------------
// 'implements NotesRepository'
// - Must implement ALL methods from NotesRepository
// - No inherited implementation
// - True interface implementation
//
// 'extends NotesRepository' (if NotesRepository was abstract class with methods)
// - Inherits implementations
// - Can override selectively
// - IS-A relationship
// =============================================================================
