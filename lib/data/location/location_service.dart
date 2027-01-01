import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:ucuzpark/domain/errors/location_exception.dart';
import 'package:ucuzpark/domain/istanbul.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';

/// Finds the position of the phone. It is only used on the phone itself.
class LocationService {
  LocationService({GeolocatorPlatform? geolocator, this._now = DateTime.now})
    : _geolocator = geolocator ?? GeolocatorPlatform.instance;

  static const _timeLimit = Duration(seconds: 15);

  /// Uses Android itself instead of Google Play services, which would ask the
  /// user to share sensor data with Google. Other platforms ignore this.
  static const _forceLocationManager = true;

  final GeolocatorPlatform _geolocator;
  final DateTime Function() _now;

  /// Asks for permission if needed. Throws a [LocationException] if there is
  /// no position in Istanbul.
  Future<CurrentLocation> findCurrentLocation() async {
    try {
      if (!await _geolocator.isLocationServiceEnabled()) {
        throw const LocationException(LocationProblem.turnedOff);
      }
      await _ensurePermission();

      final current = await _currentLocation();
      if (!Istanbul.contains(current.location)) {
        throw const LocationException(LocationProblem.outsideIstanbul);
      }
      return current;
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

  Future<CurrentLocation> _currentLocation() async {
    try {
      final position = await _geolocator.getCurrentPosition(
        locationSettings: defaultTargetPlatform == TargetPlatform.android
            ? AndroidSettings(
                timeLimit: _timeLimit,
                forceLocationManager: _forceLocationManager,
              )
            : const LocationSettings(timeLimit: _timeLimit),
      );
      // Not the time of the position, because GPS clocks can be wrong.
      return _locationFrom(position, foundAt: _now());
    } on TimeoutException {
      // Common indoors. A recent position is usually close enough.
      final position = await _geolocator.getLastKnownPosition(
        forceLocationManager: _forceLocationManager,
      );
      if (position != null) {
        final last = _locationFrom(position, foundAt: position.timestamp);
        if (!last.isOutdated(now: _now())) return last;
      }
      throw const LocationException(LocationProblem.notFound);
    }
  }

  CurrentLocation _locationFrom(
    Position position, {
    required DateTime foundAt,
  }) {
    return CurrentLocation(
      GeoPoint(position.latitude, position.longitude),
      foundAt: foundAt,
    );
  }
}
