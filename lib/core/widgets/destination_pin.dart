import 'package:ctrlgo/core/theme/ct_colors.dart';
import 'package:flutter/widgets.dart';

/// Ink teardrop with an onInk dot (DESIGN §3 `DestinationPin`, canvas
/// `.pin`). 40×48; the tip is the bottom centre.
class DestinationPin extends StatelessWidget {
  const new({super.key});

  static const size = Size(40, 48);

  @override
  Widget build(BuildContext context) {
    final c = context.ctColors;
    return CustomPaint(
      size: size,
      painter: _PinPainter(body: c.ink, dot: c.onInk),
    );
  }
}

class _PinPainter extends CustomPainter {
  const new({required this.body, required this.dot});

  final Color body;
  final Color dot;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..drawPath(destinationPinPath(), Paint()..color = body)
      ..drawCircle(const Offset(20, 20), 6, Paint()..color = dot);
  }

  @override
  bool shouldRepaint(_PinPainter old) => old.body != body || old.dot != dot;
}

/// The pin's body in a 40×48 box, from the canvas path
/// `M20 47s-16-14-16-27a16 16 0 0 1 32 0c0 13-16 27-16 27z`; the dot is a
/// radius-6 circle at (20, 20).
Path destinationPinPath() => Path()
  ..moveTo(20, 47)
  ..cubicTo(20, 47, 4, 33, 4, 20)
  ..arcToPoint(const Offset(36, 20), radius: const Radius.circular(16))
  ..cubicTo(36, 33, 20, 47, 20, 47)
  ..close();
