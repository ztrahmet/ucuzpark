import 'dart:async';

import 'package:ucuzpark/data/repositories/parking_repository.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/domain/models/parking_option.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';
import 'package:ucuzpark/domain/models/visit.dart';

/// Knows what a test tells it. It judges nothing itself, so a test that changes
/// the search says with [know] what is true for the new one.
class FakeParkingRepository({
  var List<ParkingOption>? _options,

  /// What the start page shows, if that is not the same as [options].
  final List<ParkingOption>? _city,
}) implements ParkingRepository {
  final _changes = StreamController<void>.broadcast(sync: true);
  final _bySearch = <ParkingSearch, List<ParkingOption>>{};

  /// What loading does, for example set [options] or throw an error. The page
  /// is loading until it completes.
  Future<void> Function({required bool refresh}) onLoad = ({
    required refresh,
  }) async {};

  /// What loading the list of car parks for the start page does.
  Future<void> Function() onLoadCity = () async {};

  /// Every time a page loaded something, and whether it was a refresh.
  final List<bool> loads = [];

  /// The same for the start page.
  final List<bool> cityLoads = [];

  /// How many pages are watching now, and how many ever started to.
  int watching = 0;
  int watched = 0;

  /// The searches that pages asked for.
  final Set<ParkingSearch> searches = {};
  late ParkingSearch lastSearch;

  /// The car parks that are known. Null before the first list was loaded.
  List<ParkingOption>? get options => _options;
  set options(List<ParkingOption>? options) {
    _options = options;
    _changes.add(null);
  }

  /// Gives one [search] its own [options].
  void know(ParkingSearch search, List<ParkingOption> options) {
    _bySearch[search] = options;
    _changes.add(null);
  }

  @override
  Stream<List<ParkingOption>> watchParking(ParkingSearch search) {
    searches.add(search);
    lastSearch = search;
    return _watch(() => _bySearch[search] ?? _options);
  }

  @override
  Stream<List<ParkingOption>> watchCity(Visit visit) =>
      _watch(() => _city ?? _options);

  @override
  Stream<ParkingOption> watchCarPark(
    int id,
    Visit visit, {
    GeoPoint? destination,
    bool usesParkAndRide = false,
  }) {
    return _watch(
      () => _options?.where((option) => option.carPark.id == id).firstOrNull,
    );
  }

  @override
  Future<void> loadCity({bool refresh = false}) {
    cityLoads.add(refresh);
    return onLoadCity();
  }

  @override
  Future<void> loadParking(ParkingSearch search, {bool refresh = false}) {
    loads.add(refresh);
    return onLoad(refresh: refresh);
  }

  @override
  Future<void> loadCarPark(int id) {
    loads.add(false);
    return onLoad(refresh: false);
  }

  Stream<T> _watch<T extends Object>(T? Function() read) {
    return Stream.multi((listener) async {
      StreamSubscription<void>? changes;
      watching++;
      watched++;
      listener.onCancel = () {
        watching--;
        // Not returned: in widget tests, nobody can wait for it.
        unawaited(changes?.cancel());
      };

      // The real one reads its database first, so nobody gets data at once.
      await Future<void>.value();
      if (!listener.hasListener) return;
      void show() {
        if (read() case final result?) listener.addSync(result);
      }

      show();
      changes = _changes.stream.listen((_) => show());
    });
  }
}
