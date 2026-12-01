import 'package:ctrlgo/core/location/geo_position.dart';
import 'package:ctrlgo/core/location/position_source.dart';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

/// The device's GPS via geolocator. Needs location permission (task 1.1);
/// without it the stream errors.
class GeolocatorPositionSource implements PositionSource {
  const new() : _notification = null;

  /// Keeps fixes coming with the app in the background (sharing): on
  /// Android, a foreground service with this visible notification
  /// (PRD §6). iOS keeps the stream while "While using" allows it.
  const new background({
    required ({String title, String text}) this._notification,
  });

  final ({String title, String text})? _notification;

  @override
  Stream<GeoPosition> get positions => Geolocator.getPositionStream(
    locationSettings: switch (_notification) {
      // High accuracy, every fix: navigation wants 1 Hz (PRD §6).
      null => const LocationSettings(),
      final n when defaultTargetPlatform == TargetPlatform.android =>
        AndroidSettings(
          foregroundNotificationConfig: ForegroundNotificationConfig(
            notificationTitle: n.title,
            notificationText: n.text,
            notificationChannelName: n.title,
            setOngoing: true,
          ),
        ),
      _ => AppleSettings(
        activityType: ActivityType.otherNavigation,
        pauseLocationUpdatesAutomatically: true,
        showBackgroundLocationIndicator: true,
      ),
    },
  ).map(fromGeolocator);
}

/// Geolocator reports speed in m/s and -1 or 0 for unknown values.
GeoPosition fromGeolocator(Position p) => GeoPosition(
  lat: p.latitude,
  lng: p.longitude,
  timestamp: p.timestamp,
  accuracyM: p.accuracy,
  headingDeg: p.heading >= 0 && p.headingAccuracy > 0 ? p.heading : null,
  speedKmh: p.speed >= 0 && p.speedAccuracy > 0 ? p.speed * 3.6 : null,
);
