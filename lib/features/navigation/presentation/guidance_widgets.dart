import 'package:ctrlgo/core/format/distance.dart';
import 'package:ctrlgo/core/format/duration.dart';
import 'package:ctrlgo/core/theme/ct_colors.dart';
import 'package:ctrlgo/core/theme/ct_radius.dart';
import 'package:ctrlgo/core/theme/ct_shadows.dart';
import 'package:ctrlgo/core/theme/ct_spacing.dart';
import 'package:ctrlgo/core/theme/ct_text.dart';
import 'package:ctrlgo/core/theme/ct_tones.dart';
import 'package:ctrlgo/core/theme/go_colors.dart';
import 'package:ctrlgo/core/widgets/ct_icon.dart';
import 'package:ctrlgo/features/navigation/domain/guidance_engine.dart';
import 'package:ctrlgo/features/routes/domain/route_option.dart';
import 'package:ctrlgo/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// The arrow for a manoeuvre; close relatives share one.
CtIcon maneuverIcon(Maneuver m) => switch (m) {
  Maneuver.turnLeft => CtIcon.turnLeft,
  Maneuver.turnRight => CtIcon.turnRight,
  Maneuver.slightLeft ||
  Maneuver.rampLeft ||
  Maneuver.forkLeft ||
  Maneuver.merge => CtIcon.turnSlightLeft,
  Maneuver.slightRight ||
  Maneuver.rampRight ||
  Maneuver.forkRight => CtIcon.turnSlightRight,
  Maneuver.sharpLeft => CtIcon.turnSharpLeft,
  Maneuver.sharpRight => CtIcon.turnSharpRight,
  Maneuver.uTurnLeft || Maneuver.uTurnRight => CtIcon.turnU,
  Maneuver.roundaboutLeft || Maneuver.roundaboutRight => CtIcon.turnRoundabout,
  Maneuver.arrive => CtIcon.location,
  Maneuver.depart ||
  Maneuver.straight ||
  Maneuver.nameChange ||
  Maneuver.ferry ||
  Maneuver.unknown => CtIcon.turnStraight,
};

/// What to say for [step]: the provider's words, or a plain fallback.
String instructionFor(
  RouteStep step,
  AppLocalizations l10n, {
  required String destination,
}) {
  if (step.maneuver == Maneuver.arrive) return l10n.arriveAt(destination);
  if (step.instruction.isNotEmpty) return step.instruction;
  return switch (step.maneuver) {
    Maneuver.turnLeft || Maneuver.sharpLeft => l10n.maneuverLeft,
    Maneuver.turnRight || Maneuver.sharpRight => l10n.maneuverRight,
    Maneuver.slightLeft ||
    Maneuver.rampLeft ||
    Maneuver.forkLeft => l10n.maneuverKeepLeft,
    Maneuver.slightRight ||
    Maneuver.rampRight ||
    Maneuver.forkRight => l10n.maneuverKeepRight,
    Maneuver.uTurnLeft || Maneuver.uTurnRight => l10n.maneuverUTurn,
    Maneuver.roundaboutLeft ||
    Maneuver.roundaboutRight => l10n.maneuverRoundabout,
    _ => l10n.maneuverStraight,
  };
}

/// The road name alone, for the "Then" strip: "Jalan Ampang" from "Turn
/// left onto Jalan Ampang".
String roadOf(String instruction) {
  for (final word in [' onto ', ' on ', ' towards ']) {
    final i = instruction.indexOf(word);
    if (i >= 0) return instruction.substring(i + word.length);
  }
  return instruction;
}

/// DESIGN §3 `TurnBanner` (canvas `.turn`): the next manoeuvre, how far,
/// and what to do, in white on the hero colour. A polite live region, so
/// screen readers announce each new instruction (DESIGN §7).
class TurnBanner extends StatelessWidget {
  const new({
    required this.guidance,
    required this.destination,
    this.rerouting = false,
    this.missed,
    super.key,
  });

  /// Null while waiting for the first fix.
  final GuidanceState? guidance;
  final String destination;

  /// `NavReroute`: a spinner, "Rerouting…" and what you missed.
  final bool rerouting;
  final RouteStep? missed;

  @override
  Widget build(BuildContext context) {
    final c = context.ctColors;
    final go = context.goColors;
    final l10n = context.l10n;
    final g = rerouting ? null : guidance;
    final instruction = switch ((rerouting, g)) {
      (true, _) => switch (missed) {
        final m? when m.instruction.isNotEmpty => l10n.missedTurnOnto(
          roadOf(m.instruction),
        ),
        _ => l10n.leftRoute,
      },
      (false, null) => l10n.waitingForGps,
      (false, final g?) => instructionFor(
        g.next,
        l10n,
        destination: destination,
      ),
    };
    final (number, unit) = g == null ? ('', '') : distanceParts(g.toNextM);

    return Semantics(
      liveRegion: true,
      container: true,
      label: switch ((rerouting, g)) {
        (true, _) => '${l10n.rerouting} $instruction',
        (false, null) => instruction,
        (false, _) => l10n.turnIn('$number $unit', instruction),
      },
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          color: c.hero,
          borderRadius: BorderRadius.circular(CtRadius.r28),
          boxShadow: [
            BoxShadow(
              offset: const Offset(0, 12),
              blurRadius: 30,
              color: c.hero.withValues(alpha: 0.3),
            ),
          ],
        ),
        child: Row(
          spacing: CtSpacing.cardPad,
          children: [
            Container(
              width: CtSize.turnTile,
              height: CtSize.turnTile,
              decoration: BoxDecoration(
                color: go.heroTile,
                borderRadius: BorderRadius.circular(20),
              ),
              child: rerouting
                  ? _Spinning(
                      child: CtIconView(
                        CtIcon.retry,
                        size: CtSize.turnGlyph,
                        color: go.onHero,
                        stroke: 2.6,
                      ),
                    )
                  : CtIconView(
                      g == null
                          ? CtIcon.turnStraight
                          : maneuverIcon(g.next.maneuver),
                      size: CtSize.turnGlyph,
                      color: go.onHero,
                      stroke: 2.6,
                    ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (rerouting)
                    Text(
                      l10n.rerouting,
                      style: CtText.turnDistance.copyWith(
                        fontSize: 24,
                        color: go.onHero,
                      ),
                    ),
                  if (g != null)
                    Text.rich(
                      TextSpan(
                        text: number,
                        children: [
                          TextSpan(
                            text: ' $unit',
                            style: CtText.rowTitle.copyWith(
                              color: go.heroMuted,
                              letterSpacing: 0,
                            ),
                          ),
                        ],
                      ),
                      style: CtText.turnDistance.copyWith(
                        color: go.onHero,
                        height: 1.05,
                      ),
                    ),
                  Text(
                    instruction,
                    // DESIGN §7: at big text sizes the street name gives
                    // way before the distance does.
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: CtText.rowTitle.copyWith(
                      color: go.onHero,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// DESIGN §3 `ThenStrip` (canvas `.then`): the manoeuvre after next,
/// tucked under the banner.
class ThenStrip extends StatelessWidget {
  const new({required this.step, required this.destination, super.key});

  final RouteStep step;
  final String destination;

  @override
  Widget build(BuildContext context) {
    final go = context.goColors;
    final l10n = context.l10n;
    final style = CtText.meta.copyWith(
      color: go.onThenStrip,
      fontWeight: FontWeight.w600,
    );
    return Container(
      // The top 18 px hide under the banner's rounded corner.
      padding: const EdgeInsets.fromLTRB(14, 14 + 18, 14, 8),
      decoration: BoxDecoration(
        color: go.thenStrip,
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(CtRadius.r18),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          Text(l10n.thenLabel, style: style),
          CtIconView(
            maneuverIcon(step.maneuver),
            size: 16,
            color: go.onThenStrip,
            stroke: CtIconStroke.fab,
          ),
          Flexible(
            child: Text(
              step.maneuver == Maneuver.arrive
                  ? destination
                  : roadOf(
                      instructionFor(step, l10n, destination: destination),
                    ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style,
            ),
          ),
        ],
      ),
    );
  }
}

/// DESIGN §3 `SpeedBadge` (canvas `.spd`): your speed in a white disc,
/// red with "Slow down" while speeding (US-3). Speeding is announced at
/// once to screen readers (DESIGN §7: speeding alerts are assertive).
class SpeedBadge extends StatelessWidget {
  const new({
    required this.kmh,
    this.speeding = false,
    this.limitKmh,
    super.key,
  });

  final int kmh;
  final bool speeding;
  final int? limitKmh;

  @override
  Widget build(BuildContext context) {
    final c = context.ctColors;
    final l10n = context.l10n;
    final fg = speeding ? c.onInk : c.ink;
    return Semantics(
      liveRegion: speeding,
      label: speeding && limitKmh != null
          ? l10n.speedingLabel(kmh, limitKmh!)
          : l10n.speedNow(kmh),
      excludeSemantics: true,
      child: Container(
        width: CtSize.speedBadge,
        height: CtSize.speedBadge,
        decoration: ShapeDecoration(
          color: speeding ? c.negative : c.surface,
          shape: const CircleBorder(),
          shadows: context.shadows.floating,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '$kmh',
              style: CtText.heroValue.copyWith(
                height: 1,
                letterSpacing: 0,
                color: fg,
              ),
            ),
            Text(
              speeding ? l10n.slowDown : l10n.kmh,
              style: CtText.small.copyWith(
                fontSize: speeding ? 9 : 10,
                color: speeding ? fg : c.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// DESIGN §3 `LimitSign` (canvas `.lim`): the posted limit, as the road
/// sign looks, the same in both themes.
class LimitSign extends StatelessWidget {
  const new({required this.limit, super.key});

  final int limit;

  @override
  Widget build(BuildContext context) {
    final go = context.goColors;
    return Semantics(
      label: context.l10n.speedLimit(limit),
      excludeSemantics: true,
      child: Container(
        width: CtSize.limitSign,
        height: CtSize.limitSign,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: go.limitFill,
          shape: BoxShape.circle,
          border: Border.all(color: go.limitRing, width: 4),
        ),
        child: Text(
          '$limit',
          style: CtText.rowTitle.copyWith(
            fontWeight: FontWeight.w700,
            color: go.limitText,
          ),
        ),
      ),
    );
  }
}

/// DESIGN §3 `NavPanel` (canvas `.navb`): arrival time, time and distance
/// left, and End.
class NavPanel extends StatelessWidget {
  const new({
    required this.guidance,
    required this.route,
    required this.onEnd,
    super.key,
  });

  final GuidanceState? guidance;
  final RouteOption route;
  final VoidCallback onEnd;

  @override
  Widget build(BuildContext context) {
    final c = context.ctColors;
    final go = context.goColors;
    final l10n = context.l10n;
    final g = guidance;
    final remaining = g?.remaining ?? route.duration;
    final remainingM = g?.remainingM ?? route.distanceM.toDouble();
    final eta = g?.eta;

    return Container(
      padding: EdgeInsets.fromLTRB(
        CtSpacing.screenX,
        10,
        CtSpacing.screenX,
        MediaQuery.paddingOf(context).bottom + CtSpacing.cardPad,
      ),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(CtRadius.r32),
        ),
        boxShadow: context.shadows.floating,
      ),
      child: Row(
        spacing: CtSpacing.cardGap,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (eta != null)
                  Text.rich(
                    TextSpan(
                      text: DateFormat.jm(l10n.localeName)
                          .format(eta.toLocal()),
                      children: [
                        TextSpan(
                          text: ' ${l10n.arrival}',
                          style: CtText.body.copyWith(
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0,
                            color: c.muted,
                          ),
                        ),
                      ],
                    ),
                    style: CtText.eta.copyWith(height: 1.1),
                  ),
                const SizedBox(height: 2),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: formatDuration(remaining),
                        style: TextStyle(
                          color: c.positive,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      TextSpan(
                        text: [
                          '',
                          formatDistance(remainingM.round()),
                          if (route.via.isNotEmpty) l10n.viaRoad(route.via),
                        ].join(' · '),
                      ),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: CtText.chip.copyWith(
                    color: c.muted,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          FilledButton(
            onPressed: onEnd,
            style: FilledButton.styleFrom(
              backgroundColor: go.endFill,
              foregroundColor: go.onHero,
              minimumSize: const Size(0, CtSize.endButton),
              padding: const EdgeInsets.symmetric(horizontal: 22),
              shape: const StadiumBorder(),
              textStyle: CtText.rowTitle,
            ),
            child: Text(l10n.endNavigation),
          ),
        ],
      ),
    );
  }
}

/// Turns its child once a second (DESIGN §6 reroute spinner); still when
/// the system asks for reduced motion.
class _Spinning extends StatefulWidget {
  const new({required this.child});

  final Widget child;

  @override
  State<_Spinning> createState() => _SpinningState();
}

class _SpinningState extends State<_Spinning>
    with SingleTickerProviderStateMixin {
  late final _turn = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _turn.stop();
    } else if (!_turn.isAnimating) {
      _turn.repeat();
    }
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      RotationTransition(turns: _turn, child: widget.child);
}

/// The `NavReroute` card: the new route's time change, road and arrival.
class RerouteCard extends StatelessWidget {
  const new({
    required this.change,
    required this.via,
    required this.eta,
    required this.onOk,
    super.key,
  });

  final Duration change;
  final String via;
  final DateTime eta;
  final VoidCallback onOk;

  @override
  Widget build(BuildContext context) {
    final c = context.ctColors;
    final green = context.tones.green;
    final l10n = context.l10n;
    final time = DateFormat.jm(l10n.localeName).format(eta.toLocal());
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
        decoration: ShapeDecoration(
          color: c.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(CtRadius.r22),
          ),
          shadows: context.shadows.floating,
        ),
        child: Row(
          spacing: CtSpacing.cardGap,
          children: [
            Container(
              width: CtSize.tileMd,
              height: CtSize.tileMd,
              decoration: BoxDecoration(
                color: green.tile,
                borderRadius: BorderRadius.circular(CtRadius.r13),
              ),
              child: CtIconView(
                CtIcon.check,
                size: 19,
                color: green.fg,
                stroke: CtIconStroke.tile,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.newRoute(changeLabel(change, l10n)),
                    style: CtText.body.copyWith(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    via.isEmpty
                        ? l10n.arriveTime(time)
                        : l10n.newRouteDetail(via, time),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: CtText.meta.copyWith(color: c.muted),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: onOk,
              style: TextButton.styleFrom(
                backgroundColor: c.fill,
                foregroundColor: c.ink,
                minimumSize: const Size(CtSize.target, CtSize.pillSm),
                shape: const StadiumBorder(),
                textStyle: CtText.chip,
              ),
              child: Text(l10n.ok),
            ),
          ],
        ),
      ),
    );
  }
}

/// "+2 min", "−3 min" or "same time" against the old route.
String changeLabel(Duration change, AppLocalizations l10n) {
  final minutes = (change.inSeconds / 60).round();
  if (minutes > 0) return l10n.minutesLonger(minutes);
  if (minutes < 0) return l10n.minutesShorter(-minutes);
  return l10n.sameTime;
}
