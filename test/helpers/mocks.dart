import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ucuzpark/data/ispark/ispark_api.dart';
import 'package:ucuzpark/data/phone/link_opener.dart';
import 'package:ucuzpark/data/phone/location_service.dart';
import 'package:ucuzpark/data/repositories/place_repository.dart';
import 'package:ucuzpark/data/repositories/settings_repository.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/domain/models/settings.dart';

class MockIsparkApi extends Mock implements IsparkApi;

class MockGeolocator extends Mock implements GeolocatorPlatform;

class MockLinkOpener extends Mock implements LinkOpener;

/// Not allowed to find the phone, unless a test says so.
class MockLocationService extends Mock implements LocationService {
  CurrentLocation? allowed;

  /// Takes the place of [allowed] when finding the phone takes a while.
  Future<CurrentLocation>? finding;

  @override
  Future<CurrentLocation?> findIfAllowed() async => await finding ?? allowed;
}

/// Remembers the settings like the app, but only for one test.
class FakeSettingsRepository implements SettingsRepository {
  Settings settings = const Settings();

  @override
  Future<Settings> load() async => settings;

  @override
  Future<void> save(Settings settings) async => this.settings = settings;
}

/// Only the search is a mock. The recent places are kept like in the app.
class MockPlaceRepository extends Mock implements PlaceRepository {
  final _changes = StreamController<void>.broadcast();

  /// The latest first.
  List<Place> recent = [];

  void _change(List<Place> places) {
    recent = places;
    _changes.add(null);
  }

  @override
  Stream<List<Place>> watchRecent() async* {
    yield recent;
    yield* _changes.stream.map((_) => recent);
  }

  @override
  Future<void> remember(Place place) async {
    _change([place, ...recent.where((other) => other != place)]);
  }

  @override
  Future<void> forget(Place place) async {
    _change(recent.where((other) => other != place).toList());
  }
}
