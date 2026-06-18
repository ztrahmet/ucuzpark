import 'package:dio/dio.dart';
import 'package:ucuzpark/data/http/api_call.dart';
import 'package:ucuzpark/data/ispark/car_park_detail_parser.dart';
import 'package:ucuzpark/data/ispark/car_park_parser.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';
import 'package:ucuzpark/domain/models/car_park.dart';
import 'package:ucuzpark/domain/models/car_park_detail.dart';

/// The İSPARK part of the İBB open data API. All methods throw an
/// [ApiException] when loading fails.
class IsparkApi {
  const IsparkApi(this._dio);

  static const _baseUrl = 'https://api.ibb.gov.tr/ispark';

  final Dio _dio;

  Future<List<CarPark>> fetchCarParks() {
    return runApiCall(() async {
      final response = await _dio.get<Object?>('$_baseUrl/Park');
      return parseCarParks(response.data);
    });
  }

  /// Returns null if there is no car park with this [id].
  Future<CarParkDetail?> fetchCarParkDetail(int id) {
    return runApiCall(() async {
      final response = await _dio.get<Object?>(
        '$_baseUrl/ParkDetay',
        queryParameters: {'id': id},
      );
      return parseCarParkDetail(response.data);
    });
  }
}
