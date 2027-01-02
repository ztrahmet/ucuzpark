import 'package:equatable/equatable.dart';
import 'package:ucuzpark/domain/istanbul.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';
import 'package:ucuzpark/domain/models/settings.dart';
import 'package:ucuzpark/domain/models/visit.dart';

enum AppPage {
  home,
  results,
  carPark,
  search,
  settings,
  language,
  about,
  licences;

  /// Whether this belongs to the map. The other pages cover it.
  bool get isOnMap => index <= carPark.index;

  /// Whether this is the settings or a page that they lead to.
  bool get isMenu => index >= settings.index;
}

/// Which pages are open, and what the user has chosen on them.
///
/// It can be written as a text such as "/results/3068?lat=41.0&lng=29.0&…",
/// which Android keeps when it closes the app in the background. So everything
/// that must still be there afterwards belongs here, and only here.
class const AppAddress({
  /// All open pages, the visible one last. The first is always the start page.
  final List<AppPage> pages = const [AppPage.home],

  /// Only if the page of a car park is open.
  final int? carParkId,

  /// Only if the results are open.
  final Destination? destination,

  /// Null for the usual stay of the user.
  final Duration? stay,

  /// Null for arriving now.
  final DateTime? arrival,

  final int radiusInMeters = _defaultRadius,
  final ResultOrder order = .cheapest,
}) extends Equatable {
  /// Reads an [address] and leaves out what is missing or not valid.
  factory parse(Uri address) {
    final query = address.queryParameters;
    final destination = _readDestination(query);
    final pages = [AppPage.home];
    int? carParkId;
    for (final segment in address.pathSegments) {
      final id = int.tryParse(segment);
      final page = id != null ? AppPage.carPark : _named[segment];
      if (page == null || !_canOpen(page, pages.last, destination)) break;
      carParkId = id ?? carParkId;
      pages.add(page);
    }

    return AppAddress(
      pages: pages,
      carParkId: carParkId,
      // The start page is for choosing a new one.
      destination: pages.contains(AppPage.results) ? destination : null,
      stay: Visit.stays
          .where((stay) => '${stay.inMinutes}' == query['stay'])
          .firstOrNull,
      arrival: DateTime.tryParse(query['arrival'] ?? ''),
      radiusInMeters:
          ParkingSearch.radii
              .where((radius) => '$radius' == query['radius'])
              .firstOrNull ??
          _defaultRadius,
      order:
          ResultOrder.values.asNameMap()[query['order']] ??
          ResultOrder.cheapest,
    );
  }

  static const _defaultRadius = 1000;

  static final Map<String, AppPage> _named = {
    for (final page in AppPage.values)
      if (page != .home && page != .carPark) page.name: page,
  };

  AppPage get page => pages.last;

  Visit visit(Settings settings) {
    return Visit(stay: stay ?? settings.usualStay, arrival: arrival);
  }

  /// Null without a destination.
  ParkingSearch? search(Settings settings) {
    final destination = this.destination;
    if (destination == null) return null;
    return ParkingSearch(
      destination: destination,
      visit: visit(settings),
      radiusInMeters: radiusInMeters,
      order: order,
      usesParkAndRide: settings.usesParkAndRide,
    );
  }

  /// The address after going back once, or null on the start page.
  AppAddress? get below {
    if (pages.length == 1) return null;
    return _with(
      pages: pages.sublist(0, pages.length - 1),
      carParkId: page == .carPark ? null : carParkId,
      destination: page == .results ? null : destination,
    );
  }

  /// The page below settings, search and the like.
  AppPage get basePage => pages.lastWhere((page) => page.isOnMap);

  /// The same without settings, search and the like.
  AppAddress get base {
    return _with(
      pages: pages.where((page) => page.isOnMap).toList(),
      carParkId: carParkId,
      destination: destination,
    );
  }

  /// The start page, for a new destination with the same choices.
  AppAddress get start {
    return _with(
      pages: const [AppPage.home],
      carParkId: null,
      destination: null,
    );
  }

  /// Opens [page] and closes those that do not lead to it. Beside the map, the
  /// user can also open one while another covers the sheet. Nothing changes if
  /// none leads to it, such as after a tap on a page that is just closing.
  AppAddress open(AppPage page, {int? carParkId}) {
    final below = pages.lastIndexWhere(
      (below) => _canOpen(page, below, destination),
    );
    if (below < 0) return this;
    return _with(
      pages: [...pages.take(below + 1), page],
      carParkId: carParkId ?? this.carParkId,
      destination: destination,
    );
  }

  AppAddress openCarPark(int id) => open(AppPage.carPark, carParkId: id);

  /// Shows the results for [destination], without any page above them.
  AppAddress goTo(Destination destination) {
    return _with(
      pages: const [AppPage.home, AppPage.results],
      carParkId: null,
      destination: destination,
    );
  }

  AppAddress _with({
    required List<AppPage> pages,
    required int? carParkId,
    required Destination? destination,
  }) {
    return AppAddress(
      pages: pages,
      carParkId: carParkId,
      destination: destination,
      stay: stay,
      arrival: arrival,
      radiusInMeters: radiusInMeters,
      order: order,
    );
  }

  /// The same pages for another search. A null [visit] changes nothing.
  AppAddress change({Visit? visit, int? radiusInMeters, ResultOrder? order}) {
    return AppAddress(
      pages: pages,
      carParkId: carParkId,
      destination: destination,
      stay: visit?.stay ?? stay,
      arrival: visit == null ? arrival : visit.arrival,
      radiusInMeters: radiusInMeters ?? this.radiusInMeters,
      order: order ?? this.order,
    );
  }

  Uri toUri() {
    return Uri(
      path: [
        for (final page in pages)
          switch (page) {
            .home => '',
            .carPark => '$carParkId',
            _ => page.name,
          },
        // The start page alone is "/".
        if (pages.length == 1) '',
      ].join('/'),
      queryParameters: {
        if (destination case final destination?)
          ..._writeDestination(destination),
        if (stay case final stay?) 'stay': '${stay.inMinutes}',
        if (arrival case final arrival?) 'arrival': _writeTime(arrival),
        'radius': '$radiusInMeters',
        'order': order.name,
      },
    );
  }

  static bool _canOpen(AppPage page, AppPage below, Destination? destination) {
    return switch (page) {
      .home => false,
      .results => below == .home && destination != null,
      .carPark => below == .home || below == .results,
      .search || .settings => below.isOnMap,
      .language || .about => below == .settings,
      .licences => below == .about,
    };
  }

  static Destination? _readDestination(Map<String, String> query) {
    final latitude = double.tryParse(query['lat'] ?? '');
    final longitude = double.tryParse(query['lng'] ?? '');
    if (latitude == null || longitude == null) return null;

    final location = GeoPoint(latitude, longitude);
    if (!Istanbul.contains(location)) return null;

    if (query case {'name': final name, 'area': final area}) {
      return Place(name: name, area: area, location: location);
    }
    if (DateTime.tryParse(query['foundAt'] ?? '') case final foundAt?) {
      return CurrentLocation(
        location,
        foundAt: foundAt,
        isApproximate: query.containsKey('approximate'),
      );
    }
    return MapPoint(location);
  }

  static Map<String, String> _writeDestination(Destination destination) => {
    'lat': '${destination.location.latitude}',
    'lng': '${destination.location.longitude}',
    ...switch (destination) {
      Place(:final name, :final area) => {'name': name, 'area': area},
      CurrentLocation(:final foundAt, :final isApproximate) => {
        'foundAt': _writeTime(foundAt),
        if (isApproximate) 'approximate': '',
      },
      MapPoint() => const {},
    },
  };

  static String _writeTime(DateTime time) => time.toUtc().toIso8601String();

  @override
  List<Object?> get props => [
    pages,
    carParkId,
    destination,
    stay,
    arrival,
    radiusInMeters,
    order,
  ];
}
