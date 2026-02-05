// =============================================================================
// INJECTION.DART - DEPENDENCY INJECTION SETUP
// =============================================================================
// This file configures Dependency Injection (DI) using get_it and injectable.
// DI is a design pattern where objects receive their dependencies from external
// sources rather than creating them internally.
//
// BENEFITS OF DEPENDENCY INJECTION:
// ---------------------------------
// 1. Loose Coupling - Classes don't depend on concrete implementations
// 2. Testability - Easy to inject mocks for unit testing
// 3. Maintainability - Change implementations without modifying consumers
// 4. Single Source of Truth - All dependencies defined in one place
// =============================================================================

// BASIC: Package Imports
// -----------------------
// get_it - A simple Service Locator for Dart. It's not true DI but provides
//          similar benefits with simpler setup. Works by registering instances
//          or factories that can be retrieved from anywhere in the app.
//
// injectable - Code generation package that works with get_it. Uses annotations
//              to automatically generate the registration code.
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

// Generated file import - Created by build_runner
// Contains all the actual registrations based on @injectable annotations
import '../../core/di/injection.config.dart';

// =============================================================================
// SERVICE LOCATOR INSTANCE
// =============================================================================
// ADVANCED: GetIt Service Locator Pattern
// -----------------------------------------
// GetIt.instance is a singleton that holds all registered dependencies.
// 'final' means this variable can only be assigned once.
// This 'getIt' variable is the global access point to retrieve dependencies.
//
// USAGE EXAMPLES:
// ---------------
// final repo = getIt<NotesRepository>();  // Get registered instance
// final bloc = getIt<NotesBloc>();        // Get new instance (if factory)
//
// WHY USE SERVICE LOCATOR:
// ------------------------
// - Simpler than constructor injection for deep widget trees
// - No need to pass dependencies through multiple widget layers
// - Easy integration with Flutter widgets
final getIt = GetIt.instance;

// =============================================================================
// INJECTABLE CONFIGURATION
// =============================================================================
// ADVANCED: @InjectableInit Annotation
// --------------------------------------
// This annotation tells the injectable_generator to create initialization code.
// The build_runner command reads this annotation and generates injection.config.dart
//
// ANNOTATION PARAMETERS:
// ----------------------
// initializerName: 'init'
//   - Name of the generated extension method (getIt.init())
//   - Default is 'init', can be customized for multiple modules
//
// preferRelativeImports: true
//   - Use relative imports in generated code (./file.dart vs package:)
//   - Default is true, helps with monorepo setups
//
// asExtension: true
//   - Generates as extension method on GetIt (getIt.init())
//   - If false, generates standalone function
//
// HOW IT WORKS:
// -------------
// 1. Run: flutter pub run build_runner build
// 2. Generator scans for @injectable, @singleton, @lazySingleton annotations
// 3. Creates injection.config.dart with all registrations
// 4. Calling configureDependencies() executes all registrations
@InjectableInit(
  initializerName: 'init', // default
  preferRelativeImports: true, // default
  asExtension: true, // default
)
// BASIC: Function Expression (Arrow Function)
// ---------------------------------------------
// 'void configureDependencies() => getIt.init();'
// This is shorthand for:
// void configureDependencies() { return getIt.init(); }
//
// Arrow syntax (=>) is used for single-expression functions.
// It automatically returns the expression value.
//
// WHEN TO USE ARROW FUNCTIONS:
// ----------------------------
// - Single expression bodies (one line of code)
// - Callbacks: onPressed: () => doSomething()
// - Getters: int get count => _count;
// - Simple transformations: list.map((e) => e.id)
void configureDependencies() => getIt.init();

// =============================================================================
// REGISTRATION TYPES (Referenced in generated injection.config.dart)
// =============================================================================
// ADVANCED: Different Registration Scopes
//
// @injectable                    - Factory (new instance each time)
//   - getIt<MyClass>() creates new instance every call
//   - Use for: Stateful objects like BLoCs, ViewModels
//   - Example: BLoC with fresh state for each screen
//
// @singleton                     - Eager Singleton (created immediately)
//   - Created when configureDependencies() is called
//   - Same instance returned always
//   - Use for: Services that need immediate initialization
//
// @lazySingleton                 - Lazy Singleton (created on first use)
//   - Created only when first requested via getIt<>()
//   - Same instance returned always after creation
//   - Use for: Heavy services, database helpers, API clients
//   - Example: DatabaseHelper, AuthService
//
// @preResolve                    - Async Singleton
//   - Allows async factory methods (with Future)
//   - Must use await getIt.allReady() before runApp()
//   - Use for: Services requiring async initialization
//
// EXAMPLE ANNOTATIONS IN CODEBASE:
// --------------------------------
// @lazySingleton
// class DatabaseHelper { ... }  // One database connection shared
//
// @injectable
// class NotesBloc { ... }       // Fresh BLoC per screen
//
// @LazySingleton(as: NotesRepository)
// class NotesRepositoryImpl implements NotesRepository { ... }
//   // Registers implementation for abstract interface
// =============================================================================
