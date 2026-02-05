// =============================================================================
// PROVIDER_NOTES_PAGE.DART - PROVIDER IMPLEMENTATION UI
// =============================================================================
// This screen demonstrates Provider state management with provider package.
// Parallel implementation to BLoC page - same UI, different state management.
//
// PROVIDER WIDGETS:
// -------------------
// ChangeNotifierProvider - Provides ChangeNotifier to subtree
// Consumer - Rebuilds part of tree on changes
// context.watch<T>() - Watch and rebuild
// context.read<T>() - Access without rebuild
// context.select<T, R>() - Selective watch
// =============================================================================

import 'package:flutter/material.dart';

// BASIC: Provider Package
// -------------------------
// Provider is a wrapper around InheritedWidget.
// Makes state accessible to descendants.
// Works with ChangeNotifier for reactivity.
import 'package:provider/provider.dart';

import '../../../l10n/app_localizations.dart';
import '../../../core/di/injection.dart';

// Provider class and models
import '../../notes/provider/notes_provider.dart';
import '../../notes/widgets/add_note_dialog.dart';
import '../../../data/models/note_model.dart';

// =============================================================================
// ProviderNotesPage - ROOT WIDGET
// =============================================================================
// Same pattern as BLoC: root creates provider, child consumes.
class ProviderNotesPage extends StatelessWidget {
  const ProviderNotesPage({super.key});

  @override
  Widget build(BuildContext context) {
    // ADVANCED: ChangeNotifierProvider
    // -----------------------------------
    // Provides a ChangeNotifier to descendants.
    //
    // LIFECYCLE:
    // - Creates on first build (create callback)
    // - Automatically calls dispose() when removed
    // - Listens to notifyListeners() for rebuilds
    //
    // COMPARISON TO BlocProvider:
    // - Same concept, different state management
    // - create function gets NotesProvider from DI
    // - ..loadNotes() cascade immediately loads data
    return ChangeNotifierProvider(
      create: (_) => getIt<NotesProvider>()..loadNotes(),
      child: const _ProviderNotesView(),
    );
  }
}

// =============================================================================
// _ProviderNotesView - UI IMPLEMENTATION
// =============================================================================
class _ProviderNotesView extends StatelessWidget {
  const _ProviderNotesView();

  @override
  Widget build(BuildContext context) {
    // ADVANCED: context.watch<T>() vs context.read<T>()
    // ----------------------------------------------------
    //
    // context.watch<NotesProvider>():
    // - Returns the provider instance
    // - SUBSCRIBES to changes
    // - Widget REBUILDS when notifyListeners() called
    // - Use in build() for reactive data
    //
    // context.read<NotesProvider>():
    // - Returns the provider instance
    // - Does NOT subscribe
    // - NO rebuilds
    // - Use in onPressed, onTap, callbacks
    //
    // RULE OF THUMB:
    // - Building UI? Use watch()
    // - Calling methods? Use read()
    final provider = context.watch<NotesProvider>();
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.providerMode),
        actions: [
          IconButton(
            icon: const Icon(Icons.file_upload),
            // READ in callback - no subscription needed
            onPressed: () => context.read<NotesProvider>().exportData(),
            tooltip: "Heavy Export (Isolate)",
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: l10n.searchPlaceholder,
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                fillColor: Colors.white,
                filled: true,
              ),
              // Direct method call - provider handles debouncing internally
              onChanged: (val) =>
                  context.read<NotesProvider>().searchNotes(val),
            ),
          ),
        ),
      ),

      // BASIC: Ternary Operator for Conditional UI
      // ---------------------------------------------
      // condition ? widgetIfTrue : widgetIfFalse
      // Cleaner than if-else for simple conditions.
      //
      // PROVIDER STATE ACCESS:
      // Unlike BLoC, Provider uses properties directly (provider.isLoading)
      // instead of checking state type (state is NotesLoading).
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Conditional battery display
                if (provider.batteryLevel > -1)
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(
                      l10n.batteryLevel(provider.batteryLevel),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),

                // Notes list
                Expanded(
                  child: ListView.builder(
                    itemCount: provider.notes.length,
                    itemBuilder: (context, index) {
                      final note = provider.notes[index];
                      return ListTile(
                        leading: note.isSecret
                            ? const Icon(Icons.lock)
                            : const Icon(Icons.note),
                        title: Text(note.title),
                        subtitle: Text(
                          note.content,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: IconButton(
                          // Different color to show this is Provider version
                          icon: const Icon(Icons.delete, color: Colors.red),
                          // Direct method call via context.read()
                          onPressed: () =>
                              context.read<NotesProvider>().deleteNote(note.id),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),

      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final note = await showDialog<Note>(
            context: context,
            builder: (_) => const AddNoteDialog(),
          );
          // Check context validity after async
          if (note != null && context.mounted) {
            context.read<NotesProvider>().addNote(note);
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

// =============================================================================
// PROVIDER PATTERNS COMPARISON
// =============================================================================
//
// ACCESSING PROVIDER:
// ---------------------
// final provider = context.watch<NotesProvider>(); // Subscribe
// final provider = context.read<NotesProvider>();  // No subscribe
//
// SELECTIVE REBUILDS (Performance):
// -----------------------------------
// // Only rebuild when notes count changes
// final count = context.select<NotesProvider, int>((p) => p.notes.length);
//
// CONSUMER WIDGET (Alternative to context.watch):
// -------------------------------------------------
// Consumer<NotesProvider>(
//   builder: (context, provider, child) {
//     return Text(provider.notes.length.toString());
//   },
//   child: ExpensiveWidget(), // child doesn't rebuild
// )
//
// MULTIPLE PROVIDERS:
// ---------------------
// MultiProvider(
//   providers: [
//     ChangeNotifierProvider(create: (_) => NotesProvider()),
//     ChangeNotifierProvider(create: (_) => SettingsProvider()),
//   ],
//   child: MyApp(),
// )
//
// PROVIDER vs BLOC SUMMARY:
// ---------------------------
// PROVIDER:
// - Simpler setup
// - Mutable state (provider.notes = newList)
// - Direct method calls (provider.addNote())
// - Less boilerplate
// - Good for simple to medium apps
//
// BLOC:
// - More structured
// - Immutable states
// - Event-driven (add(AddNote(note)))
// - More testable (event → state)
// - Better for complex apps
// =============================================================================
