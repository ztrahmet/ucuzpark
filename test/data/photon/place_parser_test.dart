import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/data/photon/place_parser.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';

import '../../helpers/fixtures.dart';

void main() {
  Map<String, dynamic> response(List<Object?> features) => {
    'type': 'FeatureCollection',
    'features': features,
  };

  Map<String, dynamic> feature(Map<String, dynamic> properties) => {
    'properties': {'state': 'İstanbul', ...properties},
    'geometry': {
      'type': 'Point',
      'coordinates': [28.98, 41.03],
    },
  };

  group('parsePlaces', () {
    test('reads real places and shows each one once', () {
      final places = parsePlaces(readFixture('photon/taksim'));

      expect(
        places.first,
        const Place(
          name: 'Taksim',
          area: 'Taksim Meydanı, Gümüşsuyu, Beyoğlu',
          location: GeoPoint(41.0380506, 28.985549),
        ),
      );
      expect(places.map((place) => (place.name, place.area)), [
        ('Taksim', 'Taksim Meydanı, Gümüşsuyu, Beyoğlu'),
        ('Taksim Meydanı', 'Gümüşsuyu, Beyoğlu'),
        ('Taksim', 'Gümüşsuyu, Beyoğlu'),
        ('Taksim', 'Sanayi Caddesi, Yamanevler, Ümraniye'),
        ('Taksim', 'Cumhuriyet Caddesi, Gümüşsuyu, Beyoğlu'),
      ]);
    });

    test('leaves out other provinces', () {
      expect(parsePlaces(readFixture('photon/gebze')), isEmpty);
    });

    test('is empty when nothing was found', () {
      expect(parsePlaces(readFixture('photon/no_results')), isEmpty);
    });

    test('names an address after its street and number', () {
      final places = parsePlaces(
        response([
          feature({
            'street': 'Moda Caddesi',
            'housenumber': '12',
            'city': 'Kadıköy',
          }),
        ]),
      );

      expect(places.single.name, 'Moda Caddesi 12');
      expect(places.single.area, 'Kadıköy');
    });

    test('leaves out broken records', () {
      final places = parsePlaces(
        response([
          null,
          {'properties': <String, dynamic>{}},
          {
            ...feature({'name': 'No position'}),
            'geometry': null,
          },
          feature({'name': 42}),
          feature({'city': 'Kadıköy'}),
          feature({'name': 'Moda'}),
        ]),
      );

      expect(places.map((place) => place.name), ['Moda']);
    });

    test('fails when the response has no list of places', () {
      for (final broken in [null, '<html>', <String, dynamic>{}]) {
        expect(() => parsePlaces(broken), throwsFormatException);
      }
    });
  });
}
