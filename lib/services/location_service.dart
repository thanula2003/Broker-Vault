import 'dart:async';

import 'package:geolocator/geolocator.dart';

enum LocationFix { locationSettings, appSettings }

enum LocationProblem { gpsOff, denied, blocked, noFix }

/// A user-friendly location failure (shown directly in a SnackBar).
class LocationException implements Exception {
  const LocationException(this.problem, {this.fix});

  final LocationProblem problem;

  /// Which settings screen can fix the problem (null = nothing to open).
  final LocationFix? fix;

  @override
  String toString() => problem.name;
}

class LocationService {
  LocationService._();

  /// Gets the phone's current GPS position, asking for permission if needed.
  /// Throws [LocationException] with a readable message on any failure.
  static Future<Position> current() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationException(
        LocationProblem.gpsOff,
        fix: LocationFix.locationSettings,
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw const LocationException(LocationProblem.denied);
    }
    if (permission == LocationPermission.deniedForever) {
      throw const LocationException(
        LocationProblem.blocked,
        fix: LocationFix.appSettings,
      );
    }

    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
    } on TimeoutException {
      throw const LocationException(LocationProblem.noFix);
    }
  }

  static Future<void> openFix(LocationFix fix) async {
    switch (fix) {
      case LocationFix.locationSettings:
        await Geolocator.openLocationSettings();
      case LocationFix.appSettings:
        await Geolocator.openAppSettings();
    }
  }
}
