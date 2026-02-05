// =============================================================================
// NOTES_BLOC.DART - BLOC STATE MANAGEMENT
// =============================================================================
// This file implements the BLoC (Business Logic Component) pattern for notes.
// BLoC separates business logic from UI, making code testable and reusable.
//
// BLoC PATTERN OVERVIEW:
// ------------------------
// UI → Events → BLoC → States → UI
//
// 1. UI dispatches Events (user actions)
// 2. BLoC receives Events and processes them
// 3. BLoC emits States (data/loading/error)
// 4. UI rebuilds based on new States
//
// BENEFITS OF BLOC:
// ------------------
// - Clear separation: UI doesn't know HOW things happen
// - Testable: Test BLoC logic without UI
// - Predictable: Same event + same state = same output
// - Traceable: Easy to debug event→state flow
// =============================================================================

// ADVANCED: flutter_bloc Package
// ---------------------------------
// Provides both core BLoC classes (Bloc, Emitter) and Flutter widgets.
// flutter_bloc re-exports 'bloc' package, so we only need this import.
// Contains: BlocProvider, BlocBuilder, BlocConsumer, etc.
import 'package:flutter_bloc/flutter_bloc.dart';

// Equatable for state/event equality comparison
import 'package:equatable/equatable.dart';

import 'package:injectable/injectable.dart';

// ADVANCED: RxDart for Event Transformation
// -------------------------------------------
// RxDart extends Dart Streams with ReactiveX operators.
// Used here for debouncing search events.
// debounceTime delays emission until pause in events.
import 'package:rxdart/rxdart.dart';

// Repository and models for data access
import '../../../domain/repositories/notes_repository.dart';
import '../../../data/models/note_model.dart';
import '../../../data/datasources/data_export_service.dart';

// =============================================================================
// EVENTS - WHAT CAN HAPPEN
// =============================================================================
// BASIC: Event Classes
// ----------------------
// Events represent user actions or external triggers.
// Naming convention: <Action><Subject> (LoadNotes, AddNote, SearchNotes)
//
// All events extend a base class for type safety.
// Events are typically immutable and contain only input data.

// BASE EVENT CLASS
// BASIC: Abstract Sealed Class Pattern
// ---------------------------------------
// NotesEvent is the parent for all note-related events.
// Extending Equatable enables value comparison.
abstract class NotesEvent extends Equatable {
  // Const constructor for compile-time constants
  const NotesEvent();

  // Default props implementation (can be overridden by subclasses)
  @override
  List<Object> get props => [];
}

// LOAD NOTES EVENT
// Trigger: Screen opens, pull-to-refresh
// Data: None - just loads all notes
class LoadNotes extends NotesEvent {}

// SEARCH NOTES EVENT
// Trigger: User types in search field
// Data: Search query string
class SearchNotes extends NotesEvent {
  final String query;

  // BASIC: Passing Data to Events
  // --------------------------------
  // Events carry the data needed to process them.
  // Here, SearchNotes carries the search query.
  const SearchNotes(this.query);

  // BASIC: Props for Equality
  // ---------------------------
  // Include props for Equatable comparison.
  // Two SearchNotes with same query are equal.
  // This affects BLoC's event deduplication.
  @override
  List<Object> get props => [query];
}

// ADD NOTE EVENT
// Trigger: User saves new note
// Data: Complete Note object
class AddNote extends NotesEvent {
  final Note note;
  const AddNote(this.note);

  @override
  List<Object> get props => [note];
}

// DELETE NOTE EVENT
// Trigger: User deletes a note
// Data: Note ID (not full object since we only need ID)
class DeleteNote extends NotesEvent {
  final String id;
  const DeleteNote(this.id);

  @override
  List<Object> get props => [id];
}

// EXPORT NOTES EVENT
// Trigger: User taps export button
// Data: None - exports all notes
class ExportNotes extends NotesEvent {}

// =============================================================================
// STATES - WHAT UI CAN SHOW
// =============================================================================
// BASIC: State Classes
// ----------------------
// States represent the current situation of the feature.
// UI checks state type and displays accordingly.
//
// IMPORTANT: States should be immutable.
// Create new state for changes, never mutate existing.

// BASE STATE CLASS
abstract class NotesState extends Equatable {
  const NotesState();

  @override
  List<Object> get props => [];
}

// INITIAL STATE
// When BLoC is first created, before any data is loaded.
// UI typically shows empty state or nothing.
class NotesInitial extends NotesState {}

// LOADING STATE
// While data is being fetched.
// UI shows loading indicator (CircularProgressIndicator).
class NotesLoading extends NotesState {}

// LOADED STATE
// Data successfully loaded.
// Contains the actual data to display.
class NotesLoaded extends NotesState {
  final List<Note> notes; // The notes to display
  final int batteryLevel; // Device battery (demo feature)

  const NotesLoaded(this.notes, this.batteryLevel);

  // ADVANCED: Props for State Equality
  // ------------------------------------
  // BLoC uses equality to decide if state changed.
  // If new state == old state, widget doesn't rebuild.
  // This optimizes performance by preventing unnecessary rebuilds.
  @override
  List<Object> get props => [notes, batteryLevel];
}

// ERROR STATE
// Something went wrong.
// UI shows error message with optional retry.
class NotesError extends NotesState {
  final String message;
  const NotesError(this.message);

  @override
  List<Object> get props => [message];
}

// EXPORTING STATE
// While heavy export operation is running.
// Separate from NotesLoading for specific UI.
class NotesExporting extends NotesState {} // Specific state for export op

// EXPORT SUCCESS STATE
// Export completed successfully.
// Shows success message with export info.
class NotesExportSuccess extends NotesState {
  final String path; // Info about the export
  const NotesExportSuccess(this.path);
}

// =============================================================================
// BLOC CLASS - THE BUSINESS LOGIC
// =============================================================================
// ADVANCED: @injectable Annotation
// -----------------------------------
// @injectable (not @singleton) means new instance each time.
// BLoCs are typically created per screen, not shared globally.
// Each screen gets fresh BLoC with fresh state.
@injectable
class NotesBloc extends Bloc<NotesEvent, NotesState> {
  // Dependencies injected via constructor (testable!)
  final NotesRepository _repository;
  final DataExportService _exportService;

  // ===========================================================================
  // CONSTRUCTOR - EVENT HANDLER REGISTRATION
  // ===========================================================================
  // ADVANCED: BLoC Constructor Pattern
  // -------------------------------------
  // 1. Call super with initial state
  // 2. Register event handlers using on<EventType>()
  // 3. Optionally add event transformers
  NotesBloc(this._repository, this._exportService) : super(NotesInitial()) {
    // BASIC: on<Event>() - Register Event Handler
    // ----------------------------------------------
    // Each event type gets its own handler.
    // Handler receives event and emitter.
    // Emitter is used to emit new states.
    on<LoadNotes>(_onLoadNotes);
    on<AddNote>(_onAddNote);
    on<DeleteNote>(_onDeleteNote);
    on<ExportNotes>(_onExportNotes);

    // ADVANCED: Event Transformer with RxDart
    // ------------------------------------------
    // Transformers modify how events are processed.
    // Common transformers:
    // - debounceTime: Wait for pause before processing
    // - throttle: Limit frequency
    // - distinct: Skip duplicate events
    //
    // The transformer function receives event stream and mapper.
    // It returns transformed stream.
    on<SearchNotes>(
      _onSearchNotes,
      transformer: (events, mapper) {
        // ADVANCED: Debouncing Search
        // ------------------------------
        // debounceTime waits until user stops typing.
        // Only then processes the last SearchNotes event.
        // Prevents API call for every keystroke.
        //
        // 300ms is typical debounce duration.
        // User types: "h" "e" "l" "l" "o" (within 300ms each)
        // Only "hello" search is executed.
        return events
            .debounceTime(const Duration(milliseconds: 300))
            .asyncExpand(mapper);
      },
    );
  }

  // ===========================================================================
  // EVENT HANDLERS
  // ===========================================================================
  // BASIC: Event Handler Signature
  // --------------------------------
  // Future<void> _onEventName(Event event, Emitter<State> emit)
  // - event: The event dispatched
  // - emit: Function to emit new states
  //
  // IMPORTANT: emit() is not async!
  // Don't await emit(), it's synchronous.

  // ----- LOAD NOTES HANDLER -----
  Future<void> _onLoadNotes(LoadNotes event, Emitter<NotesState> emit) async {
    // 1. Emit loading state
    // UI sees this and shows spinner.
    emit(NotesLoading());

    try {
      // 2. Fetch data (async operations)
      final notes = await _repository.getNotes();
      final battery = await _repository.getBatteryLevel();

      // 3. Emit loaded state with data
      // UI rebuilds and shows notes list.
      emit(NotesLoaded(notes, battery));
    } catch (e) {
      // 4. Emit error state on failure
      emit(NotesError(e.toString()));
    }
  }

  // ----- SEARCH NOTES HANDLER -----
  // ADVANCED: Debounced Search Implementation
  // -------------------------------------------
  // This handler is called after debounce (300ms after last keystroke).
  Future<void> _onSearchNotes(
    SearchNotes event,
    Emitter<NotesState> emit,
  ) async {
    // For simplicity, we just filter existing loaded state if possible,
    // or re-fetch with query if API supported it.
    // Here we re-fetch all and filter locally for simplicity,
    // or arguably we should emit Loading then Loaded with filtered list.
    // Let's assume we maintain full list in a property or we re-query DB.
    // Let's just re-fetch and filter in memory for now.

    try {
      // Fetch all notes
      final allNotes = await _repository.getNotes();

      // BASIC: Collection Filtering
      // ------------------------------
      // .where() returns iterable of items matching condition.
      // .toList() converts to List.
      final filtered = allNotes
          .where(
            (note) =>
                note.title.toLowerCase().contains(event.query.toLowerCase()) ||
                note.content.toLowerCase().contains(event.query.toLowerCase()),
          )
          .toList();

      final battery = await _repository.getBatteryLevel();
      emit(NotesLoaded(filtered, battery));
    } catch (e) {
      emit(NotesError(e.toString()));
    }
  }

  // ----- ADD NOTE HANDLER -----
  Future<void> _onAddNote(AddNote event, Emitter<NotesState> emit) async {
    // 1. Add to repository
    await _repository.addNote(event.note);

    // ADVANCED: Chaining Events
    // ---------------------------
    // add(event) dispatches another event to this BLoC.
    // After adding note, we trigger LoadNotes to refresh list.
    // Alternative: Update state directly without reload.
    add(LoadNotes());
  }

  // ----- DELETE NOTE HANDLER -----
  Future<void> _onDeleteNote(DeleteNote event, Emitter<NotesState> emit) async {
    await _repository.deleteNote(event.id);
    add(LoadNotes()); // Refresh after deletion
  }

  // ----- EXPORT NOTES HANDLER -----
  Future<void> _onExportNotes(
    ExportNotes event,
    Emitter<NotesState> emit,
  ) async {
    // Keep current state but maybe show overlay? Or emit Exporting
    emit(NotesExporting());

    try {
      final notes = await _repository.getNotes();

      // Call heavy export (runs in Isolate)
      final result = await _exportService.heavyExport(notes);

      // Show success with info
      emit(NotesExportSuccess("Exported ${result.length} chars"));

      // Return to normal view
      add(LoadNotes()); // Reset to view
    } catch (e) {
      emit(NotesError(e.toString()));
    }
  }
}

// =============================================================================
// BLOC ADVANCED TOPICS
// =============================================================================
//
// EVENT TRANSFORMERS:
// ---------------------
// concurrent() - Process events in parallel (default)
// sequential() - Process one at a time, queue others
// droppable()  - Drop new events while processing current
// restartable() - Cancel current, start new (good for search)
//
// Example with restartable:
// on<SearchNotes>(
//   _onSearchNotes,
//   transformer: restartable(),
// );
//
// BLOC OBSERVER:
// ----------------
// Global observation for logging/analytics:
// class MyBlocObserver extends BlocObserver {
//   @override
//   void onEvent(Bloc bloc, Object? event) {
//     super.onEvent(bloc, event);
//     print('Event: $event');
//   }
//
//   @override
//   void onTransition(Bloc bloc, Transition transition) {
//     super.onTransition(bloc, transition);
//     print('${transition.currentState} → ${transition.nextState}');
//   }
//
//   @override
//   void onError(BlocBase bloc, Object error, StackTrace stackTrace) {
//     print('Error in ${bloc.runtimeType}: $error');
//     super.onError(bloc, error, stackTrace);
//   }
// }
// // In main.dart:
// Bloc.observer = MyBlocObserver();
//
// TESTING BLOC:
// ---------------
// void main() {
//   late NotesBloc bloc;
//   late MockNotesRepository mockRepo;
//
//   setUp(() {
//     mockRepo = MockNotesRepository();
//     bloc = NotesBloc(mockRepo, MockExportService());
//   });
//
//   blocTest<NotesBloc, NotesState>(
//     'emits [Loading, Loaded] when LoadNotes is added',
//     build: () {
//       when(() => mockRepo.getNotes()).thenAnswer((_) async => []);
//       when(() => mockRepo.getBatteryLevel()).thenAnswer((_) async => 50);
//       return bloc;
//     },
//     act: (bloc) => bloc.add(LoadNotes()),
//     expect: () => [
//       NotesLoading(),
//       NotesLoaded([], 50),
//     ],
//   );
// }
// =============================================================================
