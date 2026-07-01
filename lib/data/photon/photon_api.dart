import 'package:dio/dio.dart';
import 'package:ucuzpark/data/http/api_call.dart';
import 'package:ucuzpark/data/photon/place_parser.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';
import 'package:ucuzpark/domain/models/destination.dart';

/// Place search by Photon, which uses OpenStreetMap data.
class PhotonApi {
  const PhotonApi(this._dio);

  static const _url = 'https://photon.komoot.io/api/';

  /// West, south, east and north edge of Istanbul province.
  static const _istanbul = '27.95,40.80,29.95,41.60';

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
