import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:ctrlgo/core/theme/ct_colors.dart';
import 'package:ctrlgo/core/theme/ct_text.dart';
import 'package:ctrlgo/core/theme/go_colors.dart';
import 'package:ctrlgo/core/widgets/destination_pin.dart';
import 'package:flutter/widgets.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'route_markers.g.dart';

/// Paints the Routes map's markers. A provider so tests can swap in plain
/// markers: painting real ones needs real async.
@Riverpod(keepAlive: true)
RouteMarkerPainter routeMarkerPainter(Ref ref) => const RouteMarkerPainter();

class RouteMarkerPainter {
  const new();

  static double get _pixelRatio =>
      ui.PlatformDispatcher.instance.implicitView?.devicePixelRatio ?? 2;

  /// The ETA bubble (canvas `.eta`): a 30 px pill with the time, go blue
  /// when its route is selected. Anchor it at (0.5, 0.5).
  Future<BitmapDescriptor> etaBubble(
    String text, {
    required bool selected,
    required Brightness brightness,
  }) async {
    final dark = brightness == Brightness.dark;
    final c = dark ? CtColors.dark : CtColors.light;
    final go = dark ? GoColors.dark : GoColors.light;
    final label = TextPainter(
      text: TextSpan(
        text: text,
        style: CtText.meta.copyWith(
          fontWeight: FontWeight.w600,
          color: selected ? go.onGo : c.ink,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    // Room round the pill for its shadow.
    const shadow = 6.0;
    const height = 30.0;
    final width = label.width + 22;
    final png = await _paint(Size(width + shadow * 2, height + shadow * 2), (
      canvas,
    ) {
      final pill = RRect.fromRectAndRadius(
        const Offset(shadow, shadow) & Size(width, height),
        const Radius.circular(height / 2),
      );
      canvas
        ..drawRRect(
          pill.shift(const Offset(0, 2)),
          Paint()
            ..color =
                const Color(0x29101828) // canvas: rgba(16,24,40,.16)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
        )
        ..drawRRect(pill, Paint()..color = selected ? go.go : c.surface);
      label.paint(
        canvas,
        Offset(shadow + 11, shadow + (height - label.height) / 2),
      );
    });
    return BytesMapBitmap(png, imagePixelRatio: _pixelRatio);
  }

  /// The destination pin (DESIGN `DestinationPin`). Anchor at (0.5, 1).
  Future<BitmapDescriptor> pin({required Brightness brightness}) async {
    final c = brightness == Brightness.dark ? CtColors.dark : CtColors.light;
    final png = await _paint(const Size(40, 48), (canvas) {
      canvas
        ..drawPath(destinationPinPath(), Paint()..color = c.ink)
        ..drawCircle(const Offset(20, 20), 6, Paint()..color = c.onInk);
    });
    return BytesMapBitmap(png, imagePixelRatio: _pixelRatio);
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
