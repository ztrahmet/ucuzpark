import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ucuzpark/data/ispark/ispark_api.dart';
import 'package:ucuzpark/data/links/link_opener.dart';
import 'package:ucuzpark/data/location/location_service.dart';
import 'package:ucuzpark/data/repositories/place_repository.dart';
import 'package:ucuzpark/domain/models/destination.dart';

class MockIsparkApi extends Mock implements IsparkApi;

class MockGeolocator extends Mock implements GeolocatorPlatform;

class MockLinkOpener extends Mock implements LinkOpener;

class MockLocationService extends Mock implements LocationService;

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
  Future<void> remember(Place place) async => _change([place, ...recent]);

  @override
  Future<void> forget(Place place) async {
    _change(recent.where((other) => other != place).toList());
  }

  @override
  Future<void> forgetAll() async => _change([]);
}
