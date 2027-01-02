import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ucuzpark/l10n/l10n.dart';
import 'package:ucuzpark/presentation/design/app_theme.dart';
import 'package:ucuzpark/presentation/design/loading.dart';
import 'package:ucuzpark/presentation/design/tiles.dart';
import 'package:ucuzpark/presentation/sheet/sheet_content.dart';

/// The licences of everything that is built into the app.
class const LicencesPage({required final VoidCallback onLeave, super.key})
    extends StatefulWidget {
  @override
  State<LicencesPage> createState() => _LicencesPageState();
}

class _LicencesPageState extends State<LicencesPage> {
  late final Future<Map<String, List<LicenseEntry>>> _licences = _load();

  /// By the name of the package, in alphabetical order.
  static Future<Map<String, List<LicenseEntry>>> _load() async {
    final entries = <String, List<LicenseEntry>>{};
    await for (final entry in LicenseRegistry.licenses) {
      for (final package in entry.packages) {
        entries.putIfAbsent(package, () => []).add(entry);
      }
    }
    final names = entries.keys.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return {for (final name in names) name: entries[name]!};
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return SheetContent(
      title: l10n.aboutLicences,
      size: .full,
      onBack: widget.onLeave,
      slivers: [
        FutureBuilder(
          future: _licences,
          builder: (context, snapshot) {
            final licences = snapshot.data?.entries.toList();
            if (licences == null) {
              return const SliverToBoxAdapter(
                child: Center(child: Spinner(size: 32)),
              );
            }
            return SliverList.builder(
              itemCount: licences.length,
              itemBuilder: (context, index) => Padding(
                padding: const .only(bottom: 8),
                child: Expandable(
                  title: licences[index].key,
                  child: _LicenceText(licences[index].value),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class const _LicenceText(final List<LicenseEntry> entries)
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: .start,
      spacing: 8,
      children: [
        for (final entry in entries)
          for (final paragraph in entry.paragraphs)
            Padding(
              padding: .only(left: 12.0 * paragraph.indent.clamp(0, 4)),
              child: Text(paragraph.text, style: AppText.small),
            ),
      ],
    );
  }
}
