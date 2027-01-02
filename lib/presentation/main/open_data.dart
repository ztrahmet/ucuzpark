import 'package:flutter/widgets.dart';
import 'package:ucuzpark/data/repositories/connection.dart';
import 'package:ucuzpark/data/repositories/parking_repository.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';
import 'package:ucuzpark/domain/models/parking_option.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';
import 'package:ucuzpark/domain/models/settings.dart';
import 'package:ucuzpark/presentation/car_park/car_park_cubit.dart';
import 'package:ucuzpark/presentation/home/city_cubit.dart';
import 'package:ucuzpark/presentation/navigation/app_address.dart';
import 'package:ucuzpark/presentation/now.dart';
import 'package:ucuzpark/presentation/results/results_cubit.dart';

/// The data that the map and the open pages share. It follows the address.
class OpenData(
  final ParkingRepository _repository,
  final Connection _connection, {
  required final Now _now,
}) {
  late final city = CityCubit(_repository);

  /// Only while there is a destination.
  ResultsCubit? results;

  /// Only while the page of a car park is open.
  CarParkCubit? carPark;

  ParkingSearch? _search;

  /// The car parks that match the search, or all of the city without one.
  List<ParkingOption> get options => switch (results?.state) {
    ResultsLoaded(:final options) => options,
    null => city.state.options,
    _ => const [],
  };

  /// Why the visible data is not the latest, and when it was loaded. Nothing
  /// for a page without data, as it explains that itself. Only the start page
  /// does not.
  (ApiException?, DateTime?) get problem => switch ((
    carPark?.state,
    results?.state,
  )) {
    (CarParkLoaded(:final error, :final option), _) => (error, option.dataFrom),
    (_, ResultsLoaded(:final error, :final dataFrom)) => (error, dataFrom),
    (null, null) => (city.state.error, city.state.listedAt),
    _ => (null, null),
  };

  /// Gets what the pages of an [address] need.
  void open(AppAddress address, Settings settings) {
    _openResults(address.search(settings));
    _openCarPark(address.carParkId, (
      visit: address.visit(settings),
      destination: address.destination?.location,
      usesParkAndRide: settings.usesParkAndRide,
    ));
  }

  void _openResults(ParkingSearch? search) {
    if (search == null && results != null) {
      results!.close().ignore();
      results = null;
      // Nobody asked for the city meanwhile.
      city.load().ignore();
    } else if (search != null && results == null) {
      results = ResultsCubit(_repository, search)..load().ignore();
    } else if (search != null && search != _search) {
      results!.change(search).ignore();
    }
    _search = search;
  }

  void _openCarPark(int? id, CarParkQuery query) {
    if (id == carPark?.carParkId) {
      carPark?.change(query);
      return;
    }
    carPark?.close().ignore();
    carPark = id == null
        ? null
        : (CarParkCubit(
            _repository,
            carParkId: id,
            query: query,
            known: _knownCarPark(id, query),
          )..load().ignore());
  }

  /// What the list or the map knows about a car park, judged for its own page.
  ParkingOption? _knownCarPark(int id, CarParkQuery query) {
    final option = options
        .where((option) => option.carPark.id == id)
        .firstOrNull;
    if (option == null) return null;

    return ParkingOption.evaluate(
      option.known,
      query.visit,
      now: _now(),
      destination: query.destination,
      usesParkAndRide: query.usesParkAndRide,
    );
  }

  /// Loads what is missing or old. Without a connection, this also asks for
  /// what is not old, to notice when it is back.
  void askAgain() {
    final refresh = !_connection.isOnline.value;
    (results?.load ?? city.load)(refresh: refresh).ignore();
    carPark?.askAgain();
  }

  /// Loads everything that is visible.
  void retry() {
    city.load(refresh: true).ignore();
    results?.load(refresh: true).ignore();
    carPark?.load().ignore();
  }

  void close() {
    city.close().ignore();
    results?.close().ignore();
    carPark?.close().ignore();
  }
}

/// Builds again whenever some of the [data] changes.
class const OpenDataBuilder({
  required final OpenData data,
  required final WidgetBuilder builder,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: data.city.stream,
      builder: (_, _) => StreamBuilder(
        stream: data.results?.stream,
        builder: (_, _) => StreamBuilder(
          stream: data.carPark?.stream,
          builder: (context, _) => builder(context),
        ),
      ),
    );
  }
}
