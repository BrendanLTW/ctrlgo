import 'package:battery_plus/battery_plus.dart';

/// The phone's battery, injected so sharing can be tested without one.
abstract interface class BatteryLevel {
  /// 0–100, or null when the platform won't say.
  Future<int?> percent();
}

class DeviceBatteryLevel implements BatteryLevel {
  new() : _battery = Battery();

  final Battery _battery;

  @override
  Future<int?> percent() async {
    try {
      return await _battery.batteryLevel;
    } on Object {
      // Emulators and some devices report nothing; battery is optional.
      return null;
    }
  }
}
