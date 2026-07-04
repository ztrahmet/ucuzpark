import 'package:mocktail/mocktail.dart';
import 'package:ucuzpark/data/ispark/ispark_api.dart';
import 'package:ucuzpark/data/repositories/place_repository.dart';

class MockIsparkApi extends Mock implements IsparkApi {}

class MockPlaceRepository extends Mock implements PlaceRepository {}
