// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'arrived_screen.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The closest car park to where the drive ended.

@ProviderFor(parkingNear)
final parkingNearProvider = ParkingNearFamily._();

/// The closest car park to where the drive ended.

final class ParkingNearProvider
    extends
        $FunctionalProvider<
          AsyncValue<ParkingSpot?>,
          ParkingSpot?,
          FutureOr<ParkingSpot?>
        >
    with $FutureModifier<ParkingSpot?>, $FutureProvider<ParkingSpot?> {
  /// The closest car park to where the drive ended.
  ParkingNearProvider._({
    required ParkingNearFamily super.from,
    required LatLngPoint super.argument,
  }) : super(
         retry: null,
         name: r'parkingNearProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$parkingNearHash();

  @override
  String toString() {
    return r'parkingNearProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<ParkingSpot?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<ParkingSpot?> create(Ref ref) {
    final argument = this.argument as LatLngPoint;
    return parkingNear(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ParkingNearProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$parkingNearHash() => r'12de3273744302116a63129e85744530ad41986c';

/// The closest car park to where the drive ended.

final class ParkingNearFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<ParkingSpot?>, LatLngPoint> {
  ParkingNearFamily._()
    : super(
        retry: null,
        name: r'parkingNearProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The closest car park to where the drive ended.

  ParkingNearProvider call(LatLngPoint at) =>
      ParkingNearProvider._(argument: at, from: this);

  @override
  String toString() => r'parkingNearProvider';
}
