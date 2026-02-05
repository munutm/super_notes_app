// =============================================================================
// HOME_PAGE.DART - NAVIGATION HUB
// =============================================================================
// This is the home page that allows users to choose between
// Provider and BLoC implementations of the notes feature.
//
// DEMONSTRATES:
// - StatelessWidget usage
// - GoRouter navigation (context.push)
// - Localization (AppLocalizations)
// - Material 3 widgets (ElevatedButton, Scaffold)
// - Gap package for spacing
// =============================================================================

import 'package:flutter/material.dart';

// ADVANCED: GoRouter Extension
// ------------------------------
// go_router adds extension methods to BuildContext.
// context.push(), context.go(), context.pop()
// These only work when GoRouter is in widget tree (MaterialApp.router).
import 'package:go_router/go_router.dart';

// BASIC: Gap Package
// --------------------
// Simple widget for spacing.
// Gap(20) = SizedBox(height: 20) or SizedBox(width: 20)
// Determines direction based on parent (Column = height, Row = width).
import 'package:gap/gap.dart';

// Localization for translated strings
import '../../l10n/app_localizations.dart';

// =============================================================================
// HomePage CLASS
// =============================================================================
// BASIC: StatelessWidget Review
// --------------------------------
// - No mutable state
// - Rebuilt only when parent rebuilds or config changes
// - Single build() method
// - Use for static UI or presentation-only widgets
class HomePage extends StatelessWidget {
  // Standard const constructor with super.key
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    // ADVANCED: Accessing Localizations
    // ------------------------------------
    // AppLocalizations.of(context) returns the current locale's strings.
    // Returns null if localization delegate isn't set up - hence the !.
    //
    // Generated from .arb files:
    // lib/l10n/app_en.arb - English strings
    // lib/l10n/app_es.arb - Spanish strings
    //
    // The 'generate: true' in pubspec.yaml enables generation.
    final l10n = AppLocalizations.of(context)!;

    // BASIC: Scaffold Widget
    // ------------------------
    // Standard Material page structure.
    // Provides:
    // - AppBar (top)
    // - Body (main content)
    // - FloatingActionButton (bottom right)
    // - BottomNavigationBar (bottom)
    // - Drawer (side menu)
    // - SnackBar support
    return Scaffold(
      // BASIC: AppBar
      // ----------------
      // Top app bar with title and actions.
      // title: displays localized app title
      appBar: AppBar(title: Text(l10n.appTitle)),

      // BASIC: Center Widget
      // -----------------------
      // Centers its child in available space.
      // Simple but commonly used layout widget.
      body: Center(
        // BASIC: Column Widget
        // ----------------------
        // Arranges children vertically.
        // mainAxisAlignment - vertical positioning
        // crossAxisAlignment - horizontal positioning
        child: Column(
          // MainAxisAlignment.center - center children vertically
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // BASIC: Text with Theme TextStyle
            // -----------------------------------
            // Theme.of(context).textTheme provides Material Design text styles.
            // M3 text styles: displayLarge, headlineMedium, bodyLarge, etc.
            // Using theme styles ensures consistency.
            Text(
              "Choose Architecture",
              style: Theme.of(context).textTheme.headlineMedium,
            ),

            // BASIC: Gap for Spacing
            // ------------------------
            // Gap(20) adds 20 logical pixels of space.
            // In Column, it's vertical space.
            // In Row, it's horizontal space.
            // Cleaner than SizedBox(height: 20).
            const Gap(20),

            // PROVIDER BUTTON
            // BASIC: ElevatedButton
            // -----------------------
            // Material 3 elevated button.
            // Has shadow and fills on press.
            // onPressed: callback when tapped
            ElevatedButton(
              // ADVANCED: GoRouter Navigation
              // --------------------------------
              // context.push('/path') pushes route onto navigation stack.
              // User can navigate back with back button/gesture.
              //
              // VS context.go('/path'):
              // - push: Adds to stack (back button works)
              // - go: Replaces entire stack (no back)
              //
              // Arrow function: () => expression
              // Short for: () { return expression; }
              onPressed: () => context.push('/provider'),
              child: Padding(
                // BASIC: Padding Widget
                // -----------------------
                // Adds space around child.
                // EdgeInsets.all(12) = 12px on all sides.
                // Other options:
                // - EdgeInsets.symmetric(horizontal: 12, vertical: 8)
                // - EdgeInsets.only(left: 12, top: 8)
                padding: const EdgeInsets.all(12.0),
                child: Text(l10n.providerMode), // "Provider Mode"
              ),
            ),

            const Gap(10),

            // BLOC BUTTON
            ElevatedButton(
              onPressed: () => context.push('/bloc'),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Text(l10n.blocMode), // "BLoC Mode"
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// WIDGET COMPOSITION PATTERNS
// =============================================================================
//
// COLUMN/ROW LAYOUT:
// --------------------
// Column - vertical layout
// Row - horizontal layout
//
// Both share same properties:
// - mainAxisAlignment: Along main axis (vertical for Column)
// - crossAxisAlignment: Perpendicular axis
// - mainAxisSize: How much space to take (min vs max)
//
// Common mainAxisAlignment values:
// - start: Align to start
// - center: Align to center
// - end: Align to end
// - spaceBetween: Even space between, none at edges
// - spaceAround: Even space around each child
// - spaceEvenly: Even space everywhere
//
// MATERIAL 3 BUTTONS:
// ---------------------
// ElevatedButton - Has shadow, primary action
// FilledButton - Solid fill, primary action
// OutlinedButton - Border only, secondary action
// TextButton - Text only, least emphasis
//
// THEMING BUTTONS:
// ------------------
// ElevatedButton.styleFrom() or Theme.of(context).elevatedButtonTheme
// Can customize: backgroundColor, foregroundColor, shape, padding
//
// Example:
// ElevatedButton.styleFrom(
//   backgroundColor: Colors.deepPurple,
//   foregroundColor: Colors.white,
//   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
// )
// =============================================================================
