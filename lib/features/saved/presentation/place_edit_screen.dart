import 'dart:async';

import 'package:ctrlgo/app/dependencies.dart';
import 'package:ctrlgo/core/theme/ct_colors.dart';
import 'package:ctrlgo/core/theme/ct_radius.dart';
import 'package:ctrlgo/core/theme/ct_shadows.dart';
import 'package:ctrlgo/core/theme/ct_spacing.dart';
import 'package:ctrlgo/core/theme/ct_text.dart';
import 'package:ctrlgo/core/widgets/ct_chip.dart';
import 'package:ctrlgo/core/widgets/ct_icon.dart';
import 'package:ctrlgo/core/widgets/destination_pin.dart';
import 'package:ctrlgo/features/map/presentation/ct_map.dart';
import 'package:ctrlgo/features/map/presentation/current_position.dart';
import 'package:ctrlgo/features/saved/domain/saved_place.dart';
import 'package:ctrlgo/features/saved/presentation/saved_places_controller.dart';
import 'package:ctrlgo/features/saved/presentation/saved_screen.dart';
import 'package:ctrlgo/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Full-screen routes above the tabs.
const placeNewPath = '/places/new';
const placeEditPath = '/places/:id';

/// A new place; [prefill] fills in what's known (e.g. from Arrived).
String placeNewRoute({
  PlaceKind kind = PlaceKind.favourite,
  SavedPlace? prefill,
}) => Uri(
  path: placeNewPath,
  queryParameters: {
    'kind': kind.name,
    if (prefill != null) ...{
      'name': prefill.name,
      'lat': '${prefill.lat}',
      'lng': '${prefill.lng}',
      'placeId': ?prefill.placeId,
      if (prefill.address.isNotEmpty) 'address': prefill.address,
    },
  },
).toString();

/// The prefill [placeNewRoute] put in the URL, if any.
SavedPlace? prefillFromQuery(Map<String, String> q) {
  final lat = double.tryParse(q['lat'] ?? '');
  final lng = double.tryParse(q['lng'] ?? '');
  if (lat == null || lng == null) return null;
  return SavedPlace(
    name: q['name'] ?? '',
    lat: lat,
    lng: lng,
    placeId: q['placeId'],
    address: q['address'] ?? '',
  );
}

String placeEditRoute(int id) => '/places/$id';

/// `PlaceEdit` artboard: name, kind, colour and where the pin sits. With no
/// [id] it creates a place at your position (or drops a pin there).
class PlaceEditScreen extends ConsumerStatefulWidget {
  const new({
    this.id,
    this.kind = PlaceKind.favourite,
    this.prefill,
    super.key,
  });

  final int? id;
  final PlaceKind kind;

  /// Starting values for a new place.
  final SavedPlace? prefill;

  @override
  ConsumerState<PlaceEditScreen> createState() => _PlaceEditScreenState();
}

class _PlaceEditScreenState extends ConsumerState<PlaceEditScreen> {
  final _name = TextEditingController();
  late SavedPlace _place;
  var _loaded = false;
  var _adjusting = false;

  @override
  void initState() {
    super.initState();
    final id = widget.id;
    if (widget.prefill case final p? when id == null) {
      _place = p.copyWith(kind: widget.kind);
      _name.text = p.name;
      _loaded = true;
    } else if (id == null) {
      final here = ref.read(currentPositionProvider).value;
      final at = here == null
          ? defaultCamera.target
          : LatLng(here.lat, here.lng);
      _place = SavedPlace(
        name: '',
        lat: at.latitude,
        lng: at.longitude,
        kind: widget.kind,
      );
      _loaded = true;
    } else {
      unawaited(_load(id));
    }
  }

  Future<void> _load(int id) async {
    final place = await ref.read(savedPlaceRepositoryProvider).get(id);
    if (!mounted) return;
    if (place == null) return context.pop();
    setState(() {
      _place = place;
      _name.text = place.name;
      _loaded = true;
    });
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    await ref
        .read(savedPlaceRepositoryProvider)
        .save(_place.copyWith(name: _name.text));
    if (mounted) context.pop();
  }

  Future<void> _delete() async {
    await ref.read(savedPlaceUndoProvider.notifier).delete(_place.id!);
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.ctColors;
    if (!_loaded) return const Scaffold();

    final others = ref.watch(savedPlacesProvider).value ?? const [];
    final replaced = _place.kind.isUnique
        ? others
              .where((p) => p.kind == _place.kind && p.id != _place.id)
              .firstOrNull
        : null;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _Header(
              title: widget.id == null ? l10n.newPlace : l10n.editPlace,
              name: _name,
              onSave: () => unawaited(_save()),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: 32),
                children: [
                  _PinPreview(
                    at: LatLng(_place.lat, _place.lng),
                    adjusting: _adjusting,
                    onToggle: () => setState(() => _adjusting = !_adjusting),
                    onMove: (at) => _place = _place.copyWith(
                      lat: at.latitude,
                      lng: at.longitude,
                    ),
                  ),
                  _Label(l10n.nameLabel, top: 18),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: CtSpacing.screenX,
                    ),
                    child: TextField(
                      controller: _name,
                      autofocus: widget.id == null,
                      textCapitalization: TextCapitalization.words,
                      style: CtText.body.copyWith(
                        fontSize: 17,
                        fontWeight: FontWeight.w500,
                        color: c.ink,
                      ),
                      cursorColor: c.ink,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: c.surface,
                        constraints: const BoxConstraints(
                          minHeight: CtSize.input,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 16,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(CtRadius.r18),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(CtRadius.r18),
                          borderSide: BorderSide(color: c.ink, width: 2),
                        ),
                      ),
                    ),
                  ),
                  if (_place.address.isNotEmpty) _Help(_place.address),
                  _Label(l10n.saveAs, top: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: CtSpacing.screenX,
                    ),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final k in PlaceKind.values)
                          CtChip(
                            label: _kindLabel(l10n, k),
                            small: true,
                            selected: _place.kind == k,
                            onPressed: () => setState(
                              () => _place = _place.copyWith(kind: k),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (replaced != null)
                    _Help(l10n.replacesUnique(replaced.name)),
                  _Label(l10n.iconColour, top: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: CtSpacing.screenX,
                    ),
                    child: Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        for (final t in PlaceTone.values)
                          _Swatch(
                            tone: t,
                            label: _toneLabel(l10n, t),
                            selected: _place.tone == t,
                            onPressed: () => setState(
                              () => _place = _place.copyWith(tone: t),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (widget.id != null) ...[
                    const SizedBox(height: 18),
                    TextButton(
                      onPressed: () => unawaited(_delete()),
                      style: TextButton.styleFrom(
                        foregroundColor: c.negative,
                        minimumSize: const Size.fromHeight(CtSize.textButton),
                        textStyle: CtText.rowTitle,
                      ),
                      child: Text(l10n.deletePlace),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _kindLabel(AppLocalizations l10n, PlaceKind k) => switch (k) {
  PlaceKind.home => l10n.kindHome,
  PlaceKind.work => l10n.kindWork,
  PlaceKind.favourite => l10n.kindFavourite,
  PlaceKind.custom => l10n.kindCustom,
};

String _toneLabel(AppLocalizations l10n, PlaceTone t) => switch (t) {
  PlaceTone.orange => l10n.toneOrange,
  PlaceTone.yellow => l10n.toneYellow,
  PlaceTone.green => l10n.toneGreen,
  PlaceTone.blue => l10n.toneBlue,
  PlaceTone.pink => l10n.tonePink,
  PlaceTone.purple => l10n.tonePurple,
};

/// Canvas `.hdr`: Cancel, title, Save (off while the name is blank).
class _Header extends StatelessWidget {
  const new({required this.title, required this.name, required this.onSave});

  final String title;
  final TextEditingController name;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final c = context.ctColors;
    final l10n = context.l10n;
    final action = TextButton.styleFrom(
      foregroundColor: c.ink,
      minimumSize: const Size(CtSize.target, CtSize.target),
      textStyle: CtText.body.copyWith(fontWeight: FontWeight.w600),
    );
    return SizedBox(
      height: CtSize.header,
      child: Row(
        children: [
          TextButton(
            onPressed: () => context.pop(),
            style: action,
            child: Text(l10n.cancel),
          ),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: CtText.header,
            ),
          ),
          ListenableBuilder(
            listenable: name,
            builder: (context, _) => TextButton(
              onPressed: name.text.trim().isEmpty ? null : onSave,
              style: action.copyWith(
                textStyle: WidgetStatePropertyAll(
                  CtText.body.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              child: Text(l10n.save),
            ),
          ),
        ],
      ),
    );
  }
}

/// A small still map with the pin; "Adjust pin" lets you drag the map under
/// the pin to move the spot.
class _PinPreview extends StatelessWidget {
  const new({
    required this.at,
    required this.adjusting,
    required this.onToggle,
    required this.onMove,
  });

  final LatLng at;
  final bool adjusting;
  final VoidCallback onToggle;
  final ValueChanged<LatLng> onMove;

  @override
  Widget build(BuildContext context) {
    final c = context.ctColors;
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        CtSpacing.screenX,
        4,
        CtSpacing.screenX,
        0,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(CtRadius.r24),
        child: Container(
          height: CtSize.mapPreview,
          color: c.surface, // the card shows while the map loads
          child: Stack(
            children: [
              Positioned.fill(
                child: Semantics(
                  label: l10n.mapPinPreview,
                  child: CtMap(
                    initialCamera: CameraPosition(target: at, zoom: 16),
                    interactive: adjusting,
                    onCameraMove: (camera) => onMove(camera.target),
                  ),
                ),
              ),
              // The pin's tip marks the map's centre.
              Center(
                child: Transform.translate(
                  offset: Offset(0, -DestinationPin.size.height / 2),
                  child: const IgnorePointer(child: DestinationPin()),
                ),
              ),
              Positioned(
                right: 10,
                bottom: 10,
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    shape: const StadiumBorder(),
                    shadows: context.shadows.floating,
                  ),
                  child: FilledButton(
                    onPressed: onToggle,
                    style: FilledButton.styleFrom(
                      backgroundColor: c.ink,
                      foregroundColor: c.onInk,
                      minimumSize: const Size(0, CtSize.pillSm),
                      padding: const EdgeInsets.symmetric(
                        horizontal: CtSpacing.cardPad,
                      ),
                      textStyle: CtText.chip,
                    ),
                    child: Text(adjusting ? l10n.done : l10n.adjustPin),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Icon colour choice (canvas `.sw`): ringed in ink when picked.
class _Swatch extends StatelessWidget {
  const new({
    required this.tone,
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final PlaceTone tone;
  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.ctColors;
    final set = placeTone(context, tone);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onPressed,
        child: Container(
          width: CtSize.swatch,
          height: CtSize.swatch,
          decoration: BoxDecoration(
            color: set.tile,
            borderRadius: BorderRadius.circular(14),
            boxShadow: selected
                // Painted in order: the ink ring, then a ground gap over it.
                ? [
                    BoxShadow(color: c.ink, spreadRadius: 4),
                    BoxShadow(color: c.ground, spreadRadius: 2),
                  ]
                : null,
          ),
          child: CtIconView(CtIcon.star, size: 20, color: set.fg, stroke: 2),
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const new(this.text, {required this.top});

  final String text;
  final double top;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(24, top, 24, 8),
    child: Text(
      text.toUpperCase(),
      style: CtText.label.copyWith(color: context.ctColors.muted),
    ),
  );
}

class _Help extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
    child: Text(
      text,
      style: CtText.meta.copyWith(color: context.ctColors.muted, height: 1.5),
    ),
  );
}
