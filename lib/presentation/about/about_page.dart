import 'package:flutter/widgets.dart';
import 'package:ucuzpark/l10n/l10n.dart';
import 'package:ucuzpark/presentation/design/app_theme.dart';
import 'package:ucuzpark/presentation/design/buttons.dart';
import 'package:ucuzpark/presentation/design/texts.dart';
import 'package:ucuzpark/presentation/sheet/sheet_content.dart';

/// Credits, licences and privacy.
class const AboutPage({
  required final ValueChanged<Uri> onLink,
  required final VoidCallback onLicences,
  required final VoidCallback onLeave,
  super.key,
}) extends StatelessWidget {
  /// The same as in pubspec.yaml. A test checks this.
  static const version = '0.1.0';

  /// The sentence that the licence of the data asks for. It must stay in
  /// Turkish and unchanged.
  static const _dataCredit =
      'Atıf 4.0 Uluslararası (CC BY 4.0) kapsamında lisanslanan kamu sektörü '
      'bilgilerini içerir.';

  static final Uri _dataLicence = Uri.https('data.ibb.gov.tr', 'license');
  static final Uri _mapIssue = Uri.https('www.openstreetmap.org', 'fixthemap');

  /// Also opened by the credit on the map.
  static final Uri mapLicence = Uri.https('www.openstreetmap.org', 'copyright');

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    LinkButton link(String text, Uri link) {
      return LinkButton(text, onTap: () => onLink(link));
    }

    return SheetContent(
      title: l10n.aboutTitle,
      size: .full,
      onBack: onLeave,
      slivers: [
        SliverList.list(
          children: [
            _Section(l10n.aboutIndependentTitle, [
              Text(l10n.aboutIndependentBody),
              Text(l10n.aboutEstimates),
            ]),
            _Section(l10n.aboutPrivacyTitle, [Text(l10n.aboutPrivacyBody)]),
            _Section(l10n.aboutDataTitle, [
              Text(l10n.aboutDataBody),
              const Text(_dataCredit),
              link(l10n.aboutDataLicence, _dataLicence),
            ]),
            _Section(l10n.aboutMapTitle, [
              Text(l10n.aboutMapBody),
              link(l10n.aboutMapLicence, mapLicence),
              link(l10n.aboutMapIssue, _mapIssue),
            ]),
            MainButton(text: l10n.aboutLicences, onTap: onLicences),
            const SizedBox(height: 16),
            SmallText(
              '${l10n.appTitle} · ${l10n.aboutVersion(version)}',
              textAlign: .center,
            ),
            const SizedBox(height: 16),
          ],
        ),
      ],
    );
  }
}

class const _Section(final String title, final List<Widget> children)
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const .only(bottom: 24),
      child: Column(
        crossAxisAlignment: .start,
        spacing: 6,
        children: [
          Semantics(header: true, child: Text(title, style: AppText.title)),
          ...children,
        ],
      ),
    );
  }
}
