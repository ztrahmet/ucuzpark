import 'package:dio/dio.dart';
import 'package:ucuzpark/data/http/api_call.dart';
import 'package:ucuzpark/data/ispark/car_park_detail_parser.dart';
import 'package:ucuzpark/data/ispark/car_park_parser.dart';
import 'package:ucuzpark/data/ispark/park_and_ride_parser.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';
import 'package:ucuzpark/domain/models/known_car_park.dart';

/// The İSPARK part of the İBB open data API. All methods throw an
/// [ApiException] when loading fails.
class const IsparkApi(final Dio _dio) {
  static const _baseUrl = 'https://api.ibb.gov.tr/ispark';
  static const _parkAndRideUrl = '$_baseUrl/parket-devamet';

  Future<List<ListedCarPark>> fetchCarParks() {
    return runApiCall(() async {
      final response = await _dio.get<Object?>('$_baseUrl/Park');
      return parseCarParks(response.data);
    });
  }

  /// The car parks for Park and Ride, including some that are missing in
  /// [fetchCarParks].
  Future<List<ListedCarPark>> fetchParkAndRide() {
    return runApiCall(() async {
      return parseParkAndRide(
        await _postParkAndRide('get_all_park_location_avp_parket_devamet', {}),
      );
    });
  }

  /// Returns null if there is no car park with this [id].
  Future<DetailAnswer?> fetchCarParkDetail(int id) {
    return runApiCall(() async {
      if (ParkAndRideId.isOne(id)) {
        return parseParkAndRideDetail(
          await _postParkAndRide('get_areas_detail_avp_parket_devamet', {
            'park_id': ParkAndRideId.toService(id),
          }),
          now: DateTime.now().toUtc(),
        );
      }

      final response = await _dio.get<Object?>(
        '$_baseUrl/ParkDetay',
        queryParameters: {'id': id},
      );
      return parseCarParkDetail(response.data);
    });
  }

  /// This service only reads data too, but it refuses GET.
  Future<Object?> _postParkAndRide(String method, Map<String, int> body) async {
    final response = await _dio.post<Object?>(
      '$_parkAndRideUrl/$method',
      data: body,
    );
    return response.data;
  }
}
