// =============================================================================
// NOTE_MODEL.DART - DATA MODEL WITH EQUATABLE
// =============================================================================
// This file defines the Note data model using Equatable for value comparison.
// Models are data structures that represent entities in your application.
//
// MODEL CLASS RESPONSIBILITIES:
// ------------------------------
// 1. Define data structure (fields)
// 2. Serialize to/from storage format (toMap/fromMap)
// 3. Provide immutable copy method (copyWith)
// 4. Enable value equality (Equatable)
//
// WHY SEPARATE MODELS:
// ----------------------
// - Single source of truth for data shape
// - Reusable across layers (data, domain, presentation)
// - Easy to test in isolation
// - Serialization logic in one place
// =============================================================================

// ADVANCED: Equatable Package
// -----------------------------
// Equatable simplifies value equality in Dart.
// Without Equatable, two objects with same values are NOT equal (==)
// because Dart compares references by default.
//
// PROBLEM WITHOUT EQUATABLE:
// final note1 = Note(id: '1', title: 'Test');
// final note2 = Note(id: '1', title: 'Test');
// print(note1 == note2); // false! Different instances
//
// WITH EQUATABLE:
// print(note1 == note2); // true! Same values
import 'package:equatable/equatable.dart';

// =============================================================================
// Note CLASS
// =============================================================================
// ADVANCED: Extending Equatable
// --------------------------------
// By extending Equatable, we get:
// 1. Value-based equality (== operator)
// 2. Proper hashCode implementation
// 3. Optional toString override
//
// HOW EQUATABLE WORKS:
// - You provide list of properties to compare via 'props' getter
// - Equatable overrides == and hashCode to compare those properties
// - If all props are equal, objects are equal
class Note extends Equatable {
  // ===========================================================================
  // FIELDS
  // ===========================================================================
  // BASIC: Final Fields (Immutability)
  // ------------------------------------
  // 'final' means fields can only be set in constructor.
  // This makes Note immutable - once created, can't change.
  //
  // BENEFITS OF IMMUTABILITY:
  // - Thread-safe (no race conditions)
  // - Predictable (state doesn't change unexpectedly)
  // - Works well with state management (BLoC, Provider)
  // - Enables const constructors

  // Unique identifier for the note (UUID string)
  final String id;

  // Note title - displayed in list view
  final String title;

  // Note content - the actual note text
  final String content;

  // When note was created - used for sorting
  final DateTime createdAt;

  // BASIC: Default Value Field
  // ----------------------------
  // 'isSecret' has default value 'false'.
  // Optional in constructor but still final.
  // Secret notes may require PIN to view.
  final bool isSecret;

  // BASIC: Nullable Field
  // -----------------------
  // 'String?' - Nullable, can be null.
  // Optional signature image path.
  // Nullable because not all notes have signatures.
  final String? signaturePath;

  // ===========================================================================
  // CONSTRUCTOR
  // ===========================================================================
  // BASIC: Const Constructor
  // --------------------------
  // 'const' enables compile-time constant creation.
  // Benefits:
  // - Compile-time verification
  // - Memory optimization (same const = same instance)
  // - Required for const widget constructors
  //
  // NAMED PARAMETERS:
  // -----------------
  // Parameters inside {} are named and optional by default.
  // 'required' makes them mandatory.
  // 'this.fieldName' is shorthand for assigning to field.
  const Note({
    required this.id, // Required: every note needs ID
    required this.title, // Required: every note needs title
    required this.content, // Required: every note needs content
    required this.createdAt, // Required: track creation time
    this.isSecret = false, // Optional: defaults to non-secret
    this.signaturePath, // Optional: nullable, no default
  });

  // ===========================================================================
  // copyWith() - IMMUTABLE UPDATE PATTERN
  // ===========================================================================
  // ADVANCED: CopyWith Pattern
  // ----------------------------
  // Since object is immutable, we can't modify it.
  // Instead, we create a new object with some changed values.
  //
  // USAGE:
  // final updatedNote = note.copyWith(title: 'New Title');
  // // Creates new Note with new title, keeps other values
  //
  // FLUTTER EXAMPLES:
  // ThemeData.copyWith(), TextStyle.copyWith(), etc.
  Note copyWith({
    String? id,
    String? title,
    String? content,
    DateTime? createdAt,
    bool? isSecret,
    String? signaturePath,
  }) {
    // BASIC: Null Coalescing Operator (??)
    // --------------------------------------
    // 'newValue ?? this.value' means:
    // - Use newValue if not null
    // - Otherwise use current value
    //
    // This makes all parameters optional because:
    // - Passed value = use the passed value
    // - null (not passed) = keep existing value
    return Note(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      isSecret: isSecret ?? this.isSecret,
      signaturePath: signaturePath ?? this.signaturePath,
    );
  }

  // ===========================================================================
  // toMap() - SERIALIZATION
  // ===========================================================================
  // BASIC: Converting to Map for Storage
  // --------------------------------------
  // Converts Note to Map<String, dynamic> for:
  // - Database storage (SQLite expects maps)
  // - JSON encoding
  // - API requests
  //
  // Map is key-value structure (like dictionary/object):
  // {'id': 'abc', 'title': 'Hello', ...}
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      // BASIC: DateTime Serialization
      // --------------------------------
      // toIso8601String() converts DateTime to standard string format.
      // Example: '2024-01-15T10:30:00.000'
      // - Sortable (alphabetical order = chronological order)
      // - Parsed back with DateTime.parse()
      // - Universal format (no timezone ambiguity with Z suffix)
      'createdAt': createdAt.toIso8601String(),
      // BASIC: Boolean to Integer (SQLite)
      // -------------------------------------
      // SQLite doesn't have boolean type.
      // Convention: 0 = false, 1 = true
      // Ternary operator: condition ? valueIfTrue : valueIfFalse
      'isSecret': isSecret ? 1 : 0,
      'signaturePath': signaturePath,
    };
  }

  // ===========================================================================
  // fromMap() - DESERIALIZATION
  // ===========================================================================
  // ADVANCED: Factory Constructor
  // --------------------------------
  // Factory constructors can return:
  // - New instance (like regular constructor)
  // - Existing instance (singleton pattern)
  // - Different subtype (factory pattern)
  //
  // Here it creates Note from Map (reverse of toMap).
  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      // BASIC: Map Access
      // -------------------
      // map['key'] gets value for key.
      // Returns dynamic type (need casting for typed fields).
      id: map['id'],
      title: map['title'],
      content: map['content'],
      // DateTime.parse() converts ISO8601 string back to DateTime
      createdAt: DateTime.parse(map['createdAt']),
      // Integer to boolean: 1 = true, anything else = false
      isSecret: map['isSecret'] == 1,
      signaturePath: map['signaturePath'],
    );
  }

  // ===========================================================================
  // props - EQUATABLE REQUIREMENT
  // ===========================================================================
  // ADVANCED: Equatable Props Getter
  // -----------------------------------
  // @override indicates we're implementing Equatable's abstract getter.
  //
  // 'props' returns list of all properties to use for equality.
  // Two Notes are equal if ALL props values are equal.
  //
  // IMPORTANT:
  // - Include ALL fields that define identity
  // - Order doesn't matter
  // - Nullable fields are handled automatically
  //
  // List<Object?> allows nullable items (signaturePath can be null).
  @override
  List<Object?> get props => [
    id,
    title,
    content,
    createdAt,
    isSecret,
    signaturePath,
  ];
}

// =============================================================================
// EQUATABLE DEEP DIVE
// =============================================================================
//
// WITHOUT EQUATABLE (manual implementation):
// -------------------------------------------
// @override
// bool operator ==(Object other) =>
//     identical(this, other) ||
//     other is Note &&
//         runtimeType == other.runtimeType &&
//         id == other.id &&
//         title == other.title &&
//         content == other.content &&
//         createdAt == other.createdAt &&
//         isSecret == other.isSecret &&
//         signaturePath == other.signaturePath;
//
// @override
// int get hashCode =>
//     id.hashCode ^
//     title.hashCode ^
//     content.hashCode ^
//     createdAt.hashCode ^
//     isSecret.hashCode ^
//     signaturePath.hashCode;
//
// Equatable does all this automatically from props list!
//
// EQUATABLE OPTIONS:
// -------------------
// class Note extends Equatable {
//   @override
//   bool get stringify => true; // Enables automatic toString
// }
// // toString() will print: Note(id: abc, title: Hello, ...)
//
// WHY EQUALITY MATTERS:
// ----------------------
// BLoC uses equality to determine if state changed.
// If states are equal, widget doesn't rebuild.
// Without proper equality, every emit causes rebuild.
// =============================================================================
