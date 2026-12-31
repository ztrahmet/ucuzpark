import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:ucuzpark/domain/errors/location_exception.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';

/// Finds the position of the phone. It is only used on the phone itself.
class LocationService {
  LocationService({GeolocatorPlatform? geolocator, this._now = DateTime.now})
    : _geolocator = geolocator ?? GeolocatorPlatform.instance;

  /// Uses Android itself instead of Google Play services, which would ask the
  /// user to share sensor data with Google.
  static const _forceLocationManager = true;

  static final _settings = AndroidSettings(
    timeLimit: const Duration(seconds: 15),
    forceLocationManager: _forceLocationManager,
  );

  /// An older position may be from another part of the city. This is more than
  /// 10 minutes, because Android renews approximate positions only that often.
  static const _maxPositionAge = Duration(minutes: 15);

  final GeolocatorPlatform _geolocator;
  final DateTime Function() _now;

  /// Asks for permission if needed. Throws a [LocationException] if there is
  /// no position.
  Future<GeoPoint> findCurrentLocation() async {
    try {
      if (!await _geolocator.isLocationServiceEnabled()) {
        throw const LocationException(LocationProblem.turnedOff);
      }
      await _ensurePermission();

      final position = await _currentPosition();
      return GeoPoint(position.latitude, position.longitude);
    } on LocationException {
      rethrow;
    } on LocationServiceDisabledException {
      throw const LocationException(LocationProblem.turnedOff);
    } on PermissionDeniedException {
      throw const LocationException(LocationProblem.denied);
    } on Exception {
      throw const LocationException(LocationProblem.notFound);
    }
  }

  Future<void> openAppSettings() => _geolocator.openAppSettings();

  Future<void> openLocationSettings() => _geolocator.openLocationSettings();

  Future<void> _ensurePermission() async {
    var permission = await _geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await _geolocator.requestPermission();
    }
    switch (permission) {
      case LocationPermission.whileInUse || LocationPermission.always:
        return;
      case LocationPermission.deniedForever:
        throw const LocationException(LocationProblem.deniedForever);
      case LocationPermission.denied || LocationPermission.unableToDetermine:
        throw const LocationException(LocationProblem.denied);
    }
  }

  Future<Position> _currentPosition() async {
    try {
      return await _geolocator.getCurrentPosition(locationSettings: _settings);
    } on TimeoutException {
      // Common indoors. A recent position is usually close enough.
      final last = await _geolocator.getLastKnownPosition(
        forceLocationManager: _forceLocationManager,
      );
      if (last != null &&
          _now().difference(last.timestamp) <= _maxPositionAge) {
        return last;
      }
      throw const LocationException(LocationProblem.notFound);
    }
  }
}
