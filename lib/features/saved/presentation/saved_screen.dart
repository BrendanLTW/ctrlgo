import 'dart:async';

import 'package:ctrlgo/core/format/duration.dart';
import 'package:ctrlgo/core/theme/ct_colors.dart';
import 'package:ctrlgo/core/theme/ct_radius.dart';
import 'package:ctrlgo/core/theme/ct_spacing.dart';
import 'package:ctrlgo/core/theme/ct_text.dart';
import 'package:ctrlgo/core/theme/ct_tones.dart';
import 'package:ctrlgo/core/widgets/ct_icon.dart';
import 'package:ctrlgo/core/widgets/ct_toast.dart';
import 'package:ctrlgo/features/routes/domain/route_option.dart';
import 'package:ctrlgo/features/routes/presentation/route_destination.dart';
import 'package:ctrlgo/features/saved/domain/saved_place.dart';
import 'package:ctrlgo/features/saved/presentation/place_edit_screen.dart';
import 'package:ctrlgo/features/saved/presentation/saved_places_controller.dart';
import 'package:ctrlgo/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Saved tab (`Saved` artboard, FR-05): Home and Work with their drive
/// time, then favourites. Edit mode deletes, with Undo.
class SavedScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends ConsumerState<SavedScreen> {
  var _editing = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.ctColors;
    final places = ref.watch(savedPlacesProvider).value ?? const [];
    final times = ref.watch(homeWorkTravelTimesProvider).value ?? const {};
    final undo = ref.watch(savedPlaceUndoProvider);
    SavedPlace? only(PlaceKind k) =>
        places.where((p) => p.kind == k).firstOrNull;
    final favourites = places.where((p) => !p.kind.isUnique).toList();

    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            bottom: false,
            child: ListView(
              // Clear of the floating nav, FAB and toast.
              padding: const EdgeInsets.only(bottom: 180),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    24,
                    8,
                    CtSpacing.screenX,
                    12,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(l10n.tabSaved, style: CtText.pageTitle),
                      ),
                      if (favourites.isNotEmpty)
                        _SoftPill(
                          label: _editing ? l10n.done : l10n.edit,
                          onPressed: () => setState(() => _editing = !_editing),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: CtSpacing.screenX,
                  ),
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 10,
                      children: [
                        for (final kind in [PlaceKind.home, PlaceKind.work])
                          Expanded(
                            child: _HomeWorkCard(
                              kind: kind,
                              place: only(kind),
                              time: times[only(kind)?.id],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 22, 24, 10),
                  child: Text(
                    l10n.favouritesCount(favourites.length).toUpperCase(),
                    style: CtText.label.copyWith(color: c.muted),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: CtSpacing.screenX,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(CtRadius.r28),
                    child: Material(
                      color: c.surface,
                      child: favourites.isEmpty
                          ? Padding(
                              padding: const EdgeInsets.all(18),
                              child: Text(
                                l10n.noFavourites,
                                style: CtText.body.copyWith(color: c.muted),
                              ),
                            )
                          : Column(
                              children: [
                                for (final (i, p) in favourites.indexed) ...[
                                  if (i > 0) Divider(height: 1, color: c.fill),
                                  _FavouriteRow(p, editing: _editing),
                                ],
                              ],
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (undo != null)
            Positioned(
              left: CtSpacing.screenX,
              right: CtSpacing.screenX,
              bottom: CtSize.toastBottom,
              child: CtToast(
                message: l10n.removedPlace(undo.name),
                actionLabel: l10n.undo,
                onAction: () =>
                    unawaited(ref.read(savedPlaceUndoProvider.notifier).undo()),
              ),
            ),
        ],
      ),
    );
  }
}

/// Canvas `.hw`: Home or Work, its area and the drive time; empty ones
/// invite you to add it.
class _HomeWorkCard extends StatelessWidget {
  const new({required this.kind, required this.place, required this.time});

  final PlaceKind kind;
  final SavedPlace? place;
  final Duration? time;

  @override
  Widget build(BuildContext context) {
    final c = context.ctColors;
    final l10n = context.l10n;
    final home = kind == PlaceKind.home;
    final tone = place == null
        ? context.tones.grey
        : (home ? context.tones.green : context.tones.blue);
    final subtitle = switch (place) {
      final p? => p.address,
      null => home ? l10n.addHome : l10n.addWork,
    };

    return Material(
      color: c.surface,
      borderRadius: BorderRadius.circular(CtRadius.r28),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(switch (place?.id) {
          final id? => placeEditRoute(id),
          null => placeNewRoute(kind: kind),
        }),
        child: Padding(
          padding: const EdgeInsets.all(CtSpacing.cardPad),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: CtSpacing.cardGap,
            children: [
              _ToneTile(tone: tone, icon: home ? CtIcon.home : CtIcon.work),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    home ? l10n.kindHome : l10n.kindWork,
                    style: CtText.rowTitle.copyWith(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (subtitle.isNotEmpty)
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: CtText.meta.copyWith(color: c.muted, height: 1.4),
                    ),
                ],
              ),
              if (time case final t?)
                Semantics(
                  label: l10n.travelTime(formatDuration(t)),
                  excludeSemantics: true,
                  child: _Tag(formatDuration(t)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FavouriteRow extends ConsumerWidget {
  const new(this.place, {required this.editing});

  final SavedPlace place;
  final bool editing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.ctColors;
    final l10n = context.l10n;
    return InkWell(
      onTap: editing
          ? null
          : () => context.push(
              RouteDestination(
                place.name,
                Waypoint.at(place.lat, place.lng),
              ).location,
            ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: CtSize.row),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 6, 8),
          child: Row(
            spacing: 14,
            children: [
              if (editing)
                Semantics(
                  // Its own node, so it isn't merged into the row's label.
                  container: true,
                  button: true,
                  label: l10n.removePlace(place.name),
                  excludeSemantics: true,
                  child: InkResponse(
                    onTap: () => unawaited(
                      ref
                          .read(savedPlaceUndoProvider.notifier)
                          .delete(place.id!),
                    ),
                    radius: CtSize.target / 2,
                    child: SizedBox.square(
                      dimension: CtSize.target,
                      child: Center(
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: c.negative,
                            shape: BoxShape.circle,
                          ),
                          child: CtIconView(
                            CtIcon.minus,
                            size: 14,
                            color: c.onInk,
                            stroke: 3,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              _ToneTile(
                tone: placeTone(context, place.tone),
                icon: CtIcon.star,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      place.name,
                      style: CtText.rowTitle.copyWith(color: c.ink),
                    ),
                    if (place.address.isNotEmpty)
                      Text(
                        place.address,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: CtText.meta.copyWith(color: c.muted),
                      ),
                  ],
                ),
              ),
              if (!editing)
                IconButton(
                  tooltip: l10n.placeOptions(place.name),
                  onPressed: () => context.push(placeEditRoute(place.id!)),
                  icon: CtIconView(CtIcon.more, size: 24, color: c.muted),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The colour set for a saved place's [tone].
ToneSet placeTone(BuildContext context, PlaceTone tone) {
  final t = context.tones;
  return switch (tone) {
    PlaceTone.orange => t.orange,
    PlaceTone.yellow => t.yellow,
    PlaceTone.green => t.green,
    PlaceTone.blue => t.blue,
    PlaceTone.pink => t.pink,
    PlaceTone.purple => t.purple,
  };
}

class _ToneTile extends StatelessWidget {
  const new({required this.tone, required this.icon});

  final ToneSet tone;
  final CtIcon icon;

  @override
  Widget build(BuildContext context) => Container(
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
  );
}

/// Grey pill tag (canvas `.ptag gy`).
class _Tag extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final tone = context.tones.grey;
    // Hugs its text, like the canvas `.ptag` (no alignment: that would
    // stretch it across the card).
    return Container(
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: ShapeDecoration(
        color: tone.tile,
        shape: const StadiumBorder(),
      ),
      child: Center(
        widthFactor: 1,
        child: Text(text, style: CtText.small.copyWith(color: tone.fg)),
      ),
    );
  }
}

/// Canvas `.pill.sm.soft`.
class _SoftPill extends StatelessWidget {
  const new({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.ctColors;
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        backgroundColor: c.fill,
        foregroundColor: c.ink,
        minimumSize: const Size(0, CtSize.pillSm),
        padding: const EdgeInsets.symmetric(horizontal: CtSpacing.cardPad),
        shape: const StadiumBorder(),
        textStyle: CtText.chip,
      ),
      child: Text(label),
    );
  }
}
