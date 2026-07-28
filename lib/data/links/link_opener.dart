import 'package:flutter/services.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:url_launcher/url_launcher.dart';

typedef LaunchLink = Future<bool> Function(Uri link);

/// Opens links in other apps, such as the browser.
class LinkOpener {
  const LinkOpener({this._launch = _launchInOtherApp});

  final LaunchLink _launch;

  static Future<bool> _launchInOtherApp(Uri link) {
    return launchUrl(link, mode: LaunchMode.externalApplication);
  }

  /// Returns false if no app can open [link].
  Future<bool> open(Uri link) async {
    try {
      return await _launch(link);
    } on PlatformException {
      return false;
    }
  }

  /// Shows [place] in the maps app the user prefers, ready for directions.
  /// Without a maps app, it opens directions in the browser.
  ///
  /// Returns false if neither works.
  Future<bool> openDirections(GeoPoint place, {required String name}) async {
    final position = '${place.latitude},${place.longitude}';
    // In a "geo:" link, the label is in brackets, so it cannot contain any.
    final label = Uri.encodeComponent(name.replaceAll(RegExp('[()]'), ' '));

    return await open(Uri.parse('geo:$position?q=$position($label)')) ||
        await open(
          Uri.https('www.google.com', 'maps/dir/', {
            'api': '1',
            'destination': position,
          }),
        );
  }
}
