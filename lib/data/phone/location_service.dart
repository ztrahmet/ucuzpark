import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:ucuzpark/domain/errors/location_exception.dart';
import 'package:ucuzpark/domain/istanbul.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';

/// Finds the position of the phone. It is only used on the phone itself.
class LocationService({
  GeolocatorPlatform? geolocator,
  final DateTime Function() _now = DateTime.now,
}) {
  static const _timeLimit = Duration(seconds: 15);

  /// Uses Android itself instead of Google Play services, which would ask the
  /// user to share sensor data with Google. Other platforms ignore this.
  static const _forceLocationManager = true;

  final GeolocatorPlatform _geolocator =
      geolocator ?? GeolocatorPlatform.instance;

  /// Asks for permission if needed, and for the exact position if the user has
  /// only allowed a rough one. Android stops asking by itself after a while.
  ///
  /// Throws a [LocationException] if there is no position in Istanbul.
  Future<CurrentLocation> findCurrentLocation() => _find(canAsk: true);

  Future<CurrentLocation> _find({required bool canAsk}) async {
    try {
      if (!await _geolocator.isLocationServiceEnabled()) {
        throw const LocationException(LocationProblem.turnedOff);
      }
      await _ensurePermission(canAsk: canAsk);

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

  /// Like [findCurrentLocation], but never asks the user for anything. Returns
  /// null if there is no position.
  Future<CurrentLocation?> findIfAllowed() async {
    try {
      return await _find(canAsk: false);
    } on LocationException {
      return null;
    }
  }

  Future<void> openAppSettings() => _geolocator.openAppSettings();

  Future<void> openLocationSettings() => _geolocator.openLocationSettings();

  Future<void> _ensurePermission({required bool canAsk}) async {
    var permission = await _geolocator.checkPermission();
    final canBeBetter = switch (permission) {
      .denied => true,
      .whileInUse || .always => await _isApproximate(),
      .deniedForever || .unableToDetermine => false,
    };
    if (canAsk && canBeBetter) {
      permission = await _geolocator.requestPermission();
    }
    switch (permission) {
      case .whileInUse || .always:
        return;
      case .deniedForever:
        throw const LocationException(LocationProblem.deniedForever);
      case .denied || .unableToDetermine:
        throw const LocationException(LocationProblem.denied);
    }
  }

  /// Fails without any permission.
  Future<bool> _isApproximate() async {
    return await _geolocator.getLocationAccuracy() ==
        LocationAccuracyStatus.reduced;
  }

  Future<CurrentLocation> _currentLocation() async {
    final isApproximate = await _isApproximate();
    CurrentLocation at(Position position, DateTime foundAt) => CurrentLocation(
      GeoPoint(position.latitude, position.longitude),
      foundAt: foundAt,
      isApproximate: isApproximate,
    );

    try {
      final position = await _geolocator.getCurrentPosition(
        locationSettings: defaultTargetPlatform == .android
            ? AndroidSettings(
                timeLimit: _timeLimit,
                forceLocationManager: _forceLocationManager,
              )
            : const LocationSettings(timeLimit: _timeLimit),
      );
      // Not the time of the position, because GPS clocks can be wrong.
      return at(position, _now());
    } on TimeoutException {
      // Common indoors. A recent position is usually close enough.
      final position = await _geolocator.getLastKnownPosition(
        forceLocationManager: _forceLocationManager,
      );
      final last = position == null ? null : at(position, position.timestamp);
      if (last == null || last.isOutdated(now: _now())) {
        throw const LocationException(LocationProblem.notFound);
      }
      return last;
    }
  }
}
