import 'dart:async';

import 'package:ctrlgo/core/theme/ct_colors.dart';
import 'package:ctrlgo/core/theme/ct_radius.dart';
import 'package:ctrlgo/core/theme/ct_spacing.dart';
import 'package:ctrlgo/core/theme/ct_text.dart';
import 'package:ctrlgo/core/theme/ct_tones.dart';
import 'package:ctrlgo/core/widgets/ct_icon.dart';
import 'package:ctrlgo/features/friends/presentation/friend_widgets.dart';
import 'package:ctrlgo/features/routes/domain/route_option.dart';
import 'package:ctrlgo/features/routes/presentation/route_prefs_controller.dart';
import 'package:ctrlgo/features/settings/presentation/privacy_screen.dart';
import 'package:ctrlgo/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

const routePrefsPath = '/routes/options';

/// Route options for the selected route, which [hasTolls] describes (null
/// when there's no driving route to describe).
String routePrefsRoute({bool? hasTolls}) => Uri(
  path: routePrefsPath,
  queryParameters: hasTolls == null ? null : {'tolls': '$hasTolls'},
).toString();

/// `RoutePrefs` artboard (FR-12): vehicle, what to avoid, and whether the
/// selected route has tolls. No toll prices: Google has none for Malaysia
/// (checked 2026-12-02), so the canvas's RM total is left out.
class RoutePrefsScreen extends ConsumerWidget {
  const new({this.hasTolls, super.key});

  final bool? hasTolls;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.ctColors;
    final t = context.tones;
    final prefs = ref.watch(routePrefsControllerProvider);
    final vehicle = ref.watch(defaultVehicleProvider);
    final setPrefs = ref.read(routePrefsControllerProvider.notifier).set;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        centerTitle: true,
        title: Text(l10n.routeOptions, style: CtText.header),
        leading: IconButton(
          tooltip: l10n.back,
          onPressed: () => context.pop(),
          icon: CtIconView(CtIcon.back, size: 24, color: c.ink),
        ),
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            style: TextButton.styleFrom(
              foregroundColor: c.ink,
              textStyle: CtText.body.copyWith(fontWeight: FontWeight.w700),
            ),
            child: Text(l10n.done),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 40),
        children: [
          SectionLabel(l10n.vehicle),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: CtSpacing.screenX),
            child: SegmentedButton<TravelMode>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: TravelMode.car, label: Text(l10n.modeCar)),
                ButtonSegment(
                  value: TravelMode.motorcycle,
                  label: Text(l10n.modeMotorcycle),
                ),
              ],
              selected: {vehicle},
              onSelectionChanged: (s) => unawaited(
                ref.read(defaultVehicleProvider.notifier).set(s.single),
              ),
              style: SegmentedButton.styleFrom(
                backgroundColor: c.surface,
                foregroundColor: c.muted,
                selectedBackgroundColor: c.ink,
                selectedForegroundColor: c.onInk,
                side: BorderSide.none,
                minimumSize: const Size.fromHeight(CtSize.target),
                textStyle: CtText.meta.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          if (vehicle == TravelMode.motorcycle)
            _Note(icon: CtIcon.motorcycle, text: l10n.motorcycleNote),
          SectionLabel(l10n.avoid),
          RowGroup([
            _AvoidRow(
              icon: CtIcon.toll,
              tone: t.orange,
              title: l10n.avoidTolls,
              body: l10n.avoidTollsBody,
              value: prefs.avoidTolls,
              onChanged: (v) =>
                  unawaited(setPrefs(prefs.copyWith(avoidTolls: v))),
            ),
            _AvoidRow(
              icon: CtIcon.highway,
              tone: t.blue,
              title: l10n.avoidHighways,
              body: l10n.avoidHighwaysBody,
              value: prefs.avoidHighways,
              onChanged: (v) =>
                  unawaited(setPrefs(prefs.copyWith(avoidHighways: v))),
            ),
            _AvoidRow(
              icon: CtIcon.ferry,
              tone: t.grey,
              title: l10n.avoidFerries,
              body: l10n.avoidFerriesBody,
              value: prefs.avoidFerries,
              onChanged: (v) =>
                  unawaited(setPrefs(prefs.copyWith(avoidFerries: v))),
            ),
          ]),
          SectionLabel(l10n.tollsOnTrip),
          RowGroup([
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: CtSize.row),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 12,
                ),
                child: Row(
                  spacing: 12,
                  children: [
                    CtIconView(
                      CtIcon.toll,
                      size: 20,
                      color: hasTolls == true ? t.orange.fg : c.muted,
                    ),
                    Expanded(
                      child: Text(switch (hasTolls) {
                        true => l10n.routeHasTolls,
                        false => l10n.routeNoTolls,
                        null => l10n.tollsUnknown,
                      }, style: CtText.body.copyWith(color: c.ink)),
                    ),
                  ],
                ),
              ),
            ),
          ]),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 10, 24, 0),
            child: Text(
              l10n.tollNote,
              style: CtText.meta.copyWith(color: c.muted, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}

class _AvoidRow extends StatelessWidget {
  const new({
    required this.icon,
    required this.tone,
    required this.title,
    required this.body,
    required this.value,
    required this.onChanged,
  });

  final CtIcon icon;
  final ToneSet tone;
  final String title;
  final String body;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => onChanged(!value),
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: CtSize.row),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
        child: Row(
          spacing: 14,
          children: [
            Container(
              width: CtSize.tileMd,
              height: CtSize.tileMd,
              decoration: BoxDecoration(
                color: tone.tile,
                borderRadius: BorderRadius.circular(CtRadius.r13),
              ),
              child: CtIconView(
                icon,
                size: 19,
                color: tone.fg,
                stroke: CtIconStroke.tile,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: CtText.rowTitle.copyWith(fontSize: 15)),
                  Text(
                    body,
                    style: CtText.meta.copyWith(color: context.ctColors.muted),
                  ),
                ],
              ),
            ),
            CtToggle(
              value: value,
              label: context.l10n.avoidLabel(title.toLowerCase()),
              onChanged: onChanged,
            ),
          ],
        ),
      ),
    ),
  );
}

/// Canvas `.info`.
class _Note extends StatelessWidget {
  const new({required this.icon, required this.text});

  final CtIcon icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.ctColors;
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
          CtIconView(icon, size: 20, color: c.ink2),
          Expanded(
            child: Text(
              text,
              style: CtText.meta.copyWith(
                color: c.ink2,
                fontWeight: FontWeight.w500,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
