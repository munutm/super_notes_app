// =============================================================================
// APP_ROUTER.DART - DECLARATIVE NAVIGATION WITH GO_ROUTER
// =============================================================================
// This file configures navigation using GoRouter (Navigator 2.0).
// GoRouter provides declarative, URL-based routing for Flutter apps.
//
// NAVIGATOR 1.0 vs 2.0:
// ----------------------
// Navigator 1.0 (Imperative):
//   Navigator.push(context, MaterialPageRoute(...))
//   - Works well for simple apps
//   - No URL synchronization
//   - Hard to deep link
//
// Navigator 2.0 (Declarative):
//   GoRouter, auto_route, Routemaster
//   - URL-based navigation
//   - Deep linking support
//   - Web browser integration
//   - State-based navigation
// =============================================================================

// ADVANCED: GoRouter Package
// ---------------------------
// go_router is Flutter team's official routing package.
// FEATURES:
// - Simple declarative API
// - Named routes with parameters
// - Nested navigation (ShellRoute)
// - Route guards (redirect)
// - Deep linking
// - Web URL synchronization
import 'package:go_router/go_router.dart';

// Page imports - Screens that routes navigate to
import '../../features/home/home_page.dart';
import '../../features/notes/screens/provider_notes_page.dart';
import '../../features/notes/screens/bloc_notes_page.dart';

// =============================================================================
// ROUTER CONFIGURATION
// =============================================================================
// BASIC: Global Router Instance
// ------------------------------
// 'final' - Can only be assigned once (immutable reference)
// The router is typically created once and passed to MaterialApp.router.
// Making it global allows access from anywhere (e.g., for programmatic navigation).
//
// ADVANCED: GoRouter Constructor Parameters
// -------------------------------------------
// initialLocation - Starting route when app launches ('/')
// routes - List of route definitions
// redirect - Global redirect logic (authentication guards)
// errorBuilder - Widget to show for unknown routes
// refreshListenable - Listenable that triggers route refresh
final GoRouter appRouter = GoRouter(
  // BASIC: Initial Location
  // -------------------------
  // The path shown when app first launches.
  // Must match one of the defined route paths.
  // '/' is conventional for home/root page.
  initialLocation: '/',

  // ===========================================================================
  // ROUTE DEFINITIONS
  // ===========================================================================
  // BASIC: Routes List
  // --------------------
  // Each GoRoute defines a path and its corresponding page builder.
  // Routes are matched in order - first match wins.
  routes: [
    // =========================================================================
    // HOME ROUTE - Root Path
    // =========================================================================
    // BASIC: GoRoute Configuration
    // ------------------------------
    // path: URL path pattern (supports parameters like '/user/:id')
    // builder: Function that returns the widget to display
    //
    // BUILDER PARAMETERS:
    // - context: BuildContext for the route
    // - state: GoRouterState with path parameters, query parameters, extra data
    //
    // CONST WIDGET:
    // const HomePage() - Compile-time constant, better performance
    GoRoute(path: '/', builder: (context, state) => const HomePage()),

    // =========================================================================
    // PROVIDER NOTES ROUTE
    // =========================================================================
    // ADVANCED: Named Routes Pattern
    // --------------------------------
    // Paths like '/provider' create URL segments.
    // These appear in web browser address bar.
    // For complex apps, use named routes:
    //   GoRoute(
    //     path: '/provider',
    //     name: 'providerNotes',  // Route name
    //     builder: ...
    //   )
    // Navigate by name: context.goNamed('providerNotes')
    GoRoute(
      path: '/provider',
      builder: (context, state) => const ProviderNotesPage(),
    ),

    // =========================================================================
    // BLOC NOTES ROUTE
    // =========================================================================
    // Single-line builder for simple cases
    GoRoute(path: '/bloc', builder: (context, state) => const BlocNotesPage()),
  ],
);

// =============================================================================
// NAVIGATION METHODS
// =============================================================================
// BASIC: GoRouter Navigation
// ----------------------------
// Use context extension methods (requires GoRouter in widget tree):
//
// context.go('/path')    - Navigate and replace all routes (like redirect)
// context.push('/path')  - Add to navigation stack (back button works)
// context.pop()          - Go back (remove current route)
// context.replace('/path') - Replace current route
//
// WHEN TO USE EACH:
// ------------------
// go()     - Login -> Home (no back to login)
// push()   - Home -> Details (can go back)
// pop()    - Save button, dismiss dialog
// replace() - Wizard step completion
//
// =============================================================================
// ADVANCED ROUTING FEATURES (Not used here but important)
// =============================================================================
//
// PATH PARAMETERS:
// -----------------
// GoRoute(
//   path: '/note/:id',  // :id is a parameter
//   builder: (context, state) {
//     final noteId = state.pathParameters['id']!;
//     return NoteDetailPage(id: noteId);
//   },
// )
// Navigate: context.push('/note/abc123')
//
// QUERY PARAMETERS:
// ------------------
// Navigate: context.push('/notes?sort=date&filter=secret')
// Access: state.uri.queryParameters['sort']
//
// NESTED ROUTES (ShellRoute):
// ----------------------------
// ShellRoute(
//   builder: (context, state, child) {
//     return ScaffoldWithNavBar(child: child);
//   },
//   routes: [
//     GoRoute(path: '/home', ...),
//     GoRoute(path: '/settings', ...),
//   ],
// )
// Keeps parent widget (nav bar) while child routes change.
//
// REDIRECT GUARDS:
// -----------------
// GoRouter(
//   redirect: (context, state) {
//     final isLoggedIn = authService.isLoggedIn;
//     if (!isLoggedIn && state.matchedLocation != '/login') {
//       return '/login';  // Redirect to login
//     }
//     return null;  // No redirect, continue normally
//   },
// )
//
// EXTRA DATA:
// ------------
// Pass objects without serialization:
// context.push('/details', extra: noteObject);
// Access: state.extra as Note
// NOTE: Extra doesn't persist on web refresh
// =============================================================================
