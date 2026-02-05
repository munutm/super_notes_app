// =============================================================================
// NOTES_PROVIDER.DART - PROVIDER STATE MANAGEMENT
// =============================================================================
// This file implements Provider + ChangeNotifier for notes state management.
// Provider is a simpler alternative to BLoC for state management.
//
// PROVIDER PATTERN OVERVIEW:
// ----------------------------
// Provider + ChangeNotifier = Reactive State Management
//
// 1. ChangeNotifier holds mutable state
// 2. Calls notifyListeners() when state changes
// 3. Provider makes ChangeNotifier accessible in widget tree
// 4. Consumer/context.watch rebuilds on changes
//
// PROVIDER vs BLOC:
// -------------------
// Provider:
// - Simpler, less boilerplate
// - Mutable state (direct updates)
// - Good for smaller apps/features
//
// BLoC:
// - More structure, event-driven
// - Immutable states
// - Better for complex flows, testing
// =============================================================================

// BASIC: flutter/foundation Import
// -----------------------------------
// Contains ChangeNotifier class.
import 'package:flutter/foundation.dart';

import 'package:injectable/injectable.dart';

// ADVANCED: RxDart BehaviorSubject
// -----------------------------------
// BehaviorSubject holds latest value and emits to new subscribers.
// Used for debouncing search similar to BLoC.
import 'package:rxdart/rxdart.dart';

// Repository and models
import '../../../domain/repositories/notes_repository.dart';
import '../../../data/models/note_model.dart';
import '../../../data/datasources/data_export_service.dart';

// =============================================================================
// NotesProvider CLASS
// =============================================================================
// ADVANCED: @injectable
// -----------------------
// New instance per usage (like BLoC, not singleton).
// Each screen gets its own NotesProvider.
@injectable
class NotesProvider extends ChangeNotifier {
  // ===========================================================================
  // DEPENDENCIES
  // ===========================================================================
  // Same dependencies as BLoC - injected via constructor.
  final NotesRepository _repository;
  final DataExportService _exportService;

  // ===========================================================================
  // STATE FIELDS
  // ===========================================================================
  // BASIC: Mutable State in Provider
  // -----------------------------------
  // Unlike BLoC (immutable states), Provider uses mutable fields.
  // '_' prefix = private, access via getters.
  //
  // CHANGES FROM BLOC:
  // - State is fields, not state classes
  // - Updates are direct assignments, not emit()
  // - Must call notifyListeners() after changes

  List<Note> _notes = []; // All notes from database
  List<Note> _filteredNotes = []; // Notes after search filter
  bool _isLoading = false; // Loading indicator flag
  int _batteryLevel = -1; // Device battery level
  String _searchQuery = ''; // Current search text

  // ADVANCED: BehaviorSubject for Debouncing
  // -------------------------------------------
  // RxDart subject for search debouncing.
  // BehaviorSubject emits latest value to new subscribers.
  // Unlike StreamController, it remembers last value.
  final _searchSubject = BehaviorSubject<String>();

  // ===========================================================================
  // CONSTRUCTOR
  // ===========================================================================
  // BASIC: Constructor with Stream Subscription
  // ----------------------------------------------
  // Sets up debounced search listener.
  NotesProvider(this._repository, this._exportService) {
    // ADVANCED: Debounce Setup with RxDart
    // ---------------------------------------
    // Creates pipeline: input → debounce → action
    //
    // _searchSubject.debounceTime(300ms) waits for 300ms pause
    // .listen() executes callback with debounced query
    //
    // This achieves same effect as BLoC's event transformer.
    _searchSubject.debounceTime(const Duration(milliseconds: 300)).listen((
      query,
    ) {
      _searchQuery = query;
      _applyFilter();
    });
  }

  // ===========================================================================
  // GETTERS - PUBLIC API
  // ===========================================================================
  // BASIC: Getters for Private State
  // -----------------------------------
  // Expose state as read-only via getters.
  // UI reads these but can't modify directly.
  //
  // WHY GETTERS:
  // - Encapsulation: control what's exposed
  // - Can add logic later (caching, transformation)
  // - Clearer API than public fields
  List<Note> get notes => _filteredNotes;
  bool get isLoading => _isLoading;
  int get batteryLevel => _batteryLevel;

  // ===========================================================================
  // METHODS - BUSINESS LOGIC
  // ===========================================================================

  // ----- LOAD NOTES -----
  // BASIC: Async Method with notifyListeners
  // ------------------------------------------
  // Pattern: set loading → do work → update data → stop loading
  Future<void> loadNotes() async {
    // 1. Start loading
    _isLoading = true;
    notifyListeners(); // IMPORTANT: Tell listeners state changed

    try {
      // 2. Fetch data
      _notes = await _repository.getNotes();
      _batteryLevel = await _repository.getBatteryLevel();

      // 3. Apply any existing filter
      _applyFilter();
    } catch (e) {
      // Handle error
      print(e);
    } finally {
      // BASIC: finally Block
      // ----------------------
      // Runs whether try succeeds or fails.
      // Perfect for cleanup operations.
      // Here: always stop loading indicator.
      _isLoading = false;
      notifyListeners();
    }
  }

  // ----- SEARCH NOTES -----
  // Just sends query to debounce subject.
  // _applyFilter runs after debounce delay.
  void searchNotes(String query) {
    _searchSubject.add(query);
  }

  // ----- APPLY FILTER -----
  // BASIC: Internal Filter Logic
  // -------------------------------
  // Updates _filteredNotes based on _searchQuery.
  // Called after debounce and after data loads.
  void _applyFilter() {
    if (_searchQuery.isEmpty) {
      _filteredNotes = _notes; // No filter = all notes
    } else {
      // BASIC: List Filtering
      // -----------------------
      // .where() returns matching items.
      // Case-insensitive comparison with toLowerCase().
      _filteredNotes = _notes
          .where(
            (note) =>
                note.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                note.content.toLowerCase().contains(_searchQuery.toLowerCase()),
          )
          .toList();
    }
    notifyListeners(); // Notify UI to rebuild with filtered list
  }

  // ----- ADD NOTE -----
  Future<void> addNote(Note note) async {
    await _repository.addNote(note);
    await loadNotes(); // Refresh list
  }

  // ----- DELETE NOTE -----
  Future<void> deleteNote(String id) async {
    await _repository.deleteNote(id);
    await loadNotes(); // Refresh list
  }

  // ----- EXPORT DATA -----
  Future<void> exportData() async {
    _isLoading = true;
    notifyListeners();

    // logic using Isolate (heavy computation)
    await _exportService.heavyExport(_notes);

    _isLoading = false;
    notifyListeners();
  }

  // ===========================================================================
  // DISPOSE - CLEANUP
  // ===========================================================================
  // BASIC: dispose() Override
  // ---------------------------
  // Called when Provider is removed from widget tree.
  // MUST clean up resources to prevent memory leaks.
  //
  // CLEANUP NEEDED FOR:
  // - Stream subscriptions
  // - StreamControllers/Subjects
  // - AnimationControllers
  // - FocusNodes, TextEditingControllers
  @override
  void dispose() {
    _searchSubject.close(); // Close the stream
    super.dispose(); // Call parent dispose
  }
}

// =============================================================================
// PROVIDER USAGE IN WIDGETS
// =============================================================================
//
// PROVIDING THE PROVIDER:
// -------------------------
// ChangeNotifierProvider(
//   create: (_) => getIt<NotesProvider>()..loadNotes(),
//   child: NotesPage(),
// )
//
// ACCESSING IN WIDGET:
// ----------------------
// 1. context.watch<NotesProvider>()
//    - Rebuilds when notifyListeners() called
//    - Use in build method for reactive data
//
// 2. context.read<NotesProvider>()
//    - Doesn't rebuild, just accesses
//    - Use in callbacks: onPressed: () => context.read<NP>().delete(id)
//
// 3. Consumer<NotesProvider>(
//      builder: (context, provider, child) => Text(provider.notes.length),
//    )
//    - More explicit, rebuilds only this part
//    - child parameter for static parts (optimization)
//
// SELECTORS (Performance):
// --------------------------
// context.select<NotesProvider, int>((p) => p.notes.length)
// - Rebuilds only when selected value changes
// - Not when other state changes
// - Great for performance optimization
//
// TESTING PROVIDER:
// -------------------
// void main() {
//   late NotesProvider provider;
//   late MockNotesRepository mockRepo;
//
//   setUp(() {
//     mockRepo = MockNotesRepository();
//     provider = NotesProvider(mockRepo, MockExportService());
//   });
//
//   test('loadNotes updates notes list', () async {
//     when(() => mockRepo.getNotes()).thenAnswer((_) async => [mockNote]);
//     when(() => mockRepo.getBatteryLevel()).thenAnswer((_) async => 50);
//
//     await provider.loadNotes();
//
//     expect(provider.notes, [mockNote]);
//     expect(provider.isLoading, false);
//   });
// }
// =============================================================================
