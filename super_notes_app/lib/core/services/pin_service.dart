// =============================================================================
// PIN_SERVICE.DART - SECURE STORAGE SERVICE
// =============================================================================
// This service handles secure storage of sensitive data (PIN codes).
// Uses flutter_secure_storage for encrypted storage on device.
//
// FLUTTER_SECURE_STORAGE:
// ------------------------
// Cross-platform secure storage solution:
// - iOS: Keychain Services
// - Android: Encrypted SharedPreferences (AES) with Keystore-backed key
// - Web: Not truly secure (uses localStorage with encryption)
// - Linux/Windows/macOS: Uses platform-specific secure storage
//
// SECURITY BEST PRACTICES:
// -------------------------
// 1. Never store passwords in plain SharedPreferences
// 2. Use secure storage for tokens, PINs, credentials
// 3. Consider biometric authentication for additional security
// 4. Handle storage errors gracefully
// =============================================================================

// BASIC: Package Import
// -----------------------
// flutter_secure_storage provides encrypted key-value storage.
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// ADVANCED: Injectable Annotation
// ---------------------------------
// @lazySingleton marks this class for dependency injection.
// Only ONE instance will be created and reused throughout app.
// Lazy means it's created on first request, not at app startup.
// This is appropriate for services that may not always be needed.
import 'package:injectable/injectable.dart';

// =============================================================================
// PinService CLASS
// =============================================================================
// BASIC: @lazySingleton Annotation
// ----------------------------------
// Tells injectable generator to register this class as a lazy singleton.
// Generated code in injection.config.dart:
//   gh.lazySingleton<PinService>(() => PinService());
//
// SINGLETON PATTERN:
// -------------------
// Single instance shared across entire app.
// Benefits:
// - Consistent state (one storage connection)
// - Memory efficient (no duplicate instances)
// - Easy to access via getIt<PinService>()
@lazySingleton
class PinService {
  // BASIC: Final Private Field
  // ----------------------------
  // '_storage' is the secure storage instance.
  // 'final' - assigned once, cannot be changed.
  // 'const' - compile-time constant (FlutterSecureStorage has const constructor).
  // Private (underscore) - only accessible within this class.
  final _storage = const FlutterSecureStorage();

  // BASIC: Static Const Key
  // -------------------------
  // '_pinKey' is the storage key for the PIN value.
  // 'static const' - shared across all instances, cannot change, inlined by compiler.
  // Using constants for keys prevents typos and enables autocomplete.
  static const _pinKey = 'user_pin';

  // ===========================================================================
  // hasPin() - CHECK IF PIN EXISTS
  // ===========================================================================
  // BASIC: Async Function with Future
  // ------------------------------------
  // 'Future<bool>' - Returns a Future that eventually yields a boolean.
  // 'async' keyword - Enables use of 'await' inside the function.
  //
  // FUTURE BASICS:
  // ---------------
  // - Represents a value that will be available in the future
  // - Can complete with value (success) or error (failure)
  // - Use 'await' to get the value: final result = await hasPin();
  // - Use .then() for callback style: hasPin().then((result) => ...)
  Future<bool> hasPin() async {
    // BASIC: await keyword
    // ----------------------
    // Pauses execution until Future completes.
    // Keeps code readable (looks synchronous).
    //
    // read() returns the stored value or null if key doesn't exist.
    // This is a nullable String? return type.
    final pin = await _storage.read(key: _pinKey);

    // BASIC: Null check
    // -------------------
    // 'pin != null' returns true if PIN exists in storage.
    // This is a simple way to check existence.
    return pin != null;
  }

  // ===========================================================================
  // setPin() - STORE A NEW PIN
  // ===========================================================================
  // BASIC: Future<void>
  // ----------------------
  // Async function that doesn't return a value.
  // Future<void> means the operation completes without returning data.
  // Still returns a Future so caller can await completion.
  Future<void> setPin(String pin) async {
    // ADVANCED: Secure Write Operation
    // -----------------------------------
    // write() encrypts and stores the value.
    // The encryption happens automatically based on platform:
    // - Android: AES encryption with hardware-backed key
    // - iOS: Keychain storage (hardware encrypted)
    //
    // PARAMETERS:
    // - key: Identifier for the value (like map key)
    // - value: The data to store (will be encrypted)
    //
    // If key exists, value is overwritten.
    await _storage.write(key: _pinKey, value: pin);
  }

  // ===========================================================================
  // verifyPin() - VALIDATE ENTERED PIN
  // ===========================================================================
  // Returns true if provided PIN matches stored PIN.
  // Used for authentication flows.
  Future<bool> verifyPin(String pin) async {
    // Read the stored PIN
    final storedPin = await _storage.read(key: _pinKey);

    // BASIC: Equality Comparison
    // ----------------------------
    // '==' compares values in Dart (not reference like Java).
    // For String, compares character by character.
    // Returns false if storedPin is null (no PIN stored).
    return storedPin == pin;
  }
}

// =============================================================================
// FLUTTER SECURE STORAGE - ADDITIONAL METHODS
// =============================================================================
// Other useful FlutterSecureStorage methods:
//
// delete(key: String)
//   - Removes value for given key
//   - await _storage.delete(key: _pinKey);
//
// deleteAll()
//   - Removes ALL stored values
//   - await _storage.deleteAll();
//   - Use for logout/clear data
//
// readAll()
//   - Returns Map<String, String> of all key-value pairs
//   - final allData = await _storage.readAll();
//
// containsKey(key: String)
//   - Checks if key exists (alternative to read + null check)
//   - final exists = await _storage.containsKey(key: _pinKey);
//
// ANDROID-SPECIFIC OPTIONS:
// --------------------------
// AndroidOptions can be passed for more control:
// const FlutterSecureStorage(aOptions: AndroidOptions(
//   encryptedSharedPreferences: true, // Use EncryptedSharedPreferences
//   sharedPreferencesName: 'my_prefs', // Custom preferences file name
//   preferencesKeyPrefix: 'prefix_',   // Key prefix
// ));
//
// iOS-SPECIFIC OPTIONS:
// ----------------------
// IOSOptions can customize Keychain behavior:
// const FlutterSecureStorage(iOptions: IOSOptions(
//   accessibility: KeychainAccessibility.first_unlock,
//   accountName: 'myApp',
// ));
//
// Accessibility levels:
// - first_unlock: Available after first unlock until restart
// - unlocked: Only available when device is unlocked
// - passcode: Protected by device passcode
// - first_unlock_this_device: Not backed up to other devices
// =============================================================================
