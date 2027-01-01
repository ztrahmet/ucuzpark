import 'package:ucuzpark/data/database/app_database.dart';
import 'package:ucuzpark/data/photon/photon_api.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';
import 'package:ucuzpark/domain/loaded.dart';
import 'package:ucuzpark/domain/models/destination.dart';

/// Finds places. Answers are saved, so earlier searches work offline.
class PlaceRepository {
  PlaceRepository(this._api, this._database, {this._now = DateTime.now});

  /// Places rarely move, but new ones are added to the map.
  static const _lifetime = Duration(days: 30);

  final PhotonApi _api;
  final AppDatabase _database;
  final DateTime Function() _now;

  /// Throws an [ApiException] if loading fails and there is no saved answer.
  Future<List<Place>> search(String query) async {
    final text = query.trim();
    final key = text.toLowerCase();

    final saved = await _database.loadPlaces(key);
    if (saved != null && saved.loadedAt.isRecent(_lifetime, now: _now())) {
      return saved.data;
    }

    try {
      final places = await _api.search(text);
      await _database.savePlaces(key, (data: places, loadedAt: _now().toUtc()));
      return places;
    } on ApiException {
      if (saved == null) rethrow;
      return saved.data;
    }
  }
}
