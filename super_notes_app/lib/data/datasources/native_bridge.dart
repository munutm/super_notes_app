// =============================================================================
// NATIVE_BRIDGE.DART - PLATFORM CHANNEL COMMUNICATION
// =============================================================================
// This class demonstrates Platform Channels for native code integration.
// Platform Channels allow Flutter to call native platform APIs (Android/iOS).
//
// PLATFORM CHANNELS OVERVIEW:
// -----------------------------
// Flutter runs in its own rendering engine, separate from platform UI.
// To access platform-specific features (battery, sensors, etc.),
// Flutter uses message-passing via Platform Channels.
//
// CHANNEL TYPES:
// ----------------
// 1. MethodChannel - Request/response pattern (most common)
// 2. EventChannel - Stream of events from native (sensors, location)
// 3. BasicMessageChannel - Simple message passing
//
// USE CASES:
// ------------
// - Access platform APIs not available in Flutter
// - Use existing native libraries
// - Performance-critical native code
// - Platform-specific UI (embedding native views)
// =============================================================================

// ADVANCED: flutter/services Import
// ------------------------------------
// Contains Platform Channel classes:
// - MethodChannel for request/response
// - EventChannel for event streams
// - PlatformException for errors
import 'package:flutter/services.dart';

import 'package:injectable/injectable.dart';

// =============================================================================
// NativeBridge CLASS
// =============================================================================
// BASIC: @lazySingleton
// -----------------------
// Single instance since channel is stateless (just a name).
@lazySingleton
class NativeBridge {
  // ===========================================================================
  // PLATFORM CHANNEL DEFINITION
  // ===========================================================================
  // ADVANCED: MethodChannel
  // -------------------------
  // Creates a named channel for method invocations.
  //
  // CHANNEL NAME:
  // - Must be unique across the app
  // - Convention: 'com.company.app/feature'
  // - Same name used in native code to receive calls
  //
  // 'static const' - Channel name never changes, compile-time constant.
  //
  // HOW IT WORKS:
  // 1. Flutter calls platform.invokeMethod('methodName')
  // 2. Message serialized to binary (StandardMethodCodec)
  // 3. Binary sent to platform via engine
  // 4. Native handler receives call, executes, returns result
  // 5. Result sent back to Flutter
  // 6. Future completes with result
  static const platform = MethodChannel('com.example.super_notes/device');

  // ===========================================================================
  // getBatteryLevel() - EXAMPLE PLATFORM CALL
  // ===========================================================================
  // BASIC: Calling Native Code
  // ----------------------------
  // This method invokes native Android/iOS code to get battery level.
  // The native side must implement the handler.
  Future<int> getBatteryLevel() async {
    try {
      // ADVANCED: invokeMethod<T>()
      // ------------------------------
      // Calls a method on the native platform.
      //
      // PARAMETERS:
      // - Method name: 'getBatteryLevel' (must match native handler)
      // - Arguments: Optional Map or primitive (not used here)
      //
      // RETURN TYPE:
      // - Generic T specifies expected return type (int)
      // - Flutter's codec converts between Dart and native types
      //
      // TYPE MAPPING:
      // Dart    | Android (Java/Kotlin) | iOS (Swift/Obj-C)
      // --------|----------------------|-------------------
      // int     | Integer/Long         | NSNumber
      // double  | Double               | NSNumber
      // String  | String               | NSString
      // bool    | Boolean              | NSNumber
      // List    | ArrayList            | NSArray
      // Map     | HashMap              | NSDictionary
      // null    | null                 | nil
      //
      // ASYNC NATURE:
      // - Returns Future because native call is async
      // - Main Isolate is not blocked
      // - Native can take any amount of time
      final int result = await platform.invokeMethod('getBatteryLevel');
      return result;
    } on PlatformException catch (_) {
      // ADVANCED: PlatformException Handling
      // --------------------------------------
      // Thrown when native code throws or something goes wrong.
      //
      // COMMON CAUSES:
      // - Method not implemented on native side
      // - Native code threw exception
      // - Type mismatch between expected and actual
      // - Permission denied (e.g., accessing protected API)
      //
      // PlatformException properties:
      // - code: Error code string from native
      // - message: Human-readable error message
      // - details: Additional error details
      //
      // BEST PRACTICE:
      // Return sensible default or propagate error.
      // Here -1 indicates "battery level unavailable".
      return -1;
    }
  }
}

// =============================================================================
// NATIVE IMPLEMENTATION REQUIRED
// =============================================================================
// This Flutter code is only HALF of Platform Channels.
// Native code must handle the method calls.
//
// ANDROID (Kotlin) - In MainActivity.kt:
// ----------------------------------------
// class MainActivity: FlutterActivity() {
//   private val CHANNEL = "com.example.super_notes/device"
//
//   override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
//     super.configureFlutterEngine(flutterEngine)
//     MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
//       .setMethodCallHandler { call, result ->
//         if (call.method == "getBatteryLevel") {
//           val batteryLevel = getBatteryLevel()
//           if (batteryLevel != -1) {
//             result.success(batteryLevel)
//           } else {
//             result.error("UNAVAILABLE", "Battery level not available.", null)
//           }
//         } else {
//           result.notImplemented()
//         }
//       }
//   }
//
//   private fun getBatteryLevel(): Int {
//     val batteryManager = getSystemService(Context.BATTERY_SERVICE) as BatteryManager
//     return batteryManager.getIntProperty(BatteryManager.BATTERY_PROPERTY_CAPACITY)
//   }
// }
//
// iOS (Swift) - In AppDelegate.swift:
// -------------------------------------
// @UIApplicationMain
// class AppDelegate: FlutterAppDelegate {
//   override func application(
//     _ application: UIApplication,
//     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
//   ) -> Bool {
//     let controller = window?.rootViewController as! FlutterViewController
//     let channel = FlutterMethodChannel(
//       name: "com.example.super_notes/device",
//       binaryMessenger: controller.binaryMessenger
//     )
//     channel.setMethodCallHandler { (call, result) in
//       if call.method == "getBatteryLevel" {
//         UIDevice.current.isBatteryMonitoringEnabled = true
//         let level = Int(UIDevice.current.batteryLevel * 100)
//         result(level)
//       } else {
//         result(FlutterMethodNotImplemented)
//       }
//     }
//     return super.application(application, didFinishLaunchingWithOptions: launchOptions)
//   }
// }
//
// =============================================================================
// OTHER PLATFORM CHANNEL TOPICS
// =============================================================================
//
// PASSING ARGUMENTS:
// -------------------
// await platform.invokeMethod('saveNote', {
//   'title': 'My Note',
//   'content': 'Hello World',
// });
//
// Native receives Map and can access keys.
//
// EVENT CHANNEL (Streams):
// --------------------------
// static const EventChannel _batteryChannel =
//     EventChannel('com.example/batteryStream');
//
// Stream<int> get batteryStream =>
//     _batteryChannel.receiveBroadcastStream().map((event) => event as int);
//
// Used for continuous data like sensor readings.
//
// FEDERATED PLUGINS:
// --------------------
// Modern plugin architecture separates:
// - plugin_platform_interface (abstract interface)
// - plugin_android (Android implementation)
// - plugin_ios (iOS implementation)
// - plugin (user-facing API)
//
// This allows different implementations per platform.
// =============================================================================
