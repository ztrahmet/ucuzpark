import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens links in other apps, such as the browser.
class LinkOpener {
  const LinkOpener();

  /// Returns false if no app can open [link].
  Future<bool> open(Uri link) async {
    try {
      return await launchUrl(link, mode: LaunchMode.externalApplication);
    } on PlatformException {
      return false;
    }
  }
}
