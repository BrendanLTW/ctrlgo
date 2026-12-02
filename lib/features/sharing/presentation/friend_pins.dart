import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:ctrlgo/core/theme/ct_colors.dart';
import 'package:ctrlgo/core/theme/ct_text.dart';
import 'package:ctrlgo/core/theme/ct_tones.dart';
import 'package:flutter/widgets.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'friend_pins.g.dart';

/// Paints friend pins. A provider so tests can swap in plain markers:
/// painting real ones needs real async.
@Riverpod(keepAlive: true)
FriendPinPainter friendPinPainter(Ref ref) => const FriendPinPainter();

/// A painted pin and where its tip is, as a marker anchor.
typedef PaintedPin = ({BitmapDescriptor icon, Offset anchor});

class FriendPinPainter {
  const new();

  static double get _pixelRatio =>
      ui.PlatformDispatcher.instance.implicitView?.devicePixelRatio ?? 2;

  /// DESIGN `FriendPin` (canvas `.fp`): the initial on the friend's tone in
  /// a surface ring and a tone ring, a tip under it, and when [label] is
  /// given (selected) their name under the tip. Stale: grey and faded.
  Future<PaintedPin> pin({
    required String initial,
    required ToneSet tone,
    required bool stale,
    required Brightness brightness,
    String? label,
  }) async {
    final c = brightness == Brightness.dark ? CtColors.dark : CtColors.light;
    final ring = stale ? c.border : tone.chart;
    const pad = 8.0; // room for the shadow
    const d = 44.0;
    const tipH = 8.0;
    final name = label == null
        ? null
        : (TextPainter(
            text: TextSpan(
              text: label,
              style: CtText.small.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: c.ink,
              ),
            ),
            textDirection: TextDirection.ltr,
          )..layout());
    final labelW = name == null ? 0.0 : name.width + 16;
    final width = [d + 5, labelW].reduce((a, b) => a > b ? a : b) + pad * 2;
    const tipY = pad + d + 1 + tipH;
    final height = tipY + (name == null ? 0 : 4 + name.height + 4) + pad;
    final cx = width / 2;

    final png = await _paint(Size(width, height), (canvas) {
      final centre = Offset(cx, pad + d / 2);
      canvas
        ..drawCircle(
          centre.translate(0, 4),
          d / 2,
          Paint()
            ..color = const Color(0x38101828)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
        )
        // Tone ring outside, surface ring inside, then the face.
        ..drawCircle(centre, d / 2 + 2.5, Paint()..color = ring)
        ..drawCircle(centre, d / 2, Paint()..color = c.surface)
        ..drawCircle(
          centre,
          d / 2 - 3,
          Paint()..color = stale ? c.fill : tone.tile,
        )
        ..drawPath(
          Path()
            ..moveTo(cx - 6, pad + d + 1)
            ..lineTo(cx + 6, pad + d + 1)
            ..lineTo(cx, tipY)
            ..close(),
          Paint()..color = ring,
        );
      final letter = TextPainter(
        text: TextSpan(
          text: initial,
          style: CtText.rowTitle.copyWith(
            fontWeight: FontWeight.w700,
            color: stale ? c.muted : tone.fg,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      letter.paint(
        canvas,
        centre - Offset(letter.width / 2, letter.height / 2),
      );
      if (name != null) {
        final pill = RRect.fromRectAndRadius(
          Rect.fromLTWH(cx - labelW / 2, tipY + 4, labelW, name.height + 4),
          const Radius.circular(999),
        );
        canvas.drawRRect(pill, Paint()..color = c.surface);
        name.paint(canvas, Offset(cx - name.width / 2, tipY + 6));
      }
    });
    return (
      icon: BytesMapBitmap(png, imagePixelRatio: _pixelRatio),
      anchor: Offset(0.5, tipY / height),
    );
  }

  static Future<Uint8List> _paint(Size size, void Function(Canvas) draw) async {
    final ratio = _pixelRatio;
    final recorder = ui.PictureRecorder();
    draw(Canvas(recorder)..scale(ratio));
    final image = await recorder.endRecording().toImage(
      (size.width * ratio).ceil(),
      (size.height * ratio).ceil(),
    );
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return png!.buffer.asUint8List();
  }
}
