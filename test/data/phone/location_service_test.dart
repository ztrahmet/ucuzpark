import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ucuzpark/data/phone/location_service.dart';
import 'package:ucuzpark/domain/errors/location_exception.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';

import '../../helpers/mocks.dart';

void main() {
  late MockGeolocator geolocator;
  late DateTime now;
  late LocationService service;

  Position positionAt(double latitude, double longitude) => Position(
    latitude: latitude,
    longitude: longitude,
    timestamp: DateTime.utc(2026, 7, 8),
    accuracy: 10,
    altitude: 0,
    altitudeAccuracy: 0,
    heading: 0,
    headingAccuracy: 0,
    speed: 0,
    speedAccuracy: 0,
  );
  final position = positionAt(41.03, 28.98);
  const location = GeoPoint(41.03, 28.98);

  Future<Position?> lastPosition() {
    return geolocator.getLastKnownPosition(forceLocationManager: true);
  }

  Future<Position> currentPosition() => geolocator.getCurrentPosition(
    locationSettings: any(named: 'locationSettings'),
  );

  setUp(() {
    geolocator = MockGeolocator();
    now = position.timestamp;
    service = LocationService(geolocator: geolocator, now: () => now);

    when(geolocator.isLocationServiceEnabled).thenAnswer((_) async => true);
    when(geolocator.checkPermission)
        .thenAnswer((_) async => LocationPermission.whileInUse);
    when(geolocator.getLocationAccuracy)
        .thenAnswer((_) async => LocationAccuracyStatus.precise);
    when(currentPosition).thenAnswer((_) async => position);
  });

  Future<void> expectProblem(LocationProblem problem) {
    return expectLater(
      service.findCurrentLocation(),
      throwsA(
        isA<LocationException>().having((e) => e.problem, 'problem', problem),
      ),
    );
  }

  group('LocationService.findCurrentLocation', () {
    test('returns the position without asking again', () async {
      now = now.add(const Duration(minutes: 1));

      expect(
        await service.findCurrentLocation(),
        CurrentLocation(location, foundAt: now),
      );
      verifyNever(geolocator.requestPermission);
    });

    test('uses neither Google Play services nor endless time', () async {
      await service.findCurrentLocation();

      final settings = verify(
        () => geolocator.getCurrentPosition(
          locationSettings: captureAny(named: 'locationSettings'),
        ),
      ).captured.single;
      expect(
        settings,
        isA<AndroidSettings>()
            .having(
              (settings) => settings.forceLocationManager,
              'forceLocationManager',
              isTrue,
            )
            .having(
              (settings) => settings.timeLimit,
              'timeLimit',
              const Duration(seconds: 15),
            ),
      );
    });

    test('asks for permission the first time', () async {
      when(geolocator.checkPermission)
          .thenAnswer((_) async => LocationPermission.denied);
      when(geolocator.requestPermission)
          .thenAnswer((_) async => LocationPermission.whileInUse);

      expect((await service.findCurrentLocation()).location, location);
    });

    test(
      'asks for the exact position if only a rough one is allowed',
      () async {
        var accuracy = LocationAccuracyStatus.reduced;
        when(geolocator.getLocationAccuracy).thenAnswer((_) async => accuracy);
        when(geolocator.requestPermission)
            .thenAnswer((_) async => LocationPermission.whileInUse);
        expect((await service.findCurrentLocation()).isApproximate, isTrue);
        verify(geolocator.requestPermission).called(1);

        when(geolocator.requestPermission).thenAnswer((_) async {
          accuracy = LocationAccuracyStatus.precise;
          return LocationPermission.whileInUse;
        });
        expect((await service.findCurrentLocation()).isApproximate, isFalse);
      },
    );

    test('reports when the user does not allow it', () async {
      when(geolocator.checkPermission)
          .thenAnswer((_) async => LocationPermission.denied);
      when(geolocator.requestPermission)
          .thenAnswer((_) async => LocationPermission.denied);

      await expectProblem(LocationProblem.denied);
    });

    test('reports when Android does not ask again', () async {
      when(geolocator.checkPermission)
          .thenAnswer((_) async => LocationPermission.deniedForever);

      await expectProblem(LocationProblem.deniedForever);
      verifyNever(geolocator.requestPermission);
    });

    test('reports when location is turned off', () async {
      when(geolocator.isLocationServiceEnabled).thenAnswer((_) async => false);

      await expectProblem(LocationProblem.turnedOff);
    });

    test('uses the last known position if that is not old', () async {
      when(currentPosition).thenThrow(TimeoutException('Indoors'));
      when(lastPosition).thenAnswer((_) async => position);
      now = now.add(const Duration(minutes: 15));
      expect(
        await service.findCurrentLocation(),
        CurrentLocation(location, foundAt: position.timestamp),
      );

      // The phone may have moved.
      now = now.add(const Duration(seconds: 1));
      await expectProblem(LocationProblem.notFound);
    });

    test('reports when the phone is not in Istanbul', () async {
      final ankara = positionAt(39.93, 32.85);
      when(currentPosition).thenAnswer((_) async => ankara);
      await expectProblem(LocationProblem.outsideIstanbul);

      when(currentPosition).thenThrow(TimeoutException('Indoors'));
      when(lastPosition).thenAnswer((_) async => ankara);
      await expectProblem(LocationProblem.outsideIstanbul);
    });

    test('reports when there is no position at all', () async {
      when(currentPosition).thenThrow(TimeoutException('Indoors'));
      when(lastPosition).thenAnswer((_) async => null);

      await expectProblem(LocationProblem.notFound);
    });

    test('turns every error of the phone into a problem', () async {
      for (final (error, problem) in [
        (const LocationServiceDisabledException(), LocationProblem.turnedOff),
        (const PermissionDeniedException(null), LocationProblem.denied),
        (const PositionUpdateException(null), LocationProblem.notFound),
        (PlatformException(code: 'ERROR'), LocationProblem.notFound),
      ]) {
        when(currentPosition).thenThrow(error);
        await expectProblem(problem);

        when(currentPosition).thenThrow(TimeoutException('Indoors'));
        when(lastPosition).thenThrow(error);
        await expectProblem(problem);
      }
    });
  });

  test('LocationService.findIfAllowed never asks for anything', () async {
    when(geolocator.getLocationAccuracy)
        .thenAnswer((_) async => LocationAccuracyStatus.reduced);
    expect((await service.findIfAllowed())!.isApproximate, isTrue);

    when(geolocator.checkPermission)
        .thenAnswer((_) async => LocationPermission.denied);
    expect(await service.findIfAllowed(), isNull);
    verifyNever(geolocator.requestPermission);
  });
}
