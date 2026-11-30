// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'saved_places_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Home, then Work, then favourites by name.

@ProviderFor(savedPlaces)
final savedPlacesProvider = SavedPlacesProvider._();

/// Home, then Work, then favourites by name.

final class SavedPlacesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<SavedPlace>>,
          List<SavedPlace>,
          Stream<List<SavedPlace>>
        >
    with $FutureModifier<List<SavedPlace>>, $StreamProvider<List<SavedPlace>> {
  /// Home, then Work, then favourites by name.
  SavedPlacesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'savedPlacesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$savedPlacesHash();

  @$internal
  @override
  $StreamProviderElement<List<SavedPlace>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<SavedPlace>> create(Ref ref) {
    return savedPlaces(ref);
  }
}

String _$savedPlacesHash() => r'f75ed4031422baf26c5d4185264e7967d7184974';

/// The place just deleted, while its Undo toast shows (DESIGN §5: undo over
/// confirm). Delete from Saved's Edit mode or from PlaceEdit both land here.

@ProviderFor(SavedPlaceUndo)
final savedPlaceUndoProvider = SavedPlaceUndoProvider._();

/// The place just deleted, while its Undo toast shows (DESIGN §5: undo over
/// confirm). Delete from Saved's Edit mode or from PlaceEdit both land here.
final class SavedPlaceUndoProvider
    extends $NotifierProvider<SavedPlaceUndo, SavedPlace?> {
  /// The place just deleted, while its Undo toast shows (DESIGN §5: undo over
  /// confirm). Delete from Saved's Edit mode or from PlaceEdit both land here.
  SavedPlaceUndoProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'savedPlaceUndoProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$savedPlaceUndoHash();

  @$internal
  @override
  SavedPlaceUndo create() => SavedPlaceUndo();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SavedPlace? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SavedPlace?>(value),
    );
  }
}

String _$savedPlaceUndoHash() => r'6ac3d9e9f1deea1394a660a51e9803703fa85548';

/// The place just deleted, while its Undo toast shows (DESIGN §5: undo over
/// confirm). Delete from Saved's Edit mode or from PlaceEdit both land here.

abstract class _$SavedPlaceUndo extends $Notifier<SavedPlace?> {
  SavedPlace? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<SavedPlace?, SavedPlace?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<SavedPlace?, SavedPlace?>,
              SavedPlace?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Drive time from here to Home and Work, by place id. Worked out again
/// whenever the app comes back to the foreground, since traffic and where
/// you are will have changed (US-15).

@ProviderFor(HomeWorkTravelTimes)
final homeWorkTravelTimesProvider = HomeWorkTravelTimesProvider._();

/// Drive time from here to Home and Work, by place id. Worked out again
/// whenever the app comes back to the foreground, since traffic and where
/// you are will have changed (US-15).
final class HomeWorkTravelTimesProvider
    extends $AsyncNotifierProvider<HomeWorkTravelTimes, Map<int, Duration>> {
  /// Drive time from here to Home and Work, by place id. Worked out again
  /// whenever the app comes back to the foreground, since traffic and where
  /// you are will have changed (US-15).
  HomeWorkTravelTimesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'homeWorkTravelTimesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$homeWorkTravelTimesHash();

  @$internal
  @override
  HomeWorkTravelTimes create() => HomeWorkTravelTimes();
}

String _$homeWorkTravelTimesHash() =>
    r'3a95f11d1d8f3e7f4b308c8449530de6e1333f87';

/// Drive time from here to Home and Work, by place id. Worked out again
/// whenever the app comes back to the foreground, since traffic and where
/// you are will have changed (US-15).

abstract class _$HomeWorkTravelTimes
    extends $AsyncNotifier<Map<int, Duration>> {
  FutureOr<Map<int, Duration>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<Map<int, Duration>>, Map<int, Duration>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<Map<int, Duration>>, Map<int, Duration>>,
              AsyncValue<Map<int, Duration>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Whether a fix has arrived. A bool only notifies when it flips, so
/// watchers aren't rebuilt on every fix.

@ProviderFor(hasPosition)
final hasPositionProvider = HasPositionProvider._();

/// Whether a fix has arrived. A bool only notifies when it flips, so
/// watchers aren't rebuilt on every fix.

final class HasPositionProvider extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether a fix has arrived. A bool only notifies when it flips, so
  /// watchers aren't rebuilt on every fix.
  HasPositionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'hasPositionProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$hasPositionHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return hasPosition(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$hasPositionHash() => r'79aa8dfb74524a73791b7d3c7439f4dec0fd6266';
