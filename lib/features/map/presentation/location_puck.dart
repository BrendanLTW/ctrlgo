import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:ctrlgo/core/theme/ct_colors.dart';
import 'package:ctrlgo/core/theme/go_colors.dart';
import 'package:flutter/widgets.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'location_puck.g.dart';

// Live puck geometry from the canvas `.puck` rule, in logical px.
const _dot = 11.0; // 22 px disc
const _ring = 3.0; // its border
const _halo = 14.0; // halo beyond the disc
const _coneTip = 37.0; // cone tip, above the centre
const _coneBase = 19.0; // cone base, above the centre
const _coneHalfWidth = 11.0;

/// Side of the square bitmap; the centre is the anchor.
const double puckSize = _coneTip * 2;

/// The puck bitmaps: live (light or dark, with or without the heading
/// cone) and navigating (DESIGN §3 `LocationPuck` variants).
class PuckIcons {
  const new(this._icons, this._navigating);

  /// One icon for every variant; tests use a plain marker.
  new all(BitmapDescriptor icon)
    : _icons = {
        for (final b in Brightness.values)
          for (final h in [true, false]) (b, h): icon,
      },
      _navigating = {for (final b in Brightness.values) b: icon};

  final Map<(Brightness, bool), BitmapDescriptor> _icons;
  final Map<Brightness, BitmapDescriptor> _navigating;

  BitmapDescriptor of(Brightness brightness, {required bool heading}) =>
      _icons[(brightness, heading)]!;

  /// White disc with a go arrow; the marker's rotation points it.
  BitmapDescriptor navigating(Brightness brightness) =>
      _navigating[brightness]!;
}

/// Painted once at the screen's pixel ratio. The puck is a map marker, not
/// a widget, so it stays pinned to its coordinate while the map pans.
@Riverpod(keepAlive: true)
Future<PuckIcons> puckIcons(Ref ref) async {
  final pixelRatio =
      ui.PlatformDispatcher.instance.implicitView?.devicePixelRatio ?? 2;
  final themes = [
    (Brightness.light, GoColors.light, CtColors.light),
    (Brightness.dark, GoColors.dark, CtColors.dark),
  ];
  return PuckIcons(
    {
      for (final (b, colors, _) in themes)
        for (final heading in [true, false])
          (b, heading): BytesMapBitmap(
            await paintPuck(colors, heading: heading, pixelRatio: pixelRatio),
            imagePixelRatio: pixelRatio,
          ),
    },
    {
      for (final (b, go, ct) in themes)
        b: BytesMapBitmap(
          await paintNavigatingPuck(go, ct, pixelRatio: pixelRatio),
          imagePixelRatio: pixelRatio,
        ),
    },
  );
}

/// PNG of the navigating puck (canvas `.puck.nav`): a 44 px surface disc
/// with a soft shadow and a 26 px go arrow pointing up.
Future<Uint8List> paintNavigatingPuck(
  GoColors go,
  CtColors ct, {
  required double pixelRatio,
}) async {
  const side = 64.0; // room for the shadow
  const centre = Offset(side / 2, side / 2);
  final recorder = ui.PictureRecorder();
  Canvas(recorder)
    ..scale(pixelRatio)
    ..drawCircle(
      centre.translate(0, 6),
      22,
      Paint()
        ..color =
            const Color(0x47101828) // canvas: rgba(16,24,40,.28)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
    )
    ..drawCircle(centre, 22, Paint()..color = ct.surface)
    // The canvas arrow `M12 3l7 17-7-4-7 4z` on a 24 grid, drawn at 26 px.
    ..save()
    ..translate(centre.dx - 13, centre.dy - 13)
    ..scale(26 / 24)
    ..drawPath(
      Path()
        ..moveTo(12, 3)
        ..lineTo(19, 20)
        ..lineTo(12, 16)
        ..lineTo(5, 20)
        ..close(),
      Paint()..color = go.go,
    )
    ..restore();
  final px = (side * pixelRatio).round();
  final image = await recorder.endRecording().toImage(px, px);
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return png!.buffer.asUint8List();
}

/// PNG of the live puck: halo, optional heading cone pointing up (the
/// marker's rotation turns it), and the go disc with a white ring.
Future<Uint8List> paintPuck(
  GoColors colors, {
  required bool heading,
  required double pixelRatio,
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)..scale(pixelRatio);
  const centre = Offset(_coneTip, _coneTip);
  final halo = Paint()..color = colors.goHalo;

  canvas.drawCircle(centre, _dot + _halo, halo);
  if (heading) {
    canvas.drawPath(
      Path()
        ..moveTo(_coneTip, _coneTip - _coneTip)
        ..lineTo(_coneTip + _coneHalfWidth, _coneTip - _coneBase)
        ..lineTo(_coneTip - _coneHalfWidth, _coneTip - _coneBase)
        ..close(),
      halo,
    );
  }
  canvas
    ..drawCircle(
      centre.translate(0, 2),
      _dot,
      Paint()
        ..color =
            const Color(0x4D101828) // canvas: rgba(16,24,40,.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    )
    ..drawCircle(centre, _dot, Paint()..color = colors.puckRing)
    ..drawCircle(centre, _dot - _ring, Paint()..color = colors.go);

  final side = (puckSize * pixelRatio).round();
  final image = await recorder.endRecording().toImage(side, side);
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return png!.buffer.asUint8List();
}
