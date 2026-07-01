import 'package:ucuzpark/data/photon/photon_api.dart';
import 'package:ucuzpark/domain/models/destination.dart';

/// Finds places and remembers the answers until the app is closed.
class PlaceRepository {
  PlaceRepository(this._api);

  final PhotonApi _api;
  final _answers = <String, List<Place>>{};

  Future<List<Place>> search(String query) async {
    final key = query.trim().toLowerCase();
    return _answers[key] ??= await _api.search(query.trim());
  }
}
