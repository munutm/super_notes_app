// =============================================================================
// NOTES_REPOSITORY.DART - DOMAIN LAYER ABSTRACT INTERFACE
// =============================================================================
// This file defines the abstract NotesRepository interface.
// It's part of the Clean Architecture Domain layer.
//
// CLEAN ARCHITECTURE LAYERS:
// ----------------------------
// 1. Presentation - UI, Widgets, BLoC/Provider
// 2. Domain - Business logic, Use Cases, Repository Interfaces
// 3. Data - Repository Implementations, Data Sources, Models
//
// WHY ABSTRACT REPOSITORIES?
// ----------------------------
// - Dependency Inversion Principle (D in SOLID)
// - High-level modules don't depend on low-level modules
// - Both depend on abstractions (this interface)
// - Easy to swap implementations (SQLite → Firebase)
// - Enables unit testing with mock repositories
//
// THE REPOSITORY PATTERN:
// -------------------------
// Repository abstracts data access.
// Domain layer defines WHAT operations are needed.
// Data layer defines HOW they're implemented.
// =============================================================================

// Model import - Domain layer uses the same models
import '../../data/models/note_model.dart';

// =============================================================================
// NotesRepository ABSTRACT CLASS
// =============================================================================
// BASIC: Abstract Class
// -----------------------
// 'abstract' keyword means:
// - Cannot be instantiated directly (new NotesRepository() = error)
// - Defines methods that subclasses MUST implement
// - Can contain both abstract and concrete methods
//
// ABSTRACT vs INTERFACE:
// ------------------------
// Dart doesn't have 'interface' keyword.
// Every class can be used as interface via 'implements'.
// Abstract classes are typically used for interfaces in Dart.
//
// abstract class = defines contract + optional implementation
// Regular class with implements = must implement all methods
abstract class NotesRepository {
  // ===========================================================================
  // GET ALL NOTES
  // ===========================================================================
  // BASIC: Abstract Method
  // ------------------------
  // Methods without body in abstract class are abstract.
  // Subclasses MUST provide implementation.
  // No 'abstract' keyword needed (implied by lack of body).
  //
  // RETURN TYPE:
  // Future<List<Note>> - Async operation returning list of notes.
  // Most repository operations are async (database I/O).
  Future<List<Note>> getNotes();

  // ===========================================================================
  // ADD A NEW NOTE
  // ===========================================================================
  // Creates a new note in storage.
  // Returns void because we don't need the result.
  // (Some implementations return the created note or its ID)
  Future<void> addNote(Note note);

  // ===========================================================================
  // UPDATE EXISTING NOTE
  // ===========================================================================
  // Modifies an existing note identified by its ID.
  // Note object contains both ID (which note) and new values.
  Future<void> updateNote(Note note);

  // ===========================================================================
  // DELETE A NOTE
  // ===========================================================================
  // Removes note by its ID.
  // Takes ID string instead of full Note because:
  // - Only ID needed for deletion
  // - Caller might not have full Note object
  Future<void> deleteNote(String id);

  // ===========================================================================
  // GET BATTERY LEVEL (NATIVE FEATURE)
  // ===========================================================================
  // Returns device battery level (0-100) or -1 if unavailable.
  // This demonstrates repository can include platform features.
  // In purist Clean Architecture, this might be separate service.
  Future<int> getBatteryLevel();
}

// =============================================================================
// HOW THIS FITS IN CLEAN ARCHITECTURE
// =============================================================================
//
// DEPENDENCY DIRECTION:
// -----------------------
// Presentation → Domain ← Data
//
// - Domain has NO dependencies on other layers
// - Presentation depends on Domain (uses NotesRepository)
// - Data depends on Domain (implements NotesRepository)
//
// THIS FILE LOCATION:
// ---------------------
// lib/domain/repositories/notes_repository.dart
// - In domain layer (not data layer)
// - Contains abstract interface
// - Implementation is in data layer
//
// THE IMPLEMENTATION:
// ---------------------
// lib/data/repositories/notes_repository_impl.dart
// - Implements this NotesRepository interface
// - Contains actual database calls
// - Registered with DI: @LazySingleton(as: NotesRepository)
//
// USAGE IN PRESENTATION:
// ------------------------
// class NotesBloc {
//   final NotesRepository _repository; // Depends on abstraction
//
//   NotesBloc(this._repository); // Injected via DI
//
//   Future<void> loadNotes() {
//     final notes = await _repository.getNotes(); // Uses interface
//   }
// }
//
// BENEFITS:
// ----------
// 1. TESTABILITY
//    class MockNotesRepository implements NotesRepository {
//      // Return test data without real database
//    }
//
// 2. FLEXIBILITY
//    // Easy to switch from SQLite to Firebase:
//    // Just create FirebaseNotesRepository implements NotesRepository
//    // Change DI registration, nothing else changes
//
// 3. SEPARATION OF CONCERNS
//    // BLoC doesn't know about SQLite
//    // Database changes don't affect BLoC code
// =============================================================================
