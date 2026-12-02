import 'dart:async';

import 'package:ctrlgo/app/dependencies.dart';
import 'package:ctrlgo/core/format/duration.dart';
import 'package:ctrlgo/core/theme/ct_colors.dart';
import 'package:ctrlgo/core/theme/ct_radius.dart';
import 'package:ctrlgo/core/theme/ct_shadows.dart';
import 'package:ctrlgo/core/theme/ct_spacing.dart';
import 'package:ctrlgo/core/theme/ct_text.dart';
import 'package:ctrlgo/core/theme/ct_tones.dart';
import 'package:ctrlgo/core/theme/go_colors.dart';
import 'package:ctrlgo/core/widgets/ct_button.dart';
import 'package:ctrlgo/core/widgets/ct_icon.dart';
import 'package:ctrlgo/core/widgets/skeleton.dart';
import 'package:ctrlgo/features/map/presentation/ct_map.dart';
import 'package:ctrlgo/features/map/presentation/current_position.dart';
import 'package:ctrlgo/features/navigation/presentation/navigate_screen.dart';
import 'package:ctrlgo/features/navigation/presentation/navigation_session.dart';
import 'package:ctrlgo/features/routes/domain/route_option.dart';
import 'package:ctrlgo/features/routes/presentation/route_destination.dart';
import 'package:ctrlgo/features/routes/presentation/route_markers.dart';
import 'package:ctrlgo/features/routes/presentation/route_options_provider.dart';
import 'package:ctrlgo/features/routes/presentation/route_prefs_controller.dart';
import 'package:ctrlgo/features/routes/presentation/route_prefs_screen.dart';
import 'package:ctrlgo/features/routes/presentation/route_widgets.dart';
import 'package:ctrlgo/features/sharing/presentation/share_sheet.dart';
import 'package:ctrlgo/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// `Routes` artboard (US-2, FR-03): compare up to three routes on the map
/// and in cards, switch mode, then Start. Also `RoutesLoading` and
/// `NoRoute`.
class RoutesScreen extends ConsumerStatefulWidget {
  const new({required this.destination, super.key});

  final RouteDestination destination;

  @override
  ConsumerState<RoutesScreen> createState() => _RoutesScreenState();
}

class _RoutesScreenState extends ConsumerState<RoutesScreen> {
  // Driving opens on your vehicle (RoutePrefs).
  late TravelMode _mode = ref.read(defaultVehicleProvider);
  var _swapped = false;
  var _selected = 0;

  /// Where you were when the screen opened. Fixed, so walking a few steps
  /// doesn't refetch and reshuffle the options under your thumb.
  Waypoint? _here;
  GoogleMapController? _map;
  final _icons = <String, BitmapDescriptor>{};

  RouteQuery? get _query => switch (_here) {
    final here? => (
      from: _swapped ? widget.destination.waypoint : here,
      to: _swapped ? here : widget.destination.waypoint,
      mode: _mode,
      // Walking has nothing to avoid; keeping it out also keeps one cache
      // entry for walking whatever the switches say.
      prefs: _mode.drives
          ? ref.read(routePrefsControllerProvider)
          : const RoutePrefs(),
    ),
    null => null,
  };

  void _select(int i) => setState(() => _selected = i);

  void _start(RouteOption route) {
    final query = _query!;
    ref
        .read(navigationSessionProvider.notifier)
        .start(
          route,
          destination: _swapped
              ? context.l10n.yourLocation
              : widget.destination.name,
          to: query.to,
          mode: query.mode,
        );
    unawaited(context.push(navigatePath));
  }

  void _onRoutes(List<RouteOption> routes) {
    setState(() => _selected = 0);
    unawaited(_loadIcons(routes));
    _fit(routes);
  }

  void _fit(List<RouteOption> routes) {
    final points = [for (final r in routes) ...r.points];
    if (points.isEmpty || _map == null) return;
    var (s, w, n, e) = (90.0, 180.0, -90.0, -180.0);
    for (final p in points) {
      if (p.lat < s) s = p.lat;
      if (p.lat > n) n = p.lat;
      if (p.lng < w) w = p.lng;
      if (p.lng > e) e = p.lng;
    }
    unawaited(
      _map!.animateCamera(
        CameraUpdate.newLatLngBounds(
          LatLngBounds(southwest: LatLng(s, w), northeast: LatLng(n, e)),
          48,
        ),
      ),
    );
  }

  /// Paints any bubbles and the pin not painted yet, then redraws.
  Future<void> _loadIcons(List<RouteOption> routes) async {
    final painter = ref.read(routeMarkerPainterProvider);
    final brightness = Theme.of(context).brightness;
    final wanted = {
      for (final r in routes)
        for (final selected in [true, false])
          _bubbleKey(formatDuration(r.duration), selected, brightness),
    };
    final pinKey = 'pin|${brightness.name}';
    for (final key in wanted.where((k) => !_icons.containsKey(k))) {
      final [text, selected, _] = key.split('|');
      _icons[key] = await painter.etaBubble(
        text,
        selected: selected == 'true',
        brightness: brightness,
      );
    }
    if (!_icons.containsKey(pinKey)) {
      _icons[pinKey] = await painter.pin(brightness: brightness);
    }
    if (mounted) setState(() {});
  }

  static String _bubbleKey(String text, bool selected, Brightness b) =>
      '$text|$selected|${b.name}';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (_here == null) {
      final fix = ref.watch(currentPositionProvider).value;
      if (fix != null) _here = Waypoint.at(fix.lat, fix.lng);
    }
    ref.watch(routePrefsControllerProvider);
    final query = _query;
    if (query != null) {
      ref.listen(routeOptionsProvider(query), (_, next) {
        if (next.value case final routes?) _onRoutes(routes);
      });
    }
    final routes = query == null
        ? const AsyncLoading<List<RouteOption>>()
        : ref.watch(routeOptionsProvider(query));
    final options = routes.value ?? const <RouteOption>[];
    final height = MediaQuery.sizeOf(context).height;

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Semantics(
              label: l10n.routeMap(widget.destination.name),
              child: CtMap(
                polylines: _polylines(context, options),
                markers: _markers(context, options),
                padding: EdgeInsets.only(
                  top: 150,
                  bottom: height - CtSize.routeSheetTop,
                ),
                onMapCreated: (map) {
                  _map = map;
                  _fit(options);
                },
              ),
            ),
          ),
          Positioned(
            left: 12,
            right: 12,
            top: MediaQuery.paddingOf(context).top + 6,
            child: _Header(
              destination: widget.destination.name,
              swapped: _swapped,
              onSwap: () => setState(() => _swapped = !_swapped),
              onOptions: () => context.push(
                routePrefsRoute(
                  hasTolls: switch (routes.value) {
                    final r? when r.isNotEmpty && _mode.drives =>
                      r[_selected.clamp(0, r.length - 1)].hasTolls,
                    _ => null,
                  },
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _Sheet(
              loading: routes.isLoading,
              modes: ModeSelector(
                mode: _mode,
                onChanged: (m) => setState(() => _mode = m),
              ),
              child: switch (routes) {
                _ when query == null => _Loading(message: l10n.findingYou),
                AsyncError() => _NoRoute(
                  title: l10n.noRouteTitle(widget.destination.name),
                  body: l10n.noRouteBody,
                  onRetry: () => ref.invalidate(routeOptionsProvider(query)),
                ),
                AsyncData(value: final r) when r.isEmpty => _NoRoute(
                  title: l10n.noRoutesFound(widget.destination.name),
                  body: l10n.noRoutesFoundBody,
                ),
                AsyncData(value: final r) => _Options(
                  destination: widget.destination.name,
                  routes: r,
                  selected: _selected.clamp(0, r.length - 1),
                  onSelect: _select,
                  onStart: _start,
                ),
                _ => _Loading(message: l10n.findingRoutes),
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Alternatives in altRoute; the selected one last (on top) in go, with
  /// slow and jammed stretches over it (DESIGN §3 `RouteLayer`, §2.4).
  Set<Polyline> _polylines(BuildContext context, List<RouteOption> routes) {
    final go = context.goColors;
    final tones = context.tones;
    final selected = _selected.clamp(0, routes.isEmpty ? 0 : routes.length - 1);
    List<LatLng> latLngs(List<LatLngPoint> pts) => [
      for (final p in pts) LatLng(p.lat, p.lng),
    ];
    Polyline line(
      String id,
      RouteOption r,
      int i,
      Color color,
      double width,
      int z,
    ) => Polyline(
      polylineId: PolylineId(id),
      points: latLngs(r.points),
      color: color,
      width: width.round(),
      zIndex: z,
      consumeTapEvents: true,
      onTap: () => _select(i),
    );

    return {
      for (final (i, r) in routes.indexed)
        if (i != selected) ...[
          line('alt-casing-$i', r, i, go.routeCasing, CtSize.altCasing, 1),
          line('alt-$i', r, i, go.altRoute, CtSize.altLine, 2),
        ],
      if (routes.isNotEmpty) ...[
        line(
          'sel-casing',
          routes[selected],
          selected,
          go.routeCasing,
          CtSize.routeCasing,
          3,
        ),
        line('sel', routes[selected], selected, go.go, CtSize.routeLine, 4),
        for (final (j, t) in routes[selected].traffic.indexed)
          if (t.level != TrafficLevel.clear)
            Polyline(
              polylineId: PolylineId('traffic-$j'),
              points: latLngs(
                routes[selected].points.sublist(
                  t.start.clamp(0, routes[selected].points.length),
                  (t.end + 1).clamp(0, routes[selected].points.length),
                ),
              ),
              color: t.level == TrafficLevel.heavy
                  ? tones.red.chart
                  : tones.orange.chart,
              width: CtSize.routeLine.round(),
              zIndex: 5,
            ),
      ],
    };
  }

  Set<Marker> _markers(BuildContext context, List<RouteOption> routes) {
    final l10n = context.l10n;
    final brightness = Theme.of(context).brightness;
    final selected = _selected.clamp(0, routes.isEmpty ? 0 : routes.length - 1);
    final pin = _icons['pin|${brightness.name}'];
    return {
      for (final (i, r) in routes.indexed)
        if (r.points.isNotEmpty)
          if (_icons[_bubbleKey(
                formatDuration(r.duration),
                i == selected,
                brightness,
              )]
              case final icon?)
            Marker(
              markerId: MarkerId('eta-$i'),
              // Halfway along, where the routes are most apart.
              position: _at(r.points[r.points.length ~/ 2]),
              icon: icon,
              anchor: const Offset(0.5, 0.5),
              zIndexInt: i == selected ? 3 : 2,
              infoWindow: InfoWindow(
                title: l10n.routeLabel(
                  i + 1,
                  formatDuration(r.duration),
                  '',
                  '',
                ),
              ),
              consumeTapEvents: true,
              onTap: () => _select(i),
            ),
      if (pin != null &&
          routes.isNotEmpty &&
          routes[selected].points.isNotEmpty)
        Marker(
          markerId: const MarkerId('destination'),
          // Default anchor (0.5, 1): the pin's tip.
          position: _at(routes[selected].points.last),
          icon: pin,
          zIndexInt: 4,
          infoWindow: InfoWindow(
            title: _swapped ? l10n.yourLocation : widget.destination.name,
          ),
          consumeTapEvents: true,
        ),
    };
  }

  static LatLng _at(LatLngPoint p) => LatLng(p.lat, p.lng);
}

/// From and to, with back and swap (canvas header card).
class _Header extends StatelessWidget {
  const new({
    required this.destination,
    required this.swapped,
    required this.onSwap,
    required this.onOptions,
  });

  final String destination;
  final bool swapped;
  final VoidCallback onSwap;
  final VoidCallback onOptions;

  @override
  Widget build(BuildContext context) {
    final c = context.ctColors;
    final go = context.goColors;
    final l10n = context.l10n;
    final you = _End(
      label: l10n.yourLocation,
      dot: BoxDecoration(
        color: go.go,
        shape: BoxShape.circle,
        boxShadow: [BoxShadow(color: go.goHalo, spreadRadius: 3)],
      ),
    );
    final there = _End(
      label: destination,
      dot: BoxDecoration(color: c.ink, borderRadius: BorderRadius.circular(3)),
    );
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: c.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        shadows: context.shadows.floating,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(2, 6, 6, 6),
        child: Row(
          children: [
            IconButton(
              tooltip: l10n.back,
              onPressed: () => context.pop(),
              icon: CtIconView(CtIcon.back, size: 24, color: c.ink),
            ),
            Expanded(
              child: Column(
                children: [
                  if (swapped) there else you,
                  Divider(height: 1, color: c.fill),
                  if (swapped) you else there,
                ],
              ),
            ),
            IconButton(
              tooltip: l10n.routeOptions,
              onPressed: onOptions,
              icon: CtIconView(CtIcon.sliders, size: 22, color: c.ink),
            ),
            Semantics(
              button: true,
              label: l10n.swapEnds,
              excludeSemantics: true,
              child: Material(
                color: c.fill,
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onSwap,
                  child: SizedBox.square(
                    dimension: CtSize.iconButtonSm,
                    child: CtIconView(CtIcon.swap, size: 24, color: c.ink),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _End extends StatelessWidget {
  const new({required this.label, required this.dot});

  final String label;
  final BoxDecoration dot;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: CtSize.target,
    child: Row(
      children: [
        const SizedBox(width: 6),
        Container(width: 12, height: 12, decoration: dot),
        const SizedBox(width: 18),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: CtText.body.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );
}

/// The non-modal bottom sheet: handle, modes, then [child]; a 4 px go bar
/// sweeps across the top while loading (DESIGN §5).
class _Sheet extends StatelessWidget {
  const new({required this.loading, required this.modes, required this.child});

  final bool loading;
  final Widget modes;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.ctColors;
    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(CtRadius.r32),
        ),
        boxShadow: context.shadows.floating,
      ),
      clipBehavior: Clip.antiAlias,
      padding: EdgeInsets.only(
        bottom: MediaQuery.paddingOf(context).bottom + CtSpacing.cardPad,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 4,
            child: loading
                ? LinearProgressIndicator(
                    color: context.goColors.go,
                    backgroundColor: Colors.transparent,
                  )
                : null,
          ),
          Center(
            child: Container(
              width: 40,
              height: 5,
              margin: const EdgeInsets.only(top: 6),
              decoration: BoxDecoration(
                color: c.border.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          const SizedBox(height: 10),
          modes,
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _Options extends ConsumerWidget {
  const new({
    required this.destination,
    required this.routes,
    required this.selected,
    required this.onSelect,
    required this.onStart,
  });

  final String destination;
  final List<RouteOption> routes;
  final int selected;
  final ValueChanged<int> onSelect;
  final ValueChanged<RouteOption> onStart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.ctColors;
    final l10n = context.l10n;
    final fastest = routes
        .map((r) => r.duration)
        .reduce((a, b) => a < b ? a : b);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, r) in routes.indexed)
          RouteOptionCard(
            route: r,
            index: i,
            fastest: fastest,
            selected: i == selected,
            onTap: () => onSelect(i),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            CtSpacing.screenX,
            6,
            CtSpacing.screenX,
            0,
          ),
          child: Row(
            spacing: 10,
            children: [
              Expanded(
                child: CtButton(
                  icon: CtIconView(CtIcon.go, size: 20, color: c.onInk),
                  label: l10n.startIn(
                    formatDuration(routes[selected].duration),
                  ),
                  onPressed: () => onStart(routes[selected]),
                ),
              ),
              Semantics(
                button: true,
                label: l10n.shareEta,
                excludeSemantics: true,
                child: Material(
                  color: c.fill,
                  borderRadius: BorderRadius.circular(CtRadius.r22),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => unawaited(
                      showShareSheet(
                        context,
                        trip: (
                          destination: destination,
                          eta: ref
                              .read(clockProvider)
                              .now()
                              .add(routes[selected].duration),
                        ),
                      ),
                    ),
                    child: SizedBox.square(
                      dimension: CtSize.button,
                      child: CtIconView(CtIcon.share, size: 24, color: c.ink),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// `RoutesLoading`: skeleton cards and a disabled Start.
class _Loading extends StatelessWidget {
  const new({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final c = context.ctColors;
    return Semantics(
      liveRegion: true,
      label: message,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 6, 24, 8),
            child: Text(message, style: CtText.chip.copyWith(color: c.muted)),
          ),
          for (final (a, b) in const [(0.34, 0.72), (0.28, 0.60), (0.31, 0.66)])
            Container(
              margin: const EdgeInsets.fromLTRB(
                CtSpacing.screenX,
                0,
                CtSpacing.screenX,
                8,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: c.fill2,
                borderRadius: BorderRadius.circular(CtRadius.r22),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 10,
                children: [
                  Skeleton(width: a, height: 20),
                  Skeleton(width: b, height: 12),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              CtSpacing.screenX,
              6,
              CtSpacing.screenX,
              0,
            ),
            child: CtButton(label: context.l10n.start, onPressed: null),
          ),
        ],
      ),
    );
  }
}

/// `NoRoute`: what happened, what still works, and one action.
class _NoRoute extends StatelessWidget {
  const new({required this.title, required this.body, this.onRetry});

  final String title;
  final String body;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final c = context.ctColors;
    final red = context.tones.red;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        Center(
          child: Container(
            width: CtSize.stateIconSm,
            height: CtSize.stateIconSm,
            decoration: BoxDecoration(color: red.tile, shape: BoxShape.circle),
            child: CtIconView(
              CtIcon.signpost,
              size: 34,
              color: red.fg,
              stroke: CtIconStroke.state,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(32, 22, 32, 0),
          child: Column(
            spacing: 8,
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                style: CtText.heroValue.copyWith(letterSpacing: 0),
              ),
              Text(
                body,
                textAlign: TextAlign.center,
                style: CtText.body.copyWith(color: c.muted, height: 1.5),
              ),
            ],
          ),
        ),
        if (onRetry case final retry?)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              CtSpacing.screenX,
              20,
              CtSpacing.screenX,
              0,
            ),
            child: CtButton(
              icon: CtIconView(CtIcon.retry, size: 20, color: c.onInk),
              label: context.l10n.tryAgain,
              onPressed: retry,
            ),
          ),
      ],
    );
  }
}
