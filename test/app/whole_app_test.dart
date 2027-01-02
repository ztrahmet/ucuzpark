import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/data/database/app_database.dart';
import 'package:ucuzpark/data/ispark/ispark_api.dart';
import 'package:ucuzpark/data/photon/photon_api.dart';
import 'package:ucuzpark/data/repositories/connection.dart';
import 'package:ucuzpark/data/repositories/parking_repository.dart';
import 'package:ucuzpark/data/repositories/place_repository.dart';
import 'package:ucuzpark/data/repositories/settings_repository.dart';
import 'package:ucuzpark/presentation/car_park/car_park_page.dart';
import 'package:ucuzpark/presentation/parking/option_card.dart';

import '../helpers/app_robot.dart';
import '../helpers/car_parks.dart';
import '../helpers/fake_http_adapter.dart';

/// Nothing is fake here but the phone, the map and the servers. The other tests
/// of pages use repositories that do not judge anything.
void main() {
  late _Servers servers;
  late AppDatabase database;

  setUp(() {
    servers = _Servers();
    database = AppDatabase(
      // Without this, closing a stream would leave a timer.
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    addTearDown(database.close);
  });

  /// Starts the app with what the database knows.
  Future<void> start(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    final dio = Dio()..httpClientAdapter = servers;
    final connection = Connection(
      Stream.value([if (servers.areReachable) .wifi else .none]),
    );
    final settings = SettingsRepository(database);
    await tester.startApp(
      parking: ParkingRepository(
        IsparkApi(dio),
        database,
        connection,
        // The discount for Park and Ride ends one day.
        now: () => testTime,
      ),
      places: PlaceRepository(PhotonApi(dio), database, connection),
      settingsRepository: settings,
      settings: (await tester.runAsync(settings.load))!,
      connection: connection,
    );
    await tester.settle();
  }

  /// The names and prices in the list, best first.
  List<(String, String)> list(WidgetTester tester) => [
    for (final card in find.byType(OptionCard).evaluate())
      if (find
              .descendant(
                of: find.byWidget(card.widget),
                matching: find.byType(Text),
              )
              .evaluate()
              .map((text) => (text.widget as Text).data!)
              .toList()
          case final texts)
        (
          texts.firstWhere((text) => text.startsWith('Test')),
          texts.firstWhere((text) => text.startsWith('₺')),
        ),
  ];

  Future<void> findModa(WidgetTester tester) async {
    await tester.tapText('Where to?');
    await tester.search('Moda');
    await tester.settle();
    await tester.tapText('Kadıköy');
    await tester.settle();
  }

  testWidgets('finds the cheapest car park for each stay', (tester) async {
    await start(tester);
    await findModa(tester);
    expect(list(tester), [('Test A', '₺100'), ('Test B', '₺120')]);

    // For a whole day.
    await tester.slideRuler(100);
    expect(list(tester), [('Test B', '₺200'), ('Test A', '₺500')]);
    await tester.tapText('Test A');
    expect(find.byType(CarParkPage), findsOneWidget);
    expect(find.text('₺500').hitTestable(), findsWidgets);
    expect(find.textContaining('in a straight line'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Up to 2 h: ₺100'));
    await tester.settle();
    expect(find.text('₺100').hitTestable(), findsWidgets);
    await tester.pressBack();
    expect(list(tester).first, ('Test A', '₺100'));
  });

  testWidgets('counts half prices everywhere for those who use them', (
    tester,
  ) async {
    await start(tester);
    await findModa(tester);
    await tester.slideRuler(100);
    await tester.tapButton('Settings');
    await tester.tap(find.bySemanticsLabel(RegExp('I use Park and Ride')));
    await tester.settle();
    await tester.tapButton('Close');
    expect(list(tester), [('Test B', '₺200'), ('Test A', '₺250')]);

    await tester.tapText('Test A');
    expect(find.text('₺250').hitTestable(), findsWidgets);
    expect(find.bySemanticsLabel('Up to 2 h: ₺50'), findsOneWidget);
  });

  testWidgets('remembers everything for the next start without a connection', (
    tester,
  ) async {
    await start(tester);
    await findModa(tester);
    await tester.tapButton('Settings');
    await tester.tapText('Dark');
    await tester.tapButton('Longer');

    servers.areReachable = false;
    await start(tester);
    expect(find.textContaining('Offline'), findsOneWidget);
    await tester.tapText('Moda');
    expect(find.text('3 h'), findsWidgets);
    expect(list(tester), [('Test B', '₺200'), ('Test A', '₺500')]);
  });
}

/// Answers like the real services.
class _Servers implements HttpClientAdapter {
  bool areReachable = true;

  /// A is cheaper for two hours, and B for a day. Only A has the discount for
  /// Park and Ride.
  static const _tariffs = {
    1487: '0-2 Saat : 100,00;Tam Gün : 500,00',
    7: '0-2 Saat : 120,00;Tam Gün : 200,00',
  };

  static Map<String, Object?> _carPark(int id, String name, String latitude) =>
      {
        'parkID': id,
        'parkName': name,
        'lat': latitude,
        'lng': '29.0',
        'capacity': 100,
        'emptyCapacity': 40,
        'workHours': '24 Saat',
        'parkType': 'AÇIK OTOPARK',
      };

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Object?>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (!areReachable) {
      return failWith(DioExceptionType.connectionError)(options);
    }
    final uri = options.uri;
    final json = switch (uri.pathSegments.last) {
      'Park' => [
        _carPark(1487, 'Test A', '41.001'),
        _carPark(7, 'Test B', '41.002'),
      ],
      'ParkDetay' => [
        {
          'parkID': 7,
          'tariff': _tariffs[int.parse(uri.queryParameters['id']!)],
          'freeTime': 0,
          'monthlyFee': 0,
        },
      ],
      'get_all_park_location_avp_parket_devamet' => {
        'result': {'areas': <Object>[]},
      },
      _ when uri.host == 'photon.komoot.io' => {
        'features': [
          {
            'properties': {
              'name': uri.queryParameters['q'],
              'city': 'Kadıköy',
              'state': 'İstanbul',
            },
            'geometry': {
              'coordinates': [29.0, 41.0],
            },
          },
        ],
      },
      _ => throw StateError('Unexpected request: $uri'),
    };
    return answer(jsonEncode(json))(options);
  }

  @override
  void close({bool force = false}) {}
}
