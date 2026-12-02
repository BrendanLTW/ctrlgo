import 'dart:async';

import 'package:ctrlgo/app/app_shell.dart';
import 'package:ctrlgo/core/theme/ct_spacing.dart';
import 'package:ctrlgo/core/theme/go_colors.dart';
import 'package:ctrlgo/core/widgets/ct_icon.dart';
import 'package:ctrlgo/features/map/presentation/ct_map.dart';
import 'package:ctrlgo/features/map/presentation/location_puck.dart';
import 'package:ctrlgo/features/map/presentation/map_button.dart';
import 'package:ctrlgo/features/navigation/presentation/arrived_screen.dart';
import 'package:ctrlgo/features/navigation/presentation/guidance_widgets.dart';
import 'package:ctrlgo/features/navigation/presentation/navigation_session.dart';
import 'package:ctrlgo/features/navigation/presentation/voice_guidance.dart';
import 'package:ctrlgo/features/routes/domain/route_option.dart';
import 'package:ctrlgo/features/sharing/presentation/sharing_feedback.dart';
import 'package:ctrlgo/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

const navigatePath = '/navigate';

/// `Navigate` artboard (US-3, FR-04): the map follows you, the banner
/// says what's next, the panel says when you'll arrive. Mute, report,
/// lanes and the chips below the ETA arrive with their own tasks.
class NavigateScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<NavigateScreen> createState() => _NavigateScreenState();
}

class _NavigateScreenState extends ConsumerState<NavigateScreen> {
  GoogleMapController? _map;

  void _follow(NavSession? session) {
    final g = session?.guidance;
    if (g == null) return;
    unawaited(
      _map?.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: LatLng(g.snapped.lat, g.snapped.lng),
            zoom: 17,
            // Heading up, so "right" on screen is right on the road.
            bearing: session?.position?.headingDeg ?? 0,
          ),
        ),
      ),
    );
  }

  void _end() {
    ref.read(navigationSessionProvider.notifier).end();
    context.go(AppTab.explore.path);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    ref.listen(navigationSessionProvider, (prev, next) {
      _follow(next);
      // Arrived: hand over to the summary (US-3, `Arrived`).
      if (prev?.arrivedAt == null && next?.arrivedAt != null) {
        context.pushReplacement(arrivedPath);
      }
    });
    final muted = ref.watch(voiceMutedProvider);
    final session = ref.watch(navigationSessionProvider);
    if (session == null) {
      // Opened without a drive (e.g. after End elsewhere): nothing to show.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.go(AppTab.explore.path);
      });
      return const Scaffold();
    }
    final g = session.guidance;
    final speed = session.position?.speedKmh;
    final top = MediaQuery.paddingOf(context).top;

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Semantics(
              label: l10n.navigatingTo(session.destination),
              child: CtMap(
                polylines: _lines(context, session),
                markers: _puck(context, session),
                // Keep you below the banner and above the panel.
                padding: EdgeInsets.only(top: top + 220, bottom: 180),
                onMapCreated: (map) {
                  _map = map;
                  _follow(session);
                },
              ),
            ),
          ),
          Positioned(
            left: 12,
            right: 12,
            top: top + 6,
            // Laid out bottom-up so the banner, listed last, paints over
            // the top of the "Then" strip tucked under it.
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              verticalDirection: VerticalDirection.up,
              children: [
                if (session.notice case final n?)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 0, 4, 0),
                    child: RerouteCard(
                      change: n.change,
                      via: n.via,
                      eta: n.eta,
                      onOk: ref
                          .read(navigationSessionProvider.notifier)
                          .dismissNotice,
                    ),
                  ),
                if (g?.then case final then? when !session.rerouting)
                  Transform.translate(
                    offset: const Offset(16, -18),
                    child: ThenStrip(
                      step: then,
                      destination: session.destination,
                    ),
                  )
                else
                  const SizedBox(height: 12),
                TurnBanner(
                  guidance: g,
                  destination: session.destination,
                  rerouting: session.rerouting,
                  missed: session.missed,
                ),
              ],
            ),
          ),
          Positioned(
            right: CtSpacing.screenX,
            top: top + 240,
            child: Column(
              spacing: 10,
              children: [
                MapButton(
                  icon: muted ? CtIcon.voiceOff : CtIcon.voiceOn,
                  label: muted ? l10n.voiceOffUnmute : l10n.voiceOnMute,
                  active: !muted,
                  onPressed: () =>
                      unawaited(ref.read(voiceMutedProvider.notifier).toggle()),
                ),
                MapButton(
                  icon: CtIcon.map,
                  label: l10n.routeOverview,
                  onPressed: () => context.pop(),
                ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Limit sign above the speed badge, as on the canvas.
                if (session.limitKmh case final limit?)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 0, 12),
                    child: LimitSign(limit: limit),
                  ),
                if (speed != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      CtSpacing.screenX,
                      0,
                      0,
                      CtSpacing.cardGap,
                    ),
                    child: SpeedBadge(
                      kmh: speed.round(),
                      speeding: session.speeding,
                      limitKmh: session.limitKmh,
                    ),
                  ),
                // While you share: say so, and stop in one tap (3.7).
                const SharingBanner(compact: true),
                NavPanel(guidance: g, route: session.route, onEnd: _end),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Done in altRoute, still to go in go blue with its casing (DESIGN §3
  /// `RouteLayer`: travelled).
  Set<Polyline> _lines(BuildContext context, NavSession session) {
    final go = context.goColors;
    final pts = session.route.points;
    final g = session.guidance;
    LatLng at(LatLngPoint p) => LatLng(p.lat, p.lng);
    final snapped = g == null ? null : at(g.snapped);
    final done = g == null
        ? <LatLng>[]
        : [for (final p in pts.take(g.segment + 1)) at(p), snapped!];
    final ahead = g == null
        ? [for (final p in pts) at(p)]
        : [snapped!, for (final p in pts.skip(g.segment + 1)) at(p)];
    return {
      if (done.length > 1)
        Polyline(
          polylineId: const PolylineId('done'),
          points: done,
          color: go.altRoute.withValues(alpha: 0.8),
          width: CtSize.routeLine.round(),
          zIndex: 1,
        ),
      Polyline(
        polylineId: const PolylineId('ahead-casing'),
        points: ahead,
        color: go.routeCasing,
        width: CtSize.routeCasing.round(),
        zIndex: 2,
      ),
      Polyline(
        polylineId: const PolylineId('ahead'),
        points: ahead,
        color: go.go,
        width: CtSize.routeLine.round(),
        zIndex: 3,
      ),
    };
  }

  Set<Marker> _puck(BuildContext context, NavSession session) {
    final g = session.guidance;
    final icons = ref.watch(puckIconsProvider).value;
    if (g == null || icons == null) return const {};
    return {
      Marker(
        markerId: const MarkerId('me'),
        position: LatLng(g.snapped.lat, g.snapped.lng),
        icon: icons.navigating(Theme.of(context).brightness),
        rotation: session.position?.headingDeg ?? 0,
        anchor: const Offset(0.5, 0.5),
        flat: true,
        zIndexInt: 5,
        infoWindow: InfoWindow(title: context.l10n.yourLocation),
        consumeTapEvents: true,
      ),
    };
  }
}
