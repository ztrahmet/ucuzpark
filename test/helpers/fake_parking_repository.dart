import 'dart:async';

import 'package:ucuzpark/data/repositories/parking_repository.dart';
import 'package:ucuzpark/domain/models/parking_option.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';

/// Knows what a test tells it, for any search.
class FakeParkingRepository implements ParkingRepository {
  FakeParkingRepository({this._options});

  final _changes = StreamController<void>.broadcast(sync: true);

  /// What loading does, for example set [options] or throw an error. The page
  /// is loading until it completes.
  Future<void> Function({required bool refresh}) onLoad = ({
    required refresh,
  }) async {};

  /// Every time something was loaded, and whether it was a refresh.
  final List<bool> loads = [];

  /// How many pages are watching now, and how many ever started to.
  int watching = 0;
  int watched = 0;

  /// The searches that pages asked for.
  final Set<ParkingSearch> searches = {};

  List<ParkingOption>? _options;

  /// The car parks that are known. Null before the first list was loaded.
  List<ParkingOption>? get options => _options;
  set options(List<ParkingOption>? options) {
    _options = options;
    _changes.add(null);
  }

  @override
  Stream<List<ParkingOption>> watchParking(ParkingSearch search) {
    searches.add(search);
    return _watch(() => _options);
  }

  @override
  Stream<ParkingOption> watchCarPark(int id, ParkingSearch search) {
    searches.add(search);
    return _watch(
      () => _options?.where((option) => option.carPark.id == id).firstOrNull,
    );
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
    return Stream.multi((listener) {
      void show() {
        if (read() case final result?) listener.addSync(result);
      }

      watching++;
      watched++;
      show();
      final changes = _changes.stream.listen((_) => show());
      listener.onCancel = () {
        watching--;
        return changes.cancel();
      };
    });
  }
}
