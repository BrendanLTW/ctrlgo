import 'package:ctrlgo/app/dependencies.dart';
import 'package:ctrlgo/features/routes/domain/route_option.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'route_prefs_controller.g.dart';

/// Avoid tolls, highways and ferries (US-5), kept on the device (PRD §7).
@Riverpod(keepAlive: true)
class RoutePrefsController extends _$RoutePrefsController {
  static const _tolls = 'avoidTolls';
  static const _highways = 'avoidHighways';
  static const _ferries = 'avoidFerries';

  @override
  RoutePrefs build() {
    final p = ref.watch(sharedPreferencesProvider);
    return RoutePrefs(
      avoidTolls: p.getBool(_tolls) ?? false,
      avoidHighways: p.getBool(_highways) ?? false,
      avoidFerries: p.getBool(_ferries) ?? false,
    );
  }

  Future<void> set(RoutePrefs prefs) async {
    state = prefs;
    final p = ref.read(sharedPreferencesProvider);
    await (
      p.setBool(_tolls, prefs.avoidTolls),
      p.setBool(_highways, prefs.avoidHighways),
      p.setBool(_ferries, prefs.avoidFerries),
    ).wait;
  }
}

/// Car or motorcycle: what Routes opens on for driving (RoutePrefs'
/// Vehicle, the PRD's "default mode").
@Riverpod(keepAlive: true)
class DefaultVehicle extends _$DefaultVehicle {
  static const _key = 'defaultVehicle';

  @override
  TravelMode build() =>
      ref.watch(sharedPreferencesProvider).getString(_key) ==
          TravelMode.motorcycle.name
      ? TravelMode.motorcycle
      : TravelMode.car;

  Future<void> set(TravelMode vehicle) async {
    state = vehicle;
    await ref.read(sharedPreferencesProvider).setString(_key, vehicle.name);
  }
}
