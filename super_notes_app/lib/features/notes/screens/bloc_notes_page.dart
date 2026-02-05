// =============================================================================
// BLOC_NOTES_PAGE.DART - BLOC IMPLEMENTATION UI
// =============================================================================
// This screen demonstrates BLoC state management with flutter_bloc widgets.
// It shows how to connect BLoC to UI using BlocProvider and BlocConsumer.
//
// FLUTTER_BLOC WIDGETS:
// -----------------------
// BlocProvider - Provides BLoC to widget subtree
// BlocBuilder - Rebuilds UI based on state
// BlocListener - Reacts to state (no rebuild, for side effects)
// BlocConsumer - Combines Builder + Listener
// BlocSelector - Rebuild only when selected part changes
// =============================================================================

import 'package:flutter/material.dart';

// ADVANCED: flutter_bloc Package
// ---------------------------------
// Provides Flutter-specific BLoC integration widgets.
// BlocProvider, BlocBuilder, BlocConsumer, etc.
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../l10n/app_localizations.dart';
import '../../../core/di/injection.dart';

// BLoC and related classes
import '../../notes/bloc/notes_bloc.dart';
import '../../notes/widgets/add_note_dialog.dart';
import '../../../data/models/note_model.dart';

// =============================================================================
// BlocNotesPage - ROOT WIDGET
// =============================================================================
// BASIC: Separation of Concerns Pattern
// ----------------------------------------
// BlocNotesPage creates/provides the BLoC.
// _BlocNotesView consumes and displays.
// This separation keeps creation logic separate from UI logic.
class BlocNotesPage extends StatelessWidget {
  const BlocNotesPage({super.key});

  @override
  Widget build(BuildContext context) {
    // ADVANCED: BlocProvider Widget
    // --------------------------------
    // Makes a BLoC available to all descendants.
    //
    // PARAMETERS:
    // - create: Factory function that creates the BLoC
    // - child: Widget tree that can access the BLoC
    //
    // BlocProvider manages BLoC lifecycle:
    // - Creates on first build
    // - Closes (disposes) when removed from tree
    //
    // GETTING BLOC FROM DI:
    // getIt<NotesBloc>() retrieves new NotesBloc instance
    // ..add(LoadNotes()) immediately dispatches LoadNotes event
    // '..' is cascade operator (call method on same object)
    return BlocProvider(
      create: (_) => getIt<NotesBloc>()..add(LoadNotes()),
      child: const _BlocNotesView(),
    );
  }
}

// =============================================================================
// _BlocNotesView - UI IMPLEMENTATION
// =============================================================================
// BASIC: Private Widget Class
// ------------------------------
// Underscore prefix makes widget private to this file.
// Good practice for internal implementation widgets.
class _BlocNotesView extends StatelessWidget {
  const _BlocNotesView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.blocMode),

        // BASIC: AppBar Actions
        // -----------------------
        // Actions appear on right side of app bar.
        // Typically icon buttons.
        actions: [
          IconButton(
            icon: const Icon(Icons.file_upload),
            // ADVANCED: context.read<BLoC>()
            // ---------------------------------
            // Gets BLoC instance without listening.
            // Use in callbacks (onPressed, onTap).
            // NEVER use context.watch() in callbacks!
            //
            // .add() dispatches event to BLoC.
            onPressed: () => context.read<NotesBloc>().add(ExportNotes()),
            tooltip: "Heavy Export (Isolate)",
          ),
        ],

        // ADVANCED: AppBar bottom (PreferredSize)
        // -----------------------------------------
        // Creates area below AppBar title.
        // Used for: tabs, search fields, filters.
        // PreferredSize specifies the height.
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            // SEARCH FIELD
            child: TextField(
              decoration: InputDecoration(
                hintText: l10n.searchPlaceholder,
                prefixIcon: const Icon(Icons.search),
                // BASIC: InputDecoration
                // ------------------------
                // Configures TextField appearance.
                // - hintText: Placeholder text
                // - prefixIcon: Icon on left
                // - border: Border shape
                // - fillColor/filled: Background color
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                fillColor: Colors.white,
                filled: true,
              ),
              // ADVANCED: Dispatching Events on Change
              // -----------------------------------------
              // Each keystroke dispatches SearchNotes event.
              // BLoC's debounce transformer delays processing.
              // Result: Search happens 300ms after user stops typing.
              onChanged: (val) =>
                  context.read<NotesBloc>().add(SearchNotes(val)),
            ),
          ),
        ),
      ),

      // ADVANCED: BlocConsumer Widget
      // --------------------------------
      // Combines BlocBuilder + BlocListener.
      //
      // listener: Called on every state change.
      //   - For side effects: SnackBars, navigation, dialogs
      //   - Doesn't rebuild UI
      //
      // builder: Called to build UI.
      //   - Returns widget based on current state
      //   - Rebuilds on state change
      //
      // WHEN TO USE EACH:
      // - BlocBuilder: Just need UI updates
      // - BlocListener: Just need side effects
      // - BlocConsumer: Need both (most common)
      body: BlocConsumer<NotesBloc, NotesState>(
        // LISTENER - Side Effects
        listener: (context, state) {
          // BASIC: State Type Checking
          // ----------------------------
          // 'state is NotesError' checks runtime type.
          // Pattern for handling different states.
          if (state is NotesError) {
            // BASIC: SnackBar for Messages
            // ------------------------------
            // Shows temporary message at bottom.
            // ScaffoldMessenger manages SnackBars.
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
          }
          if (state is NotesExportSuccess) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.path)));
          }
        },

        // BUILDER - UI Construction
        builder: (context, state) {
          // LOADING STATE
          if (state is NotesLoading || state is NotesExporting) {
            // BASIC: CircularProgressIndicator
            // -----------------------------------
            // Standard Material loading spinner.
            // Shows during async operations.
            return const Center(child: CircularProgressIndicator());
          }

          // LOADED STATE
          if (state is NotesLoaded) {
            return Column(
              children: [
                // CONDITIONAL BATTERY DISPLAY
                // Using if-statement for conditional widget
                if (state.batteryLevel > -1)
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    // ADVANCED: Localized String with Parameter
                    // ---------------------------------------------
                    // l10n.batteryLevel(state.batteryLevel)
                    // Returns: "Battery Level: 85%"
                    // Parameter substitution handled by intl.
                    child: Text(
                      l10n.batteryLevel(state.batteryLevel),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),

                // NOTES LIST
                // BASIC: Expanded Widget
                // ------------------------
                // Takes remaining space in Column/Row.
                // ListView needs bounded height - Expanded provides it.
                Expanded(
                  // BASIC: ListView.builder
                  // -------------------------
                  // Lazily builds items as they scroll into view.
                  // Efficient for long lists (vs ListView with all children).
                  //
                  // PARAMETERS:
                  // - itemCount: Total number of items
                  // - itemBuilder: Function that builds each item
                  child: ListView.builder(
                    itemCount: state.notes.length,
                    itemBuilder: (context, index) {
                      final note = state.notes[index];
                      // BASIC: ListTile Widget
                      // ------------------------
                      // Standard list item with:
                      // - leading: Icon/avatar on left
                      // - title: Main text
                      // - subtitle: Secondary text
                      // - trailing: Widget on right
                      return ListTile(
                        // Conditional icon based on secret status
                        leading: note.isSecret
                            ? const Icon(Icons.lock)
                            : const Icon(Icons.note),
                        title: Text(note.title),
                        subtitle: Text(
                          note.content,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis, // ... for overflow
                        ),
                        trailing: IconButton(
                          icon: const Icon(
                            Icons.delete,
                            color: Colors.deepPurple,
                          ),
                          // Delete dispatches DeleteNote event
                          onPressed: () => context.read<NotesBloc>().add(
                            DeleteNote(note.id),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          }

          // DEFAULT/INITIAL STATE
          return const Center(child: Text("Start adding notes!"));
        },
      ),

      // FLOATING ACTION BUTTON
      // BASIC: FAB Widget
      // -------------------
      // Primary action button floating above content.
      // Material 3 updated design with shadow.
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          // ADVANCED: Dialog Pattern
          // ---------------------------
          // showDialog returns Future that completes when dialog closes.
          // Dialog returns data via Navigator.pop(context, data).
          // Generic type <Note> specifies expected return type.
          final note = await showDialog<Note>(
            context: context,
            builder: (_) => const AddNoteDialog(),
          );

          // ADVANCED: context.mounted Check
          // ---------------------------------
          // After async gap, context might be invalid (widget disposed).
          // context.mounted checks if widget is still in tree.
          // ALWAYS check before using context after await!
          if (note != null && context.mounted) {
            context.read<NotesBloc>().add(AddNote(note));
          }
        },
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }
}

// =============================================================================
// BLOC UI PATTERNS SUMMARY
// =============================================================================
//
// PROVIDING BLOC:
// -----------------
// BlocProvider(
//   create: (context) => MyBloc(),
//   child: MyWidget(),
// )
//
// ACCESSING BLOC:
// -----------------
// context.read<MyBloc>()    - For callbacks, no rebuild
// context.watch<MyBloc>()   - For build, rebuilds on change
// context.select<MyBloc, int>((b) => b.state.count) - Selective rebuild
//
// BUILDING UI:
// --------------
// BlocBuilder<MyBloc, MyState>(
//   builder: (context, state) => Widget(),
// )
//
// SIDE EFFECTS:
// ---------------
// BlocListener<MyBloc, MyState>(
//   listener: (context, state) => showSnackBar(),
//   child: Widget(),
// )
//
// BOTH:
// -------
// BlocConsumer<MyBloc, MyState>(
//   listener: (context, state) => showSnackBar(),
//   builder: (context, state) => Widget(),
// )
// =============================================================================
