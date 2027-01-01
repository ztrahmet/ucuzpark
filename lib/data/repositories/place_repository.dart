import 'package:ucuzpark/data/database/app_database.dart';
import 'package:ucuzpark/data/photon/photon_api.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';
import 'package:ucuzpark/domain/models/destination.dart';

/// Finds places, and remembers those the user has chosen.
class PlaceRepository {
  PlaceRepository(this._api, this._database, {this._now = DateTime.now});

  final PhotonApi _api;
  final AppDatabase _database;
  final DateTime Function() _now;

  /// Throws an [ApiException] if loading fails.
  Future<List<Place>> search(String query) => _api.search(query);

  /// The latest first.
  Stream<List<Place>> watchRecent() => _database.watchRecentDestinations();

  Future<void> remember(Place place) {
    return _database.saveRecentDestination(place, usedAt: _now().toUtc());
  }

  Future<void> forget(Place place) => _database.deleteRecentDestination(place);

  Future<void> forgetAll() => _database.deleteRecentDestinations();
}
