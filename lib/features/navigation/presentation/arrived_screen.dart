import 'dart:async';

import 'package:ctrlgo/app/app_shell.dart';
import 'package:ctrlgo/app/dependencies.dart';
import 'package:ctrlgo/core/format/distance.dart';
import 'package:ctrlgo/core/theme/ct_colors.dart';
import 'package:ctrlgo/core/theme/ct_radius.dart';
import 'package:ctrlgo/core/theme/ct_shadows.dart';
import 'package:ctrlgo/core/theme/ct_spacing.dart';
import 'package:ctrlgo/core/theme/ct_text.dart';
import 'package:ctrlgo/core/theme/ct_tones.dart';
import 'package:ctrlgo/core/widgets/ct_button.dart';
import 'package:ctrlgo/core/widgets/ct_icon.dart';
import 'package:ctrlgo/features/friends/domain/friends.dart';
import 'package:ctrlgo/features/friends/presentation/friends_providers.dart';
import 'package:ctrlgo/features/map/presentation/ct_map.dart';
import 'package:ctrlgo/features/navigation/presentation/navigation_session.dart';
import 'package:ctrlgo/features/places/domain/parking.dart';
import 'package:ctrlgo/features/routes/domain/route_option.dart';
import 'package:ctrlgo/features/routes/presentation/route_destination.dart';
import 'package:ctrlgo/features/saved/domain/saved_place.dart';
import 'package:ctrlgo/features/saved/presentation/place_edit_screen.dart';
import 'package:ctrlgo/features/sharing/domain/share.dart';
import 'package:ctrlgo/features/sharing/presentation/sharing_feedback.dart';
import 'package:ctrlgo/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'arrived_screen.g.dart';

const arrivedPath = '/arrived';

/// The closest car park to where the drive ended.
@riverpod
Future<ParkingSpot?> parkingNear(Ref ref, LatLngPoint at) =>
    ref.read(nearbyParkingRepositoryProvider).nearest(at.lat, at.lng);

/// `Arrived` artboard: the trip in three numbers, parking nearby, save the
/// place or finish, and whether a trip share ended on arrival (FR-17).
class ArrivedScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(navigationSessionProvider);
    if (session == null || session.arrivedAt == null) {
      // Opened without a finished drive: nothing to sum up.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go(AppTab.explore.path);
      });
      return const Scaffold();
    }
    final l10n = context.l10n;
    final c = context.ctColors;
    final end = session.route.points.last;
    final parking = ref.watch(parkingNearProvider(end)).value;
    final arrivedAt = session.arrivedAt!;
    final took = arrivedAt.difference(session.startedAt);
    final (km, unit) = distanceParts(session.drivenM);

    void done() {
      ref.read(tripShareProvider.notifier).clear();
      ref.read(navigationSessionProvider.notifier).end();
      context.go(AppTab.explore.path);
    }

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: CtMap(
              initialCamera: CameraPosition(
                target: LatLng(end.lat, end.lng),
                zoom: 16,
              ),
              padding: EdgeInsets.only(
                bottom: MediaQuery.sizeOf(context).height * 0.5,
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: EdgeInsets.only(
                bottom: MediaQuery.paddingOf(context).bottom + 24,
              ),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(CtRadius.r32),
                ),
                boxShadow: context.shadows.floating,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
                    child: Row(
                      spacing: CtSpacing.cardPad,
                      children: [
                        Container(
                          width: CtSize.turnTile,
                          height: CtSize.turnTile,
                          decoration: BoxDecoration(
                            color: context.tones.green.tile,
                            shape: BoxShape.circle,
                          ),
                          child: CtIconView(
                            CtIcon.check,
                            size: 30,
                            color: c.positive,
                            stroke: CtIconStroke.fab,
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.youveArrived,
                                style: CtText.heroValue.copyWith(
                                  letterSpacing: 0,
                                ),
                              ),
                              Text(
                                session.destination,
                                style: CtText.chip.copyWith(
                                  color: c.muted,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      CtSpacing.screenX,
                      16,
                      CtSpacing.screenX,
                      0,
                    ),
                    child: Row(
                      spacing: 10,
                      children: [
                        _Stat(
                          label: l10n.statTime,
                          value: '${(took.inSeconds / 60).round()}',
                          unit: 'min',
                        ),
                        _Stat(label: l10n.statDistance, value: km, unit: unit),
                        _Stat(
                          label: l10n.statArrived,
                          value: DateFormat.jm(l10n.localeName)
                              .format(arrivedAt.toLocal()),
                        ),
                      ],
                    ),
                  ),
                  if (ref.watch(tripShareProvider) case final ended?)
                    _SharingEnded(ended),
                  if (parking != null)
                    _ParkingRow(
                      parking,
                      onTap: () => context.push(
                        RouteDestination(
                          parking.name,
                          Waypoint.place(parking.placeId),
                        ).location,
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      CtSpacing.screenX,
                      12,
                      CtSpacing.screenX,
                      0,
                    ),
                    child: Row(
                      spacing: 10,
                      children: [
                        Expanded(
                          child: FilledButton(
                            onPressed: () => context.push(
                              placeNewRoute(
                                prefill: SavedPlace(
                                  name: session.destination,
                                  lat: end.lat,
                                  lng: end.lng,
                                  placeId: switch (session.to) {
                                    WaypointPlace(:final placeId) => placeId,
                                    WaypointAt() => null,
                                  },
                                ),
                              ),
                            ),
                            style: FilledButton.styleFrom(
                              backgroundColor: c.fill,
                              foregroundColor: c.ink,
                              minimumSize: const Size.fromHeight(CtSize.button),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  CtRadius.r22,
                                ),
                              ),
                              textStyle: CtText.button,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              spacing: 8,
                              children: [
                                CtIconView(
                                  CtIcon.saved,
                                  size: 20,
                                  color: c.ink,
                                ),
                                Text(l10n.savePlace),
                              ],
                            ),
                          ),
                        ),
                        Expanded(
                          child: CtButton(label: l10n.done, onPressed: done),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Canvas `.stat`: a small label over a number with its unit.
class _Stat extends StatelessWidget {
  const new({required this.label, required this.value, this.unit});

  final String label;
  final String value;
  final String? unit;

  @override
  Widget build(BuildContext context) {
    final c = context.ctColors;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
        decoration: BoxDecoration(
          color: c.fill2,
          borderRadius: BorderRadius.circular(CtRadius.r24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label.toUpperCase(),
              style: CtText.label.copyWith(fontSize: 11, color: c.muted),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text.rich(
                TextSpan(
                  text: value,
                  children: [
                    if (unit case final u?)
                      TextSpan(
                        text: ' $u',
                        style: CtText.small.copyWith(color: c.muted),
                      ),
                  ],
                ),
                style: CtText.header.copyWith(height: 1.25),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ParkingRow extends StatelessWidget {
  const new(this.spot, {required this.onTap});

  final ParkingSpot spot;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.ctColors;
    final blue = context.tones.blue;
    final l10n = context.l10n;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 14, 18, 6),
        child: Row(
          spacing: 14,
          children: [
            Container(
              width: CtSize.tileMd,
              height: CtSize.tileMd,
              decoration: BoxDecoration(
                color: blue.tile,
                borderRadius: BorderRadius.circular(CtRadius.r13),
              ),
              child: CtIconView(
                CtIcon.parking,
                size: 19,
                color: blue.fg,
                stroke: CtIconStroke.tile,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.parkingNearby, style: CtText.rowTitle),
                  Text(
                    l10n.parkingDetail(spot.name, walkMinutes(spot.distanceM)),
                    style: CtText.meta.copyWith(color: c.muted),
                  ),
                ],
              ),
            ),
            CtIconView(
              CtIcon.chevronRight,
              size: 20,
              color: c.ink,
              stroke: CtIconStroke.chevron,
            ),
          ],
        ),
      ),
    );
  }
}

/// Canvas `.info`: the trip's ETA share ended when you arrived.
class _SharingEnded extends ConsumerWidget {
  const new(this.share);

  final Share share;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.ctColors;
    final names = {
      for (final f in ref.watch(friendsProvider).value ?? const <Friend>[])
        f.profile.uid: f.profile.displayName,
    };
    final who = [for (final id in share.audienceIds) ?names[id]].join(', ');
    return Container(
      margin: const EdgeInsets.fromLTRB(
        CtSpacing.screenX,
        14,
        CtSpacing.screenX,
        0,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: c.fill,
        borderRadius: BorderRadius.circular(CtRadius.r18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          CtIconView(CtIcon.shield, size: 20, color: c.ink2),
          Expanded(
            child: Semantics(
              liveRegion: true,
              child: Text(
                context.l10n.etaSharingEnded(who),
                style: CtText.meta.copyWith(
                  color: c.ink2,
                  fontWeight: FontWeight.w500,
                  height: 1.45,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
