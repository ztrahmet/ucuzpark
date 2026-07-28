import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/data/links/link_opener.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';

void main() {
  const place = GeoPoint(41.0246, 29.0915);
  late List<Uri> opened;

  /// Can only open links that start with [scheme].
  LinkOpener openerFor(String? scheme) {
    opened = [];
    return LinkOpener(
      launch: (link) async {
        opened.add(link);
        return link.scheme == scheme;
      },
    );
  }

  group('LinkOpener.openDirections', () {
    test('prefers the maps app of the user', () async {
      final result = await openerFor(
        'geo',
      ).openDirections(place, name: 'Şişli (Açık) Otoparkı');

      expect(result, isTrue);
      final link = opened.single.toString();
      expect(link, startsWith('geo:41.0246,29.0915?q=41.0246,29.0915('));
      expect(link, endsWith(')'));
      expect(Uri.decodeComponent(link), endsWith('(Şişli  Açık  Otoparkı)'));
    });

    test('uses the browser without a maps app', () async {
      final result = await openerFor(
        'https',
      ).openDirections(place, name: 'Test');

      expect(result, isTrue);
      expect(
        opened.last.toString(),
        'https://www.google.com/maps/dir/'
        '?api=1&destination=41.0246%2C29.0915',
      );
    });

    test('reports when nothing can be opened', () async {
      expect(
        await openerFor(null).openDirections(place, name: 'Test'),
        isFalse,
      );
    });
  });

  test('a platform error counts as not opened', () async {
    final opener = LinkOpener(
      launch: (_) => throw PlatformException(code: 'ACTIVITY_NOT_FOUND'),
    );

    expect(await opener.open(Uri.https('example.org')), isFalse);
  });
}
