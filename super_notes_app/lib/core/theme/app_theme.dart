// =============================================================================
// APP_THEME.DART - MATERIAL 3 THEME CONFIGURATION
// =============================================================================
// This file defines the application's visual theme using Material 3.
// Theming provides consistent visual identity across all widgets.
//
// MATERIAL 3 (YOU) DESIGN:
// --------------------------
// Material 3 is Google's latest design system (2021+), featuring:
// - Dynamic Color based on seed colors
// - Updated typography and shape systems
// - New component designs (FAB, NavigationBar, etc.)
// - Improved motion and elevation systems
// =============================================================================

// BASIC: Flutter Material Import
// --------------------------------
// Contains ThemeData, ColorScheme, Brightness, and all Material widgets.
import 'package:flutter/material.dart';

// ADVANCED: Google Fonts Package
// --------------------------------
// google_fonts provides access to 1000+ Google Fonts at runtime.
// Fonts are downloaded and cached automatically.
// BENEFITS:
// - No need to bundle font files in assets
// - Easy font switching without rebuilding
// - Automatic caching for performance
// USAGE:
// - GoogleFonts.poppins() - Single TextStyle
// - GoogleFonts.poppinsTextTheme() - Complete TextTheme
import 'package:google_fonts/google_fonts.dart';

// =============================================================================
// AppTheme CLASS - CENTRALIZED THEME DEFINITIONS
// =============================================================================
// BASIC: Abstract/Utility Class Pattern
// ---------------------------------------
// This class uses static methods only (no instances created).
// It acts as a namespace for theme-related functions.
// Alternative approaches:
// - Top-level functions: lightTheme() instead of AppTheme.lightTheme
// - const values: AppTheme for immutable theme (less flexible)
class AppTheme {
  // ===========================================================================
  // LIGHT THEME CONFIGURATION
  // ===========================================================================
  // BASIC: Static Getter
  // ----------------------
  // 'static' - Accessed on class, not instance: AppTheme.lightTheme
  // 'get' - Makes it a computed property instead of method: no parentheses needed
  // Benefits of getter:
  // - Called like property: AppTheme.lightTheme
  // - Can compute value dynamically
  // - Can add caching logic later
  static ThemeData get lightTheme {
    // BASIC: ThemeData
    // ------------------
    // ThemeData holds all theme properties for MaterialApp.
    // It's passed to MaterialApp's theme/darkTheme properties.
    // Contains: colors, text styles, shapes, component themes, etc.
    return ThemeData(
      // ADVANCED: useMaterial3 Flag
      // -----------------------------
      // Enables Material 3 (Material You) design system.
      // When true:
      // - Uses updated component styles
      // - ColorScheme becomes the primary color source
      // - Typography uses M3 type scale
      // - Shapes and elevation follow M3 specifications
      // DEFAULT: true in Flutter 3.16+
      useMaterial3: true,

      // ADVANCED: ColorScheme.fromSeed()
      // ----------------------------------
      // Generates a complete color scheme from a single seed color.
      // This is the RECOMMENDED way to create M3 color schemes.
      //
      // HOW IT WORKS:
      // 1. Takes a seed color (Colors.deepPurple)
      // 2. Generates ~25+ color roles (primary, secondary, surface, etc.)
      // 3. Ensures proper contrast ratios for accessibility
      // 4. Creates harmonious color palette using color theory
      //
      // ALTERNATIVE APPROACHES:
      // - ColorScheme.light() - Manual color specification
      // - ColorScheme.fromSwatch() - From MaterialColor
      // - ColorScheme.fromImageProvider() - From image (M3 dynamic color)
      //
      // BRIGHTNESS PARAMETER:
      // - Brightness.light: Light mode colors (dark text on light background)
      // - Brightness.dark: Dark mode colors (light text on dark background)
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.deepPurple, // Primary brand color
        brightness: Brightness.light, // Light mode
      ),

      // ADVANCED: Custom TextTheme with Google Fonts
      // ----------------------------------------------
      // TextTheme defines text styles for different type scales.
      // M3 type scale includes:
      // - displayLarge/Medium/Small (headlines)
      // - headlineLarge/Medium/Small
      // - titleLarge/Medium/Small
      // - bodyLarge/Medium/Small
      // - labelLarge/Medium/Small
      //
      // GoogleFonts.poppinsTextTheme():
      // - Creates complete TextTheme using Poppins font
      // - All 15 type styles get Poppins as fontFamily
      // - Colors are NOT set (inherited from ColorScheme)
      textTheme: GoogleFonts.poppinsTextTheme(),
    );
  }

  // ===========================================================================
  // DARK THEME CONFIGURATION
  // ===========================================================================
  // ADVANCED: Dark Theme Best Practices
  // -------------------------------------
  // Dark themes in M3 have specific requirements:
  // 1. Use Brightness.dark in ColorScheme
  // 2. Surface colors should be dark, not pure black
  // 3. Maintain proper contrast ratios (4.5:1 minimum)
  // 4. Text colors should be light but not pure white
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,

      // Same seed color, different brightness
      // ColorScheme.fromSeed automatically adjusts all colors for dark mode
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.deepPurple,
        brightness: Brightness.dark, // Dark mode
      ),

      // ADVANCED: TextTheme with Base Theme
      // -------------------------------------
      // GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme)
      //
      // This is important! We pass ThemeData.dark().textTheme as base.
      // Without it, text colors would be dark (for light theme).
      //
      // ThemeData.dark().textTheme provides:
      // - White/light text colors appropriate for dark backgrounds
      // - Correct opacity variations for different emphasis levels
      //
      // GoogleFonts then applies Poppins font family while keeping the colors.
      textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme),
    );
  }
}

// =============================================================================
// THEME USAGE IN WIDGETS
// =============================================================================
// BASIC: Accessing Theme in Widgets
// -----------------------------------
// Theme.of(context) - Get current ThemeData
// Theme.of(context).colorScheme.primary - Get primary color
// Theme.of(context).textTheme.bodyLarge - Get text style
//
// EXAMPLES:
// Container(color: Theme.of(context).colorScheme.surface)
// Text('Hello', style: Theme.of(context).textTheme.headlineMedium)
//
// ADVANCED: Extension Methods (Optional Pattern)
// ------------------------------------------------
// extension BuildContextExtensions on BuildContext {
//   ThemeData get theme => Theme.of(this);
//   TextTheme get textTheme => Theme.of(this).textTheme;
//   ColorScheme get colorScheme => Theme.of(this).colorScheme;
// }
// Usage: context.colorScheme.primary (cleaner syntax)
// =============================================================================
