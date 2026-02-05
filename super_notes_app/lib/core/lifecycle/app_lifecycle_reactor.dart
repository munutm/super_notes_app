// =============================================================================
// APP_LIFECYCLE_REACTOR.DART - APPLICATION LIFECYCLE MANAGEMENT
// =============================================================================
// This widget monitors the application lifecycle and provides privacy protection
// by blurring the screen when the app goes to background (app switcher view).
//
// APP LIFECYCLE STATES:
// ----------------------
// resumed   - App is visible and responding to user input (foreground)
// inactive  - App is visible but not responding (phone call, app switcher)
// paused    - App is not visible (minimized/background)
// detached  - App is still hosted but detached from views (iOS lifecycle)
// hidden    - App is hidden (added in Flutter 3.13)
//
// USE CASES:
// -----------
// - Pause video/audio when app goes to background
// - Save data when app is paused
// - Privacy blur for sensitive apps (banking, notes)
// - Refresh data when app resumes
// - Stop timers/animations when not visible
// =============================================================================

// BASIC: dart:ui Import
// -----------------------
// dart:ui is Flutter's low-level graphics library.
// ImageFilter is used for blur effects.
import 'dart:ui';

import 'package:flutter/material.dart';

// =============================================================================
// AppLifecycleReactor WIDGET
// =============================================================================
// BASIC: StatefulWidget
// -----------------------
// StatefulWidget is used when widget needs mutable state.
// It consists of two classes:
// 1. StatefulWidget subclass (immutable configuration)
// 2. State subclass (mutable state that can change over time)
//
// STATE LIFECYCLE:
// -----------------
// createState() -> initState() -> build() -> ... -> dispose()
//
// STATEFULWIDGET vs STATELESSWIDGET:
// ------------------------------------
// StatelessWidget: No internal state, only depends on constructor args
// StatefulWidget: Has internal state that can change, triggers rebuilds
class AppLifecycleReactor extends StatefulWidget {
  // BASIC: Final Field
  // --------------------
  // 'final' means child can only be set once (in constructor).
  // This is the widget tree that will be wrapped with lifecycle behavior.
  final Widget child;

  // BASIC: Required Named Parameter
  // ---------------------------------
  // 'required' - Must be provided when creating widget
  // Named parameter with {} braces for clarity
  const AppLifecycleReactor({super.key, required this.child});

  // BASIC: createState()
  // ----------------------
  // Factory method that creates the mutable State object.
  // Called once when widget is inserted into tree.
  // The generic type <AppLifecycleReactor> links State to its widget.
  @override
  State<AppLifecycleReactor> createState() => _AppLifecycleReactorState();
}

// =============================================================================
// STATE CLASS WITH LIFECYCLE OBSERVER
// =============================================================================
// ADVANCED: WidgetsBindingObserver Mixin
// ----------------------------------------
// Mixin that allows listening to app-wide events:
// - didChangeAppLifecycleState() - Lifecycle changes
// - didChangeMetrics() - Screen size/orientation changes
// - didChangePlatformBrightness() - Light/dark mode changes
// - didChangeLocales() - System locale changes
//
// MIXIN SYNTAX: 'with WidgetsBindingObserver'
// Mixins add functionality to a class without inheritance.
// Difference from inheritance:
// - Can use multiple mixins (class A with B, C, D)
// - Doesn't create is-a relationship
// - Adds methods/properties to existing class
class _AppLifecycleReactorState extends State<AppLifecycleReactor>
    with WidgetsBindingObserver {
  // BASIC: Private State Variable
  // -------------------------------
  // '_shouldBlur' controls whether blur effect is shown.
  // Underscore (_) makes it private to this library.
  // This is the mutable state that triggers rebuilds.
  bool _shouldBlur = false;

  // ===========================================================================
  // INITSTATE - INITIALIZATION CALLBACK
  // ===========================================================================
  // BASIC: initState()
  // --------------------
  // Called once when State is created (before first build).
  // Use for:
  // - Registering listeners
  // - Initializing controllers
  // - One-time setup
  //
  // RULES:
  // - Must call super.initState() first
  // - Cannot call setState() here (use WidgetsBinding.addPostFrameCallback)
  // - Cannot access inherited widgets (context not fully available)
  @override
  void initState() {
    super.initState();

    // ADVANCED: Registering Observer
    // --------------------------------
    // WidgetsBinding.instance is the glue between Flutter and platform.
    // addObserver registers this State to receive lifecycle callbacks.
    // IMPORTANT: Must remove observer in dispose() to prevent memory leaks.
    WidgetsBinding.instance.addObserver(this);
  }

  // ===========================================================================
  // DISPOSE - CLEANUP CALLBACK
  // ===========================================================================
  // BASIC: dispose()
  // ------------------
  // Called when State is permanently removed from tree.
  // Use for:
  // - Removing listeners/observers
  // - Closing streams/controllers
  // - Canceling subscriptions
  // - Releasing resources
  //
  // RULES:
  // - Must call super.dispose() last
  // - Never call setState() here
  // - Widget won't rebuild after dispose
  @override
  void dispose() {
    // Remove observer to prevent memory leaks and callbacks on disposed state
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // ===========================================================================
  // LIFECYCLE STATE CHANGE CALLBACK
  // ===========================================================================
  // ADVANCED: didChangeAppLifecycleState()
  // ----------------------------------------
  // Called when app lifecycle state changes.
  // This is the WidgetsBindingObserver callback we're using.
  //
  // STATE TRANSITIONS:
  // -------------------
  // App launch: -> resumed
  // Home button: resumed -> inactive -> paused
  // Return to app: paused -> inactive -> resumed
  // App switcher: resumed -> inactive
  // Select other app: inactive -> paused
  // Return from switcher: inactive -> resumed
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // BASIC: setState()
    // -------------------
    // Notifies Flutter that state has changed and widget needs rebuild.
    // ALWAYS wrap state changes in setState() for StatefulWidget.
    //
    // HOW IT WORKS:
    // 1. Execute callback (update _shouldBlur)
    // 2. Mark widget as dirty (needs rebuild)
    // 3. Schedule build() to be called
    //
    // BEST PRACTICES:
    // - Keep setState() callback minimal
    // - Don't do heavy computation inside
    // - Update only the changed values
    setState(() {
      // Blur when app is in app switcher (inactive) or minimized (paused)
      // This provides privacy - sensitive content not visible in task switcher
      _shouldBlur =
          state == AppLifecycleState.inactive ||
          state == AppLifecycleState.paused;
    });
  }

  // ===========================================================================
  // BUILD METHOD - UI CONSTRUCTION
  // ===========================================================================
  @override
  Widget build(BuildContext context) {
    // BASIC: Stack Widget
    // ---------------------
    // Stack layers widgets on top of each other (z-axis).
    // First child is at bottom, last child is on top.
    // Used for overlays, positioned elements, badges.
    return Stack(
      children: [
        // Bottom layer: The actual app content
        widget.child,

        // BASIC: Conditional Widget (if statement in list)
        // --------------------------------------------------
        // Dart 2.3+ allows control flow in collections.
        // if (_shouldBlur) adds the blur overlay only when needed.
        // This is called "collection if" - cleaner than ternary in many cases.
        //
        // ALTERNATIVES:
        // - Ternary: _shouldBlur ? BlurWidget() : SizedBox.shrink()
        // - Visibility: Visibility(visible: _shouldBlur, child: BlurWidget())
        // - AnimatedOpacity: For animated show/hide
        if (_shouldBlur)
          // BASIC: Positioned.fill
          // ------------------------
          // Makes child fill the entire Stack.
          // Equivalent to:
          // Positioned(top: 0, bottom: 0, left: 0, right: 0, child: ...)
          Positioned.fill(
            // ADVANCED: BackdropFilter
            // --------------------------
            // Applies filter (blur, matrix transforms) to content BEHIND it.
            // Unlike ColorFilter which affects the child, BackdropFilter
            // affects everything rendered before it in the paint order.
            //
            // REQUIREMENTS:
            // - Must be in a Stack (or similar layered widget)
            // - Must have a child with some visible area
            // - Expensive operation - use sparingly
            //
            // COMMON USES:
            // - Frosted glass effect
            // - Privacy blur
            // - Dialog backgrounds
            child: BackdropFilter(
              // ADVANCED: ImageFilter.blur
              // ----------------------------
              // Creates Gaussian blur effect.
              // sigmaX/sigmaY control blur intensity (higher = more blur).
              // Values typically 5-20 for noticeable blur.
              // Same sigma for both axes = uniform blur.
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),

              // ADVANCED: withOpacity()
              // -------------------------
              // Creates color with specified opacity (0.0 - 1.0).
              // 0.1 = 10% opacity (very transparent)
              // This adds a slight dark tint on top of blur.
              //
              // The Container is needed because BackdropFilter requires a child.
              // Without visible child, the filter area would be zero.
              child: Container(
                // Using withValues instead of deprecated withOpacity
                color: Colors.black.withValues(alpha: 0.7),
              ),
            ),
          ),
      ],
    );
  }
}

// =============================================================================
// ADDITIONAL LIFECYCLE CALLBACKS (WidgetsBindingObserver)
// =============================================================================
// Other callbacks available in WidgetsBindingObserver:
//
// didChangeMetrics()
//   - Called when screen size or orientation changes
//   - Use: Adjust layouts for rotation
//
// didChangePlatformBrightness()
//   - Called when device switches light/dark mode
//   - Use: Update custom colors not in theme
//
// didChangeLocales()
//   - Called when system locale changes
//   - Use: Manual locale-specific logic
//
// didPushRoute(String route) / didPushRouteInformation()
//   - Called for deep links
//   - Use: Handle incoming URLs
//
// didHaveMemoryPressure()
//   - System is low on memory
//   - Use: Clear caches, reduce memory usage
//
// didChangeAccessibilityFeatures()
//   - Accessibility settings changed
//   - Use: Adjust for screen readers, high contrast
// =============================================================================
