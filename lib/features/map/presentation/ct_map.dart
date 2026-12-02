import 'package:ctrlgo/app/env.dart';
import 'package:ctrlgo/core/theme/ct_colors.dart';
import 'package:ctrlgo/core/theme/ct_text.dart';
import 'package:ctrlgo/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'ct_map.g.dart';

/// Both map styles (DESIGN §2.3), loaded together so a theme switch swaps
/// the style at once instead of flashing Google's default look.
@Riverpod(keepAlive: true)
Future<Map<Brightness, String>> mapStyles(Ref ref) async => {
  for (final b in Brightness.values)
    // The provider caches; the bundle's cache would hand later tests a
    // future tied to an earlier test's zone.
    b: await rootBundle.loadString('assets/map/${b.name}.json', cache: false),
};

/// Whether this build has a Maps key. Without one (no `env.json`), the
/// Google Maps SDK aborts the app on iOS as soon as a map is created, so
/// maps show a notice instead. Tests override this with their fake map.
@Riverpod(keepAlive: true)
bool mapsAvailable(Ref ref) => Env.mapsApiKey.isNotEmpty;

/// Bangsar South, the start of the demo drive.
const defaultCamera = CameraPosition(
  target: LatLng(3.1110, 101.6655),
  zoom: 14,
);

/// Google map styled to the current theme. ctrlGo draws its own controls
/// and puck, so Google's are off.
class CtMap extends ConsumerWidget {
  const new({
    this.markers = const {},
    this.trafficEnabled = false,
    this.onMapCreated,
    this.initialCamera = defaultCamera,
    this.interactive = true,
    this.onCameraMove,
    this.polylines = const {},
    this.padding = EdgeInsets.zero,
    super.key,
  });

  final Set<Marker> markers;
  final bool trafficEnabled;
  final MapCreatedCallback? onMapCreated;
  final CameraPosition initialCamera;

  /// False for a still preview (PlaceEdit until "Adjust pin").
  final bool interactive;
  final CameraPositionCallback? onCameraMove;
  final Set<Polyline> polylines;

  /// Space other UI covers, so the camera frames what's still visible.
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(mapsAvailableProvider)) return const _NoMapsKey();
    final styles = ref.watch(mapStylesProvider).value;
    if (styles == null) return ColoredBox(color: context.ctColors.ground);

    return GoogleMap(
      initialCameraPosition: initialCamera,
      style: styles[Theme.of(context).brightness],
      markers: markers,
      polylines: polylines,
      padding: padding,
      trafficEnabled: trafficEnabled,
      onMapCreated: onMapCreated,
      onCameraMove: onCameraMove,
      scrollGesturesEnabled: interactive,
      zoomGesturesEnabled: interactive,
      rotateGesturesEnabled: interactive,
      tiltGesturesEnabled: interactive,
      myLocationButtonEnabled: false,
      zoomControlsEnabled: false,
      mapToolbarEnabled: false,
      compassEnabled: false,
    );
  }
}

/// Where the map would be, saying why it isn't.
class _NoMapsKey extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final c = context.ctColors;
    return ColoredBox(
      color: c.fill,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            context.l10n.mapNeedsKey,
            textAlign: TextAlign.center,
            style: CtText.meta.copyWith(color: c.muted),
          ),
        ),
      ),
    );
  }
}
