import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ucuzpark/data/links/link_opener.dart';
import 'package:ucuzpark/data/map/map_tiles.dart';
import 'package:ucuzpark/l10n/l10n.dart';
import 'package:ucuzpark/presentation/about/app_info.dart';
import 'package:ucuzpark/presentation/widgets/section.dart';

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
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            16 + MediaQuery.paddingOf(context).bottom,
          ),
          children: [
            Text(
              l10n.appTitle,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            Text(version),
            Section(
              title: l10n.aboutUnofficialTitle,
              children: [
                _Paragraph(l10n.aboutUnofficialBody),
                _Paragraph(l10n.aboutEstimates),
              ],
            ),
            Section(
              title: l10n.aboutDataTitle,
              children: [
                _Paragraph(l10n.aboutDataBody),
                const _Paragraph(_dataCredit),
                _Link(l10n.aboutDataLicence, _dataLicence),
              ],
            ),
            Section(
              title: l10n.aboutMapTitle,
              children: [
                _Paragraph(l10n.aboutMapBody),
                _Link(l10n.aboutMapLicence, MapTiles.copyrightPage),
                _Link(l10n.aboutMapIssue, _mapIssue),
              ],
            ),
            Section(
              title: l10n.aboutPrivacyTitle,
              children: [_Paragraph(l10n.aboutPrivacyBody)],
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
      ),
    );
  }
}

class _Paragraph extends StatelessWidget {
  const _Paragraph(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text),
    );
  }
}

class _Link extends StatelessWidget {
  const _Link(this.label, this.link);

  final String label;
  final Uri link;

  Future<void> _open(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final failedMessage = context.l10n.linkNotOpened;

    if (!await context.read<LinkOpener>().open(link)) {
      messenger.showSnackBar(SnackBar(content: Text(failedMessage)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: () => _open(context),
      icon: const Icon(Icons.open_in_new, size: 18),
      label: Text(label),
    );
  }
}
