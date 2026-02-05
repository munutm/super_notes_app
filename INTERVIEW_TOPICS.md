# 10 Advanced Flutter Interview Topics in Super Notes App

This project demonstrates the following concepts:

## 1. State Management Comparison (BLoC vs Provider)
- **Concept**: Understanding different architectural patterns.
- **In App**: The app has two distinct modes.
  - **Provider**: Uses `ChangeNotifier` and `muthuaListener`. Good for simple state, less boilerplate.
  - **BLoC**: Uses `Events` and `States`. strictly separates Logic from UI. Good for traceability and complex event handling.

## 2. App Lifecycle Manager
- **Concept**: Handling app states (Background, Paused, Resumed).
- **In App**: When you minimize the app (or switch apps), the `AppLifecycleReactor` detects `AppLifecycleState.paused` and applies a **Blur Effect** over the screen for privacy (like banking apps).

## 3. Isolates (Concurrency)
- **Concept**: Dart is single-threaded. Heavy tasks block the UI. Isolates are separate threads.
- **In App**: The "Data Export" feature simulates generating a massive JSON file. We spawn a `compute` isolate so the loading spinner never freezes, proving the work is off the main thread.

## 4. Native Bridges (Method Channels)
- **Concept**: Talking to platform-specific APIs (Android/iOS).
- **In App**: We implement a `MethodChannel` (`com.example.super_notes/device`) to ask the OS for the current **Battery Level**.

## 5. Reactive Programming (RxDart)
- **Concept**: Streams and transformation.
- **In App**: The Search Bar uses `BehaviorSubject` and `.debounceTime(Duration(milliseconds: 300))` to wait until you stop typing before filtering notes, optimized performance.

## 6. Dependency Injection (DI)
- **Concept**: Decoupling class creation from usage.
- **In App**: We use `GetIt` to register our Database, Repository, and Services. The UI doesn't know *how* to create a Repository, it just asks for one.

## 7. Secure Storage
- **Concept**: Storing sensitive data securely (Keychain/Keystore) instead of plain text SharedPrefs.
- **In App**: The "Secret Notes" PIN code is stored using `flutter_secure_storage`.

## 8. Custom Painters
- **Concept**: Drawing low-level graphics on the canvas.
- **In App**: The `SignaturePad` widget allows you to draw a sketch on your note. It uses `CustomPainter` to render paths and points manually.

## 9. Internationalization (L10n)
- **Concept**: Supporting multiple languages.
- **In App**: The app supports English and Spanish (simulated), using the standard `flutter_localizations` package and `.arb` files.

## 10. Automated Testing
- **Concept**: Ensuring code reliability.
- **In App**:
  - **Unit Test**: Verifies BLoC logic triggers correct states.
  - **Widget Test**: Verifies a Note Card renders the correct title.
