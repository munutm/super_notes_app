// =============================================================================
// ADD_NOTE_DIALOG.DART - FORM DIALOG WIDGET
// =============================================================================
// This widget shows a dialog for creating new notes.
// Demonstrates form handling, state management in dialogs, and data return.
//
// DIALOG PATTERNS:
// ------------------
// - showDialog() returns Future that resolves when dialog closes
// - Dialog can return data via Navigator.pop(context, data)
// - AlertDialog/Dialog for standard Material dialogs
// - StatefulWidget often needed for form state
// =============================================================================

import 'package:flutter/material.dart';

// BASIC: uuid Package
// ----------------------
// Generates universally unique identifiers.
// v4() generates random UUID: "550e8400-e29b-41d4-a716-446655440000"
// Perfect for database primary keys.
import 'package:uuid/uuid.dart';

// Gap for spacing
import 'package:gap/gap.dart';

// Note model for return type
import '../../../data/models/note_model.dart';

// UUID generator instance
// const because Uuid is immutable
const uuid = Uuid();

// =============================================================================
// AddNoteDialog CLASS
// =============================================================================
// BASIC: StatefulWidget for Forms
// ---------------------------------
// Forms need local state for:
// - TextEditingController values
// - Form validation state
// - Toggle switches, checkboxes
//
// Could use StatelessWidget + form state management, but
// StatefulWidget is simpler for self-contained forms.
class AddNoteDialog extends StatefulWidget {
  const AddNoteDialog({super.key});

  @override
  State<AddNoteDialog> createState() => _AddNoteDialogState();
}

class _AddNoteDialogState extends State<AddNoteDialog> {
  // ===========================================================================
  // CONTROLLERS AND STATE
  // ===========================================================================
  // BASIC: TextEditingController
  // ------------------------------
  // Controls a TextField's text.
  // Can read (.text), write (.text = 'new'), and listen to changes.
  // MUST be disposed to prevent memory leaks.
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();

  // BASIC: Bool State Variable
  // ----------------------------
  // Simple boolean for toggle state.
  // Changed via setState() to trigger rebuild.
  bool _isSecret = false;

  // ===========================================================================
  // DISPOSE - CLEANUP
  // ===========================================================================
  // BASIC: Disposing Controllers
  // ------------------------------
  // TextEditingController uses resources that must be freed.
  // Called when State is removed from tree.
  // CRITICAL: Always dispose controllers!
  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  // ===========================================================================
  // BUILD METHOD
  // ===========================================================================
  @override
  Widget build(BuildContext context) {
    // BASIC: AlertDialog Widget
    // ---------------------------
    // Standard Material dialog with:
    // - title: Header text/widget
    // - content: Body of dialog
    // - actions: Buttons at bottom
    //
    // Alternative: Dialog for custom structure
    // SimpleDialog for option lists
    return AlertDialog(
      title: const Text("Add Note"),

      // BASIC: SingleChildScrollView
      // -------------------------------
      // Makes content scrollable if it overflows.
      // Good practice for dialogs - content may be too tall.
      content: SingleChildScrollView(
        child: Column(
          // BASIC: mainAxisSize.min
          // -------------------------
          // Column takes minimum height needed.
          // Required in dialogs/scrollviews to avoid infinite height error.
          mainAxisSize: MainAxisSize.min,
          children: [
            // TITLE FIELD
            // BASIC: TextField Widget
            // -------------------------
            // Text input with various decorations.
            // controller: Links to TextEditingController
            // decoration: Visual configuration
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: "Title", // Floating label
                hintText: "Enter title", // Placeholder text
              ),
            ),

            const Gap(16),

            // CONTENT FIELD
            TextField(
              controller: _contentController,
              decoration: const InputDecoration(
                labelText: "Content",
                hintText: "Enter content",
              ),
              // BASIC: maxLines Property
              // ---------------------------
              // null = auto-expand as needed
              // 1 = single line (default)
              // N = up to N lines
              // This makes it a text area.
              maxLines: null,
            ),

            const Gap(16),

            // SECRET TOGGLE
            // BASIC: SwitchListTile Widget
            // -------------------------------
            // ListTile with embedded Switch.
            // Combines label + switch in one widget.
            // value: Current boolean state
            // onChanged: Callback when toggled
            SwitchListTile(
              title: const Text("Secret Note"),
              subtitle: const Text("Requires PIN to view"),
              value: _isSecret,
              // BASIC: setState() in Callback
              // --------------------------------
              // setState() tells Flutter to rebuild this widget.
              // Update state variable, then call setState.
              // Or: setState(() { _isSecret = value; })
              onChanged: (value) => setState(() => _isSecret = value),
            ),
          ],
        ),
      ),

      // DIALOG ACTIONS
      // BASIC: Actions in AlertDialog
      // --------------------------------
      // List of buttons at bottom of dialog.
      // Typically Cancel and Confirm.
      actions: [
        // CANCEL BUTTON
        TextButton(
          // BASIC: Navigator.pop()
          // ------------------------
          // Closes current route (dialog in this case).
          // Pop without data = returns null.
          // Pop with data = returns the data.
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancel"),
        ),

        // SAVE BUTTON
        ElevatedButton(
          onPressed: () {
            // BASIC: Validation Check
            // -------------------------
            // Ensure required fields are filled.
            // .trim() removes whitespace from ends.
            // .isEmpty checks if string is empty.
            if (_titleController.text.trim().isEmpty) return;

            // BASIC: Creating Object from Form
            // -----------------------------------
            // Create Note with form values.
            // uuid.v4() generates unique ID.
            // DateTime.now() gets current timestamp.
            final note = Note(
              id: uuid.v4(),
              title: _titleController.text.trim(),
              content: _contentController.text.trim(),
              createdAt: DateTime.now(),
              isSecret: _isSecret,
            );

            // ADVANCED: Navigator.pop with Data
            // ------------------------------------
            // Closes dialog AND returns the Note.
            // The showDialog<Note>() Future resolves with this value.
            //
            // Pattern: Dialog creates data, returns to caller.
            // Caller decides what to do with data.
            Navigator.pop(context, note);
          },
          child: const Text("Save"),
        ),
      ],
    );
  }
}

// =============================================================================
// DIALOG PATTERNS IN FLUTTER
// =============================================================================
//
// SHOWING DIALOGS:
// ------------------
// final result = await showDialog<ReturnType>(
//   context: context,
//   builder: (context) => MyDialog(),
//   barrierDismissible: true, // Tap outside to close
// );
// if (result != null) { /* use result */ }
//
// BOTTOM SHEETS:
// ----------------
// showModalBottomSheet(
//   context: context,
//   builder: (context) => MySheet(),
//   isScrollControlled: true, // Full height control
// );
//
// SNACK BARS (Toasts):
// ----------------------
// ScaffoldMessenger.of(context).showSnackBar(
//   SnackBar(content: Text("Message")),
// );
//
// FORM VALIDATION:
// ------------------
// Form(
//   key: _formKey,
//   child: Column(
//     children: [
//       TextFormField(
//         validator: (value) {
//           if (value?.isEmpty ?? true) return 'Required';
//           return null; // Valid
//         },
//       ),
//       ElevatedButton(
//         onPressed: () {
//           if (_formKey.currentState!.validate()) {
//             // Form is valid, proceed
//           }
//         },
//       ),
//     ],
//   ),
// )
//
// DIALOG ALTERNATIVES:
// ----------------------
// - showDatePicker() - Date selection
// - showTimePicker() - Time selection
// - showModalBottomSheet() - Bottom sliding panel
// - showCupertinoDialog() - iOS style dialog
// =============================================================================
