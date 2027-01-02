import 'package:ucuzpark/data/database/app_database.dart';
import 'package:ucuzpark/data/photon/photon_api.dart';
import 'package:ucuzpark/data/repositories/connection.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';
import 'package:ucuzpark/domain/models/destination.dart';

/// Finds places, and remembers those the user has chosen.
class PlaceRepository(
  final PhotonApi _api,
  final AppDatabase _database,
  final Connection _connection, {
  final DateTime Function() _now = DateTime.now,
}) {
  /// Throws an [ApiException] if loading fails.
  Future<List<Place>> search(String query) {
    return _connection.watch(() => _api.search(query));
  }

  /// The latest first.
  Stream<List<Place>> watchRecent() => _database.watchRecentDestinations();

  Future<void> remember(Place place) {
    return _database.saveRecentDestination(place, usedAt: _now().toUtc());
  }

  Future<void> forget(Place place) => _database.deleteRecentDestination(place);
}
