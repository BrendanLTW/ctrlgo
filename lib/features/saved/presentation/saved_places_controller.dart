import 'dart:async';

import 'package:ctrlgo/app/dependencies.dart';
import 'package:ctrlgo/core/widgets/ct_toast.dart';
import 'package:ctrlgo/features/map/presentation/current_position.dart';
import 'package:ctrlgo/features/saved/domain/saved_place.dart';
import 'package:flutter/widgets.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'saved_places_controller.g.dart';

/// Home, then Work, then favourites by name.
@riverpod
Stream<List<SavedPlace>> savedPlaces(Ref ref) =>
    ref.watch(savedPlaceRepositoryProvider).watchAll();

/// The place just deleted, while its Undo toast shows (DESIGN §5: undo over
/// confirm). Delete from Saved's Edit mode or from PlaceEdit both land here.
@Riverpod(keepAlive: true)
class SavedPlaceUndo extends _$SavedPlaceUndo {
  Timer? _timer;

  @override
  SavedPlace? build() {
    ref.onDispose(() => _timer?.cancel());
    return null;
  }

  Future<void> delete(int id) async {
    final deleted = await ref.read(savedPlaceRepositoryProvider).delete(id);
    _timer?.cancel();
    state = deleted;
    if (deleted != null) _timer = Timer(CtToast.duration, () => state = null);
  }

  Future<void> undo() async {
    final deleted = state;
    _timer?.cancel();
    state = null;
    if (deleted != null) {
      await ref.read(savedPlaceRepositoryProvider).restore(deleted);
    }
  }
}

/// Drive time from here to Home and Work, by place id. Worked out again
/// whenever the app comes back to the foreground, since traffic and where
/// you are will have changed (US-15).
@riverpod
class HomeWorkTravelTimes extends _$HomeWorkTravelTimes {
  @override
  Future<Map<int, Duration>> build() async {
    final lifecycle = AppLifecycleListener(onResume: ref.invalidateSelf);
    ref.onDispose(lifecycle.dispose);

    final places = await ref.watch(savedPlacesProvider.future);
    // Recompute when the first fix arrives, not on every fix after it.
    final located = ref.watch(hasPositionProvider);
    final here = ref.read(currentPositionProvider).value;
    if (!located || here == null) return const {};

    final travel = ref.watch(travelTimeRepositoryProvider);
    final times = <int, Duration>{};
    for (final p in places.where((p) => p.kind.isUnique)) {
      final d = await travel.drivingTime(
        from: here,
        to: (lat: p.lat, lng: p.lng),
      );
      if (d != null) times[p.id!] = d;
    }
    return times;
  }
}

/// Whether a fix has arrived. A bool only notifies when it flips, so
/// watchers aren't rebuilt on every fix.
@riverpod
bool hasPosition(Ref ref) => ref.watch(currentPositionProvider).value != null;
