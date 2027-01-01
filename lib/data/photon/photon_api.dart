import 'package:dio/dio.dart';
import 'package:ucuzpark/data/http/api_call.dart';
import 'package:ucuzpark/data/photon/place_parser.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';
import 'package:ucuzpark/domain/istanbul.dart';
import 'package:ucuzpark/domain/models/destination.dart';

/// Place search by Photon, which uses OpenStreetMap data.
class PhotonApi {
  const PhotonApi(this._dio);

  static const _url = 'https://photon.komoot.io/api/';

  static const _istanbul =
      '${Istanbul.west},${Istanbul.south},${Istanbul.east},${Istanbul.north}';

  final Dio _dio;

  /// Throws an [ApiException] when loading fails.
  Future<List<Place>> search(String query) {
    return runApiCall(() async {
      final response = await _dio.get<Object?>(
        _url,
        // No "lang": Turkish is not supported, and the default is local names.
        queryParameters: {'q': query, 'bbox': _istanbul, 'limit': 15},
      );
      return parsePlaces(response.data);
    });
  }
}
