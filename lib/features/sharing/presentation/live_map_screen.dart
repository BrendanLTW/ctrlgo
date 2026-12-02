import 'dart:async';

import 'package:ctrlgo/app/dependencies.dart';
import 'package:ctrlgo/core/format/distance.dart';
import 'package:ctrlgo/core/format/duration.dart';
import 'package:ctrlgo/core/location/geo_math.dart';
import 'package:ctrlgo/core/location/geo_position.dart';
import 'package:ctrlgo/core/theme/ct_colors.dart';
import 'package:ctrlgo/core/theme/ct_radius.dart';
import 'package:ctrlgo/core/theme/ct_shadows.dart';
import 'package:ctrlgo/core/theme/ct_spacing.dart';
import 'package:ctrlgo/core/theme/ct_text.dart';
import 'package:ctrlgo/core/theme/ct_tones.dart';
import 'package:ctrlgo/core/theme/go_colors.dart';
import 'package:ctrlgo/core/widgets/ct_icon.dart';
import 'package:ctrlgo/features/friends/domain/friends.dart';
import 'package:ctrlgo/features/friends/presentation/friend_widgets.dart';
import 'package:ctrlgo/features/friends/presentation/friends_providers.dart';
import 'package:ctrlgo/features/map/presentation/ct_map.dart';
import 'package:ctrlgo/features/map/presentation/current_position.dart';
import 'package:ctrlgo/features/map/presentation/location_puck.dart';
import 'package:ctrlgo/features/map/presentation/map_button.dart';
import 'package:ctrlgo/features/routes/domain/route_option.dart';
import 'package:ctrlgo/features/routes/presentation/route_destination.dart';
import 'package:ctrlgo/features/sharing/domain/live_position.dart';
import 'package:ctrlgo/features/sharing/domain/share.dart';
import 'package:ctrlgo/features/sharing/presentation/friend_pins.dart';
import 'package:ctrlgo/features/sharing/presentation/notify_me.dart';
import 'package:ctrlgo/features/sharing/presentation/share_sheet.dart';
import 'package:ctrlgo/features/sharing/presentation/sharing_providers.dart';
import 'package:ctrlgo/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'live_map_screen.g.dart';

const liveMapPath = '/friends/map';

/// The live map, with [friend] selected.
String liveMapRoute([String? friend]) => Uri(
  path: liveMapPath,
  queryParameters: friend == null ? null : {'friend': friend},
).toString();

/// A friend sharing live with you, and where they are.
typedef LiveFriend = ({Friend friend, LivePosition position});

/// Friends sharing live with you who have a position yet, by name.
@riverpod
List<LiveFriend> liveFriends(Ref ref) {
  final shares = ref.watch(sharesWithMeProvider);
  return [
    for (final f in ref.watch(friendsProvider).value ?? const <Friend>[])
      if (shares[f.profile.uid]?.mode == ShareMode.live)
        if (ref.watch(friendPositionProvider(f.profile.uid)).value
            case final p?)
          (friend: f, position: p),
  ];
}

/// One painted pin per look, cached.
@Riverpod(keepAlive: true)
Future<PaintedPin> friendPinIcon(
  Ref ref, {
  required String uid,
  required String initial,
  required bool stale,
  required String? label,
  required Brightness brightness,
}) => ref
    .watch(friendPinPainterProvider)
    .pin(
      initial: initial,
      tone: friendToneOf(
        brightness == Brightness.dark ? CtTones.dark : CtTones.light,
        uid,
      ),
      stale: stale,
      brightness: brightness,
      label: label,
    );

/// Drive time from you to a friend's position. Callers round the spot, so
/// a friend creeping along doesn't cost a route call every update.
@riverpod
Future<Duration?> driveTimeTo(Ref ref, double lat, double lng) async {
  final here = ref.watch(currentPositionProvider).value;
  if (here == null) return null;
  return await ref
      .watch(travelTimeRepositoryProvider)
      .drivingTime(from: here, to: (lat: lat, lng: lng));
}

/// `LiveMap` artboard (FR-09): friends sharing live as pins, and a sheet
/// for the selected one with distance, ETA, battery and update age.
class LiveMapScreen extends ConsumerStatefulWidget {
  const new({this.friend, super.key});

  /// Selected first, e.g. from their row on Friends.
  final String? friend;

  @override
  ConsumerState<LiveMapScreen> createState() => _LiveMapScreenState();
}

class _LiveMapScreenState extends ConsumerState<LiveMapScreen> {
  late String? _selected = widget.friend;
  GoogleMapController? _map;

  /// Frames you and everyone sharing.
  Future<void> _showEveryone() async {
    final points = [
      for (final f in ref.read(liveFriendsProvider))
        LatLng(f.position.lat, f.position.lng),
      if (ref.read(currentPositionProvider).value case final me?)
        LatLng(me.lat, me.lng),
    ];
    if (points.isEmpty || _map == null) return;
    double lo(double Function(LatLng) f) =>
        points.map(f).reduce((a, b) => a < b ? a : b);
    double hi(double Function(LatLng) f) =>
        points.map(f).reduce((a, b) => a > b ? a : b);
    await _map!.animateCamera(
      points.length == 1
          ? CameraUpdate.newLatLngZoom(points.single, 15)
          : CameraUpdate.newLatLngBounds(
              LatLngBounds(
                southwest: LatLng(
                  lo((p) => p.latitude),
                  lo((p) => p.longitude),
                ),
                northeast: LatLng(
                  hi((p) => p.latitude),
                  hi((p) => p.longitude),
                ),
              ),
              64,
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.ctColors;
    final brightness = Theme.of(context).brightness;
    final live = ref.watch(liveFriendsProvider);
    final now =
        ref.watch(minuteTickProvider).value ?? ref.watch(clockProvider).now();
    final me = ref.watch(currentPositionProvider).value;
    final puck = ref.watch(puckIconsProvider).value;
    final selected =
        live.where((f) => f.friend.profile.uid == _selected).firstOrNull ??
        live.firstOrNull;

    final markers = <Marker>{
      for (final f in live)
        ?_pin(f, selected: f == selected, now: now, brightness: brightness),
      if (me != null && puck != null)
        Marker(
          markerId: const MarkerId('me'),
          position: LatLng(me.lat, me.lng),
          icon: puck.of(brightness, heading: me.headingDeg != null),
          rotation: me.headingDeg ?? 0,
          anchor: const Offset(0.5, 0.5),
          flat: true,
          infoWindow: InfoWindow(title: l10n.yourLocation),
          consumeTapEvents: true,
        ),
    };

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Semantics(
              label: l10n.friendsOnMap,
              child: CtMap(
                markers: markers,
                initialCamera: selected == null
                    ? defaultCamera
                    : CameraPosition(
                        target: LatLng(
                          selected.position.lat,
                          selected.position.lng,
                        ),
                        zoom: 13,
                      ),
                padding: const EdgeInsets.only(top: 110, bottom: 330),
                onMapCreated: (map) {
                  _map = map;
                  unawaited(_showEveryone());
                },
              ),
            ),
          ),
          // Canvas `.mtop`: the page fades into the map under the header.
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: 150,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.3, 1],
                    colors: [c.ground, c.ground.withValues(alpha: 0)],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                CtSpacing.screenX,
                6,
                CtSpacing.screenX,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    spacing: 10,
                    children: [
                      MapButton(
                        icon: CtIcon.back,
                        label: l10n.backToFriends,
                        onPressed: () => context.pop(),
                      ),
                      Expanded(child: _CountPill(live.length)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  MapButton(
                    icon: CtIcon.fit,
                    label: l10n.showEveryone,
                    onPressed: () => unawaited(_showEveryone()),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: selected == null
                ? const _NobodySheet()
                : _FriendSheet(selected, now: now, me: me),
          ),
        ],
      ),
    );
  }

  /// The pin for [f], once painted.
  Marker? _pin(
    LiveFriend f, {
    required bool selected,
    required DateTime now,
    required Brightness brightness,
  }) {
    final p = f.friend.profile;
    final stale = f.position.isStaleAt(now);
    final name = p.displayName.isEmpty ? p.username : p.displayName;
    final painted = ref
        .watch(
          friendPinIconProvider(
            uid: p.uid,
            initial: name.characters.first.toUpperCase(),
            stale: stale,
            label: selected ? name.split(' ').first : null,
            brightness: brightness,
          ),
        )
        .value;
    if (painted == null) return null;
    return Marker(
      markerId: MarkerId('friend-${p.uid}'),
      position: LatLng(f.position.lat, f.position.lng),
      icon: painted.icon,
      anchor: painted.anchor,
      // The selected one on top, then live ones over stale.
      zIndexInt: selected ? 3 : (stale ? 1 : 2),
      infoWindow: InfoWindow(
        title: context.l10n.friendPinLabel(name, _updated(context, f, now)),
      ),
      consumeTapEvents: true,
      onTap: () => setState(() => _selected = p.uid),
    );
  }
}

/// "Updated now" / "Updated 12 min ago".
String _updated(BuildContext context, LiveFriend f, DateTime now) {
  final age = now.difference(f.position.updatedAt);
  return age.inMinutes < 1
      ? context.l10n.updatedNow
      : context.l10n.updatedAgo(formatDuration(age));
}

/// The header pill: how many are sharing live.
class _CountPill extends StatelessWidget {
  const new(this.count);

  final int count;

  @override
  Widget build(BuildContext context) {
    final c = context.ctColors;
    return Container(
      height: CtSize.mapButton,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: ShapeDecoration(
        color: c.surface,
        shape: const StadiumBorder(),
        shadows: context.shadows.floating,
      ),
      child: Row(
        spacing: 8,
        children: [
          if (count > 0) const _Pulse(),
          Expanded(
            child: Text(
              context.l10n.friendsSharingLive(count),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: CtText.rowTitle.copyWith(fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }
}

/// Canvas `.pulse`: a green dot with a soft halo.
class _Pulse extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final green = context.tones.green.chart;
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        color: green,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(color: green.withValues(alpha: .2), spreadRadius: 4),
        ],
      ),
    );
  }
}

/// Canvas `.bs` for the selected friend.
class _FriendSheet extends ConsumerWidget {
  const new(this.f, {required this.now, required this.me});

  final LiveFriend f;
  final DateTime now;
  final GeoPosition? me;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.ctColors;
    final p = f.friend.profile;
    final pos = f.position;
    final stale = pos.isStaleAt(now);
    final speed = pos.speedKmh;
    final distance = me == null
        ? null
        : formatDistance(
            distanceMeters(me!.lat, me!.lng, pos.lat, pos.lng).round(),
          );
    // ~110 m grid, so a friend creeping along doesn't re-route every fix.
    double round(double v) => (v * 1000).roundToDouble() / 1000;
    final drive = ref
        .watch(driveTimeToProvider(round(pos.lat), round(pos.lng)))
        .value;
    final notifying = ref.watch(notifyMeProvider).contains(p.uid);
    final myShare = ref.watch(activeShareProvider);

    return _Sheet(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
          child: Row(
            spacing: 14,
            children: [
              FriendAvatar(p, size: 48, live: !stale),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: CtText.header.copyWith(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      speed != null && speed >= 5 && !stale
                          ? l10n.movingAt(speed.round())
                          : l10n.still,
                      style: CtText.meta.copyWith(color: c.muted),
                    ),
                  ],
                ),
              ),
              if (distance != null)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      distance,
                      style: CtText.header.copyWith(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      l10n.fromYou,
                      style: CtText.small.copyWith(color: c.muted),
                    ),
                  ],
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
          child: Wrap(
            spacing: 16,
            runSpacing: 4,
            children: [
              _Mini(
                CtIcon.clock,
                _updated(context, f, now),
                // Never colour alone: the words say how old.
                color: stale ? c.negative : c.muted,
              ),
              if (drive != null)
                _Mini(CtIcon.car, l10n.driveTime(formatDuration(drive))),
              if (pos.battery case final b?)
                _Mini(
                  CtIcon.battery,
                  l10n.batteryPercent(b),
                  semanticLabel: l10n.batteryLabel(b),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            CtSpacing.screenX,
            14,
            CtSpacing.screenX,
            0,
          ),
          child: Row(
            spacing: 10,
            children: [
              Expanded(
                child: _SheetButton(
                  icon: CtIcon.go,
                  label: l10n.directions,
                  onPressed: () => context.push(
                    RouteDestination(
                      p.displayName,
                      Waypoint.at(pos.lat, pos.lng),
                    ).location,
                  ),
                ),
              ),
              Expanded(
                child: _SheetButton(
                  icon: CtIcon.bell,
                  label: notifying ? l10n.notifying : l10n.notifyMe,
                  ghost: true,
                  selected: notifying,
                  onPressed: () => unawaited(
                    ref.read(notifyMeProvider.notifier).toggle(p.uid),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (myShare != null)
          _YouAreSharing(left: myShare.expiresAt.difference(now)),
      ],
    );
  }
}

class _NobodySheet extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => _Sheet(
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(24, 18, 24, 0),
        child: Text(
          context.l10n.nobodySharingLive,
          textAlign: TextAlign.center,
          style: CtText.body.copyWith(color: context.ctColors.muted),
        ),
      ),
    ],
  );
}

/// The rounded sheet with its handle.
class _Sheet extends StatelessWidget {
  const new({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.ctColors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(CtRadius.r32),
        ),
        boxShadow: context.shadows.floating,
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 5,
                  margin: const EdgeInsets.only(top: 10),
                  decoration: BoxDecoration(
                    color: c.border,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

/// Canvas `.mini`: a small icon and a fact.
class _Mini extends StatelessWidget {
  const new(this.icon, this.text, {this.color, this.semanticLabel});

  final CtIcon icon;
  final String text;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final fg = color ?? context.ctColors.muted;
    return Semantics(
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          CtIconView(icon, size: 15, color: fg),
          Text(text, style: CtText.meta.copyWith(color: fg)),
        ],
      ),
    );
  }
}

/// Canvas `.btn` / `.btn.ghost` with an icon.
class _SheetButton extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.ghost = false,
    this.selected = false,
  });

  final CtIcon icon;
  final String label;
  final VoidCallback onPressed;
  final bool ghost;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final c = context.ctColors;
    final fg = ghost ? c.ink : c.onInk;
    return Semantics(
      toggled: ghost ? selected : null,
      child: FilledButton.icon(
        onPressed: onPressed,
        icon: CtIconView(icon, size: 20, color: fg),
        label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
        style: FilledButton.styleFrom(
          backgroundColor: ghost ? c.fill : c.ink,
          foregroundColor: fg,
          minimumSize: const Size.fromHeight(CtSize.button),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(CtRadius.r22),
          ),
          textStyle: CtText.button,
        ),
      ),
    );
  }
}

/// Canvas `.shr` strip: your own share's time left, and Manage.
class _YouAreSharing extends StatelessWidget {
  const new({required this.left});

  final Duration left;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.ctColors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        CtSpacing.screenX,
        14,
        CtSpacing.screenX,
        0,
      ),
      child: Material(
        color: context.goColors.goSoft,
        borderRadius: BorderRadius.circular(CtRadius.r24),
        child: InkWell(
          borderRadius: BorderRadius.circular(CtRadius.r24),
          onTap: () => unawaited(showShareSheet(context)),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              spacing: 12,
              children: [
                const _Pulse(),
                Expanded(
                  child: Text(
                    l10n.youreSharingLeft(formatDuration(left)),
                    style: CtText.meta.copyWith(
                      color: c.ink,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  l10n.manage,
                  style: CtText.meta.copyWith(
                    color: c.ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
