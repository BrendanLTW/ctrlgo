import 'package:ctrlgo/core/format/distance.dart';
import 'package:ctrlgo/core/format/duration.dart';
import 'package:ctrlgo/core/theme/ct_colors.dart';
import 'package:ctrlgo/core/theme/ct_radius.dart';
import 'package:ctrlgo/core/theme/ct_spacing.dart';
import 'package:ctrlgo/core/theme/ct_text.dart';
import 'package:ctrlgo/core/theme/ct_tones.dart';
import 'package:ctrlgo/core/widgets/ct_icon.dart';
import 'package:ctrlgo/features/routes/domain/route_option.dart';
import 'package:ctrlgo/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// Travel modes in a sheet (DESIGN §3 `ModeSelector`, in-sheet variant on
/// `fill2`). A radio group for screen readers.
class ModeSelector extends StatelessWidget {
  const new({required this.mode, required this.onChanged, super.key});

  final TravelMode mode;
  final ValueChanged<TravelMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.ctColors;
    final l10n = context.l10n;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Semantics(
      label: l10n.travelMode,
      container: true,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: CtSpacing.screenX),
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: c.fill2,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          spacing: 6,
          children: [
            for (final (m, icon, label) in [
              (TravelMode.car, CtIcon.car, l10n.modeCar),
              (TravelMode.motorcycle, CtIcon.motorcycle, l10n.modeMotorcycle),
              (TravelMode.walk, CtIcon.walk, l10n.modeWalk),
            ])
              Expanded(
                child: Semantics(
                  inMutuallyExclusiveGroup: true,
                  checked: m == mode,
                  button: true,
                  label: label,
                  excludeSemantics: true,
                  child: Material(
                    color: m == mode
                        // Dark mode selects in ink, like the canvas.
                        ? (dark ? c.ink : c.surface)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(CtRadius.r16),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => onChanged(m),
                      child: SizedBox(
                        height: CtSize.modeButton,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          spacing: 1,
                          children: [
                            CtIconView(
                              icon,
                              size: 20,
                              color: _fg(c, selected: m == mode, dark: dark),
                            ),
                            Text(
                              label,
                              style: CtText.small.copyWith(
                                fontSize: 11,
                                color: _fg(c, selected: m == mode, dark: dark),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  static Color _fg(CtColors c, {required bool selected, required bool dark}) {
    if (!selected) return c.muted;
    return dark ? c.onInk : c.ink;
  }
}

/// One route to compare (DESIGN §3 `RouteOptionCard`, canvas `.ro`): time
/// and distance, a Fastest or "+n min" tag, and the traffic dot with the
/// road it takes. Selected cards get a 2 px ink ring.
class RouteOptionCard extends StatelessWidget {
  const new({
    required this.route,
    required this.index,
    required this.fastest,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final RouteOption route;
  final int index;

  /// The quickest duration among the options, for the "+n min" tag.
  final Duration fastest;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.ctColors;
    final l10n = context.l10n;
    final tones = context.tones;
    final extra = (route.duration - fastest).inMinutes;
    final isFastest = extra <= 0;
    final tagTone = isFastest
        ? tones.green
        : (selected ? tones.blue : tones.grey);
    final (dot, trafficText) = switch (route.worstTraffic) {
      TrafficLevel.clear => (tones.green, l10n.trafficClear),
      TrafficLevel.moderate => (tones.orange, l10n.trafficModerate),
      TrafficLevel.heavy => (tones.red, l10n.trafficHeavy),
    };
    final time = formatDuration(route.duration);
    final distance = formatDistance(route.distanceM);

    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: [
        l10n.routeLabel(index + 1, time, distance, trafficText),
        if (route.hasTolls) l10n.routeHasTolls,
      ].join(', '),
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          CtSpacing.screenX,
          0,
          CtSpacing.screenX,
          8,
        ),
        child: Material(
          color: selected ? c.surface : c.fill2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(CtRadius.r22),
            side: selected
                ? BorderSide(color: c.ink, width: 2)
                : BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        time,
                        style: CtText.heroValue.copyWith(color: c.ink),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        distance,
                        style: CtText.chip.copyWith(color: c.muted),
                      ),
                      const Spacer(),
                      if (route.hasTolls) ...[
                        _Tag(l10n.tollsTag, tone: tones.orange),
                        const SizedBox(width: 6),
                      ],
                      _Tag(
                        isFastest ? l10n.fastest : l10n.slowerBy(extra),
                        tone: tagTone,
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Row(
                    spacing: 6,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: dot.chart,
                          shape: BoxShape.circle,
                        ),
                      ),
                      Flexible(
                        child: Text(
                          [
                            if (route.via.isNotEmpty) l10n.viaRoad(route.via),
                            // Colour is never the only signal (DESIGN §7).
                            trafficText,
                          ].join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: CtText.meta.copyWith(color: c.muted),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Canvas `.ptag`.
class _Tag extends StatelessWidget {
  const new(this.text, {required this.tone});

  final String text;
  final ToneSet tone;

  @override
  Widget build(BuildContext context) => Container(
    height: 24,
    padding: const EdgeInsets.symmetric(horizontal: 10),
    decoration: ShapeDecoration(color: tone.tile, shape: const StadiumBorder()),
    child: Center(
      widthFactor: 1,
      child: Text(text, style: CtText.small.copyWith(color: tone.fg)),
    ),
  );
}
