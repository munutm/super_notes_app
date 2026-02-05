// =============================================================================
// SIGNATURE_PAD.DART - CUSTOM GESTURE DRAWING
// =============================================================================
// This widget demonstrates custom gesture handling and drawing.
// Creates a signature pad where users can draw with their finger.
//
// DEMONSTRATES:
// - GestureDetector for touch handling
// - CustomPaint for drawing
// - CustomPainter for paint logic
// - State management for drawing points
// - Callback pattern for data return
// =============================================================================

import 'package:flutter/material.dart';

// =============================================================================
// SignaturePad CLASS
// =============================================================================
// BASIC: StatefulWidget for Interactive Drawing
// ------------------------------------------------
// Needs StatefulWidget because:
// - Points list changes during drawing
// - Need gestures to update state
// - Optimized rebuilds on state change
class SignaturePad extends StatefulWidget {
  // ADVANCED: Callback Function Parameter
  // ----------------------------------------
  // onSignatureComplete is called when user finishes signing.
  // ValueChanged<List<Offset>> is typedef for (List<Offset>) => void.
  // Parent widget provides this callback to receive signature data.
  final ValueChanged<List<Offset>>? onSignatureComplete;

  const SignaturePad({super.key, this.onSignatureComplete});

  @override
  State<SignaturePad> createState() => _SignaturePadState();
}

class _SignaturePadState extends State<SignaturePad> {
  // ===========================================================================
  // STATE
  // ===========================================================================
  // BASIC: List<Offset> for Points
  // ---------------------------------
  // Offset represents 2D point (x, y).
  // Drawing is just a list of points.
  // Connect points with lines = signature.
  final List<Offset> _points = [];

  // ===========================================================================
  // BUILD METHOD
  // ===========================================================================
  @override
  Widget build(BuildContext context) {
    // BASIC: Container Widget
    // -------------------------
    // Versatile widget for:
    // - Size constraints (width, height)
    // - Decoration (border, background)
    // - Padding, margin
    // - Alignment
    return Container(
      height: 200,
      width: double.infinity, // Take full available width
      // BASIC: BoxDecoration
      // ----------------------
      // Visual decoration for Container.
      // Can have: color, border, borderRadius, gradient, image, boxShadow
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey),
        borderRadius: BorderRadius.circular(8),
      ),

      // ADVANCED: GestureDetector Widget
      // -----------------------------------
      // Detects gestures (taps, drags, scales, etc.).
      // Wraps any widget to make it interactive.
      //
      // GESTURE CALLBACKS:
      // - onTap, onDoubleTap, onLongPress - Tap gestures
      // - onPanStart, onPanUpdate, onPanEnd - Single finger drag
      // - onScaleStart, onScaleUpdate, onScaleEnd - Pinch zoom
      // - onVerticalDragX, onHorizontalDragX - Directional drags
      //
      // Each callback receives details object with position, velocity, etc.
      child: GestureDetector(
        // ----- PAN (Drag) START -----
        // BASIC: onPanStart
        // ----------------------
        // Called when finger touches and starts moving.
        // DragStartDetails contains:
        // - globalPosition: Screen coordinates
        // - localPosition: Widget-local coordinates
        onPanStart: (details) {
          setState(() {
            // Add starting point using local coordinates
            _points.add(details.localPosition);
          });
        },

        // ----- PAN UPDATE -----
        // BASIC: onPanUpdate
        // -----------------------
        // Called repeatedly as finger moves.
        // High frequency - gets many points for smooth lines.
        onPanUpdate: (details) {
          setState(() {
            _points.add(details.localPosition);
          });
        },

        // ----- PAN END -----
        // BASIC: onPanEnd
        // --------------------
        // Called when finger lifts.
        // DragEndDetails contains velocity (for fling detection).
        // Here we trigger the callback with collected points.
        onPanEnd: (details) {
          // ADVANCED: Callback Invocation
          // --------------------------------
          // widget.onSignatureComplete accesses the parameter from widget.
          // '?.call()' - null-safe call, only executes if not null.
          // List.from() creates copy so original isn't modified.
          widget.onSignatureComplete?.call(List.from(_points));
        },

        // ----- DRAWING CANVAS -----
        // ADVANCED: CustomPaint Widget
        // ------------------------------
        // CustomPaint allows custom drawing.
        // Works with CustomPainter to draw anything.
        //
        // PARAMETERS:
        // - painter: Draws BEHIND the child
        // - foregroundPainter: Draws IN FRONT of child
        // - child: Regular widget (optional)
        // - size: Size hint for painter
        child: CustomPaint(
          // Custom painter that draws our signature
          painter: SignaturePainter(_points),
          // Empty child with minimum touch size
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

// =============================================================================
// SignaturePainter CLASS
// =============================================================================
// ADVANCED: CustomPainter
// -------------------------
// Defines HOW to draw on canvas.
// paint() is called by Flutter to render graphics.
//
// CustomPainter is low-level drawing API.
// Direct access to Canvas for:
// - Lines, curves, shapes
// - Text, images
// - Gradients, shadows
// - Anything you can imagine!
class SignaturePainter extends CustomPainter {
  // Points to draw - passed from widget state
  final List<Offset> points;

  SignaturePainter(this.points);

  // ===========================================================================
  // PAINT METHOD - DRAWING LOGIC
  // ===========================================================================
  // ADVANCED: Canvas Drawing
  // ---------------------------
  // canvas: The surface to draw on
  // size: The available size for drawing
  //
  // Canvas methods:
  // - drawLine(start, end, paint) - Single line
  // - drawPath(path, paint) - Complex paths
  // - drawCircle(center, radius, paint) - Circles
  // - drawRect(rect, paint) - Rectangles
  // - drawImage(image, offset, paint) - Images
  // - drawParagraph(paragraph, offset) - Text
  @override
  void paint(Canvas canvas, Size size) {
    // BASIC: Paint Object
    // ---------------------
    // Defines HOW things are drawn.
    // color, strokeWidth, style, etc.
    final paint = Paint()
      // BASIC: Cascade Operator (..)
      // -------------------------------
      // Sets multiple properties on same object.
      // Returns the object, allowing chaining.
      ..color = Colors.black
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round; // Rounded line ends

    // Draw lines connecting consecutive points
    for (int i = 0; i < points.length - 1; i++) {
      // BASIC: drawLine
      // ------------------
      // Draws line from points[i] to points[i + 1].
      // Creates smooth stroke by connecting all captured points.
      canvas.drawLine(points[i], points[i + 1], paint);
    }
  }

  // ===========================================================================
  // SHOULDREPAINT - OPTIMIZATION
  // ===========================================================================
  // ADVANCED: shouldRepaint
  // --------------------------
  // Called to check if painting needs to happen again.
  // Return true: Repaints (uses CPU/GPU)
  // Return false: Skips repaint (optimization)
  //
  // Compare with old painter to decide.
  // Here we always repaint if points are different.
  @override
  bool shouldRepaint(SignaturePainter oldDelegate) {
    // Repaint if points list changed
    return oldDelegate.points != points;
  }
}

// =============================================================================
// CUSTOM PAINTING DEEP DIVE
// =============================================================================
//
// PAINT PROPERTIES:
// -------------------
// final paint = Paint()
//   ..color = Colors.blue
//   ..strokeWidth = 2.0
//   ..style = PaintingStyle.stroke  // or .fill
//   ..strokeCap = StrokeCap.round   // line ends
//   ..strokeJoin = StrokeJoin.round // line corners
//   ..isAntiAlias = true            // smooth edges
//   ..shader = gradient;            // gradient fill
//
// PATH DRAWING:
// ---------------
// final path = Path()
//   ..moveTo(0, 0)          // Starting point
//   ..lineTo(100, 100)      // Line to point
//   ..quadraticBezierTo()   // Curved line
//   ..cubicTo()             // S-curve
//   ..arcTo()               // Arc
//   ..close();              // Close path
//
// canvas.drawPath(path, paint);
//
// CLIPPING:
// -----------
// canvas.clipRect(rect);   // Only draw inside rect
// canvas.clipPath(path);   // Only draw inside path
//
// TRANSFORMATIONS:
// ------------------
// canvas.save();           // Save current state
// canvas.translate(x, y);  // Move origin
// canvas.rotate(radians);  // Rotate
// canvas.scale(x, y);      // Scale
// canvas.restore();        // Restore saved state
//
// PERFORMANCE TIPS:
// -------------------
// 1. Minimize in paint() - called 60fps
// 2. Cache Paint objects if possible
// 3. Use RepaintBoundary to isolate repaints
// 4. shouldRepaint should be efficient
// =============================================================================
