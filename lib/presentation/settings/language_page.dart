import 'package:flutter/widgets.dart';
import 'package:ucuzpark/l10n/l10n.dart';
import 'package:ucuzpark/presentation/design/app_icon.dart';
import 'package:ucuzpark/presentation/design/app_theme.dart';
import 'package:ucuzpark/presentation/design/buttons.dart';
import 'package:ucuzpark/presentation/sheet/sheet_content.dart';

/// All languages of the app.
class const LanguagePage({
  required final String? language,
  required final ValueChanged<String?> onChanged,
  required final VoidCallback onLeave,
  super.key,
}) extends StatelessWidget {
  /// In their own words, so that everybody finds theirs.
  static const _names = {'en': 'English', 'tr': 'Türkçe'};

  /// Null is the language of the phone.
  static String nameOf(String? language, AppLocalizations l10n) =>
      _names[language] ?? l10n.settingsPhone;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return SheetContent(
      title: l10n.settingsLanguage,
      size: .full,
      onBack: onLeave,
      slivers: [
        SliverList.list(
          children: [
            for (final other in [null, ..._names.keys])
              Tappable(
                onTap: () => onChanged(other),
                isSelected: other == language,
                child: Container(
                  constraints: const BoxConstraints(minHeight: 60),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: context.colors.line),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(nameOf(other, l10n), style: AppText.label),
                      ),
                      if (other == language) const AppIcon(AppIcons.check),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
