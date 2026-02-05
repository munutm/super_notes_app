// =============================================================================
// MAIN.DART - APPLICATION ENTRY POINT
// =============================================================================
// This is the root file of the Super Notes Flutter application.
// It demonstrates several fundamental and advanced Flutter concepts.
// =============================================================================

// -----------------------------------------------------------------------------
// IMPORTS - Package Dependencies
// -----------------------------------------------------------------------------
// 'package:flutter/material.dart' - Core Flutter Material Design library
// Contains all the widgets, themes, and Material Design components
import 'package:flutter/material.dart';

// 'package:flutter_localizations/flutter_localizations.dart' - Internationalization
// Provides built-in localization delegates for Material, Widgets, and Cupertino
// Required for multi-language support (i18n/l10n)
import 'package:flutter_localizations/flutter_localizations.dart';

// Local imports - Custom modules from this project
import 'l10n/app_localizations.dart'; // Generated localization strings
import 'core/di/injection.dart'; // Dependency injection setup
import 'core/routes/app_router.dart'; // GoRouter navigation configuration
import 'core/theme/app_theme.dart'; // Custom Material 3 themes
import 'core/lifecycle/app_lifecycle_reactor.dart'; // App lifecycle observer

// -----------------------------------------------------------------------------
// MAIN FUNCTION - Application Entry Point
// -----------------------------------------------------------------------------
// The main() function is where Dart programs begin execution.
// Every Flutter app must have a main() function that calls runApp().
void main() {
  // BASIC: WidgetsFlutterBinding.ensureInitialized()
  // --------------------------------------------
  // This MUST be called before any plugin initialization or async operations
  // in main(). It ensures the Flutter engine is properly initialized.
  // Required when:
  // - Using plugins before runApp()
  // - Calling async methods in main()
  // - Initializing services like Firebase, SharedPreferences, etc.
  WidgetsFlutterBinding.ensureInitialized();

  // ADVANCED: Dependency Injection Configuration
  // ----------------------------------------------
  // Uses get_it + injectable packages for Service Locator pattern.
  // This registers all dependencies defined with @injectable annotations
  // before the app starts, making them available throughout the app.
  // See: core/di/injection.dart for the setup
  configureDependencies();

  // BASIC: runApp() - Starts the Flutter Application
  // --------------------------------------------------
  // runApp() inflates the given widget and attaches it to the screen.
  // The widget passed here becomes the root of the widget tree.
  // 'const' keyword creates a compile-time constant for better performance.
  runApp(const MyApp());
}

// =============================================================================
// MyApp CLASS - ROOT WIDGET
// =============================================================================
// The MyApp class is a StatelessWidget that serves as the application's
// root. It configures the MaterialApp with:
// - Theme configuration (light/dark modes)
// - Navigation (routing)
// - Localization (internationalization)
// - App lifecycle handling
// =============================================================================

// BASIC: StatelessWidget
// -----------------------
// StatelessWidget is used when the widget's UI doesn't depend on mutable state.
// It only has a build() method and rebuilds only when its parent rebuilds
// or when its configuration (constructor parameters) changes.
// Use StatelessWidget when:
// - The widget doesn't need to maintain any internal state
// - All configuration comes from the constructor
// - The UI is purely based on input data
class MyApp extends StatelessWidget {
  // BASIC: Constructor with super.key
  // -----------------------------------
  // 'const' constructor creates immutable widget instances.
  // 'super.key' passes the key parameter to the parent class (StatelessWidget).
  // Keys help Flutter identify widgets for efficient rebuilding.
  const MyApp({super.key});

  // BASIC: @override decorator
  // ---------------------------
  // Indicates this method overrides a method from the parent class.
  // build() is inherited from StatelessWidget and must be implemented.
  @override
  Widget build(BuildContext context) {
    // ADVANCED: MaterialApp.router
    // -----------------------------
    // MaterialApp.router is used with declarative routing (GoRouter, auto_route).
    // Unlike regular MaterialApp which uses Navigator 1.0 (imperative routing),
    // .router variant uses Navigator 2.0 with RouterDelegate and RouteInformationParser.
    // Benefits:
    // - Deep linking support
    // - Web URL synchronization
    // - More predictable navigation state
    return MaterialApp.router(
      // BASIC: title property
      // ----------------------
      // The title displayed in the task switcher (Android) or dock (iOS).
      // Not visible in the app UI itself.
      title: 'Super Notes',

      // ADVANCED: Theme Configuration with Material 3
      // -----------------------------------------------
      // 'theme' - The default light theme for the app
      // 'darkTheme' - Theme to use when device is in dark mode
      // 'themeMode' - Controls which theme to use:
      //   - ThemeMode.system: Follows device settings (recommended)
      //   - ThemeMode.light: Always light mode
      //   - ThemeMode.dark: Always dark mode
      // Material 3 (useMaterial3: true) provides updated design system
      // with dynamic color, new components, and motion system.
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system, // Adaptive theme based on device settings
      // ADVANCED: GoRouter Configuration
      // ----------------------------------
      // routerConfig accepts a GoRouter instance for declarative routing.
      // GoRouter handles:
      // - Route matching and parsing
      // - Navigation with go(), push(), pop()
      // - Nested routes and guards
      // - Web URL handling and deep links
      routerConfig: appRouter,

      // ADVANCED: Localization Delegates
      // ----------------------------------
      // LocalizationsDelegates are factories that produce localized resources.
      // The order matters - more specific delegates should come first.
      //
      // AppLocalizations.delegate - Our custom strings (generated from .arb files)
      // GlobalMaterialLocalizations.delegate - Material widget translations
      // GlobalWidgetsLocalizations.delegate - Core widget translations
      // GlobalCupertinoLocalizations.delegate - iOS-style widget translations
      localizationsDelegates: const [
        AppLocalizations.delegate, // Custom app strings
        GlobalMaterialLocalizations.delegate, // Material (e.g., date picker)
        GlobalWidgetsLocalizations.delegate, // Basic widgets
        GlobalCupertinoLocalizations.delegate, // Cupertino widgets
      ],

      // BASIC: Supported Locales
      // -------------------------
      // List of locales the app supports. First locale is used as fallback.
      // Locale('en') - English, Locale('es') - Spanish
      supportedLocales: const [Locale('en'), Locale('es')],

      // ADVANCED: Builder Pattern for App-Wide Wrappers
      // -------------------------------------------------
      // The builder callback wraps the entire app with additional widgets.
      // Common uses:
      // - Adding global overlays
      // - Wrapping with providers
      // - Adding error boundaries
      // - App lifecycle observation
      // The 'child' parameter is the Navigator/Router widget tree.
      builder: (context, child) {
        // AppLifecycleReactor monitors app lifecycle (foreground/background)
        // and applies visual effects (blur) for privacy protection.
        // 'child ?? const SizedBox.shrink()' - Null safety fallback
        // SizedBox.shrink() creates a zero-sized box as safe default.
        return AppLifecycleReactor(child: child ?? const SizedBox.shrink());
      },
    );
  }
}
