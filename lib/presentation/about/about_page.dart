import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ucuzpark/app/app_info.dart';
import 'package:ucuzpark/data/links/link_opener.dart';
import 'package:ucuzpark/data/map/map_tiles.dart';
import 'package:ucuzpark/l10n/l10n.dart';

/// Credits, licences and privacy.
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  /// The sentence that the licence of the data asks for. It must stay in
  /// Turkish and unchanged.
  static const _dataCredit =
      'Atıf 4.0 Uluslararası (CC BY 4.0) kapsamında lisanslanan kamu sektörü '
      'bilgilerini içerir.';

  static final Uri _dataLicence = Uri.https('data.ibb.gov.tr', 'license');
  static final Uri _mapIssue = Uri.https('www.openstreetmap.org', 'fixthemap');

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final version = l10n.aboutVersion(AppInfo.version);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.aboutTitle)),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          16 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          Text(l10n.appTitle, style: Theme.of(context).textTheme.headlineSmall),
          Text(version),
          _Section(
            title: l10n.aboutUnofficialTitle,
            texts: [l10n.aboutUnofficialBody, l10n.aboutEstimates],
          ),
          _Section(
            title: l10n.aboutDataTitle,
            texts: [l10n.aboutDataBody, _dataCredit],
            links: {l10n.aboutDataLicence: _dataLicence},
          ),
          _Section(
            title: l10n.aboutMapTitle,
            texts: [l10n.aboutMapBody],
            links: {
              l10n.aboutMapLicence: MapTiles.copyrightPage,
              l10n.aboutMapIssue: _mapIssue,
            },
          ),
          _Section(
            title: l10n.aboutPrivacyTitle,
            texts: [l10n.aboutPrivacyBody],
          ),
          const SizedBox(height: 24),
          OutlinedButton(
            onPressed: () => showLicensePage(
              context: context,
              applicationName: l10n.appTitle,
              applicationVersion: version,
            ),
            child: Text(l10n.aboutLicences),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.texts,
    this.links = const {},
  });

  final String title;
  final List<String> texts;
  final Map<String, Uri> links;

  Future<void> _open(BuildContext context, Uri link) async {
    final messenger = ScaffoldMessenger.of(context);
    final failedMessage = context.l10n.linkNotOpened;

    if (!await context.read<LinkOpener>().open(link)) {
      messenger.showSnackBar(SnackBar(content: Text(failedMessage)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          for (final text in texts)
            Padding(padding: const EdgeInsets.only(top: 4), child: Text(text)),
          for (final MapEntry(key: label, value: link) in links.entries)
            TextButton.icon(
              onPressed: () => _open(context, link),
              icon: const Icon(Icons.open_in_new, size: 18),
              label: Text(label),
            ),
        ],
      ),
    );
  }
}
