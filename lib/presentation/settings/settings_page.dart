import 'package:flutter/widgets.dart';
import 'package:ucuzpark/domain/models/settings.dart';
import 'package:ucuzpark/domain/models/visit.dart';
import 'package:ucuzpark/l10n/l10n.dart';
import 'package:ucuzpark/presentation/design/app_icon.dart';
import 'package:ucuzpark/presentation/design/app_theme.dart';
import 'package:ucuzpark/presentation/design/buttons.dart';
import 'package:ucuzpark/presentation/design/texts.dart';
import 'package:ucuzpark/presentation/format.dart';
import 'package:ucuzpark/presentation/settings/language_page.dart';
import 'package:ucuzpark/presentation/sheet/sheet_content.dart';

class const SettingsPage({
  required final Settings settings,
  required final ValueChanged<Settings> onChanged,
  required final VoidCallback onLanguage,
  required final VoidCallback onAbout,
  required final VoidCallback onLeave,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final stay = Visit.usualStays.indexOf(settings.usualStay);
    void Function()? changeStay(int index) =>
        index < 0 || index >= Visit.usualStays.length
        ? null
        : () =>
              onChanged(settings.copyWith(usualStay: Visit.usualStays[index]));

    return SheetContent(
      title: l10n.settingsTitle,
      size: .full,
      onClose: onLeave,
      slivers: [
        SliverList.list(
          children: [
            _Setting(
              child: Row(
                children: [
                  Expanded(
                    child: Text(l10n.settingsStay, style: AppText.label),
                  ),
                  IconTapButton(
                    icon: .minus,
                    label: l10n.settingsStayShorter,
                    isRaised: true,
                    onTap: changeStay(stay - 1),
                  ),
                  ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 76),
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        l10n.duration(settings.usualStay),
                        textAlign: .center,
                        style: AppText.title,
                      ),
                    ),
                  ),
                  IconTapButton(
                    icon: .plus,
                    label: l10n.settingsStayLonger,
                    isRaised: true,
                    onTap: changeStay(stay + 1),
                  ),
                ],
              ),
            ),
            _Setting(
              child: SwitchRow(
                title: l10n.settingsParkAndRide,
                details: l10n.settingsParkAndRideBody,
                value: settings.usesParkAndRide,
                onChanged: (value) =>
                    onChanged(settings.copyWith(usesParkAndRide: value)),
              ),
            ),
            _Setting(
              title: l10n.settingsTheme,
              child: ChoiceBar(
                values: ThemeChoice.values,
                value: settings.theme,
                text: (theme) => switch (theme) {
                  .phone => l10n.settingsPhone,
                  .light => l10n.settingsLight,
                  .dark => l10n.settingsDark,
                },
                onChanged: (theme) =>
                    onChanged(settings.copyWith(theme: theme)),
              ),
            ),
            _Setting(
              title: l10n.settingsMapTheme,
              child: ChoiceBar(
                values: MapThemeChoice.values,
                value: settings.mapTheme,
                text: (theme) => switch (theme) {
                  .app => l10n.settingsApp,
                  .light => l10n.settingsLight,
                  .dark => l10n.settingsDark,
                },
                onChanged: (theme) =>
                    onChanged(settings.copyWith(mapTheme: theme)),
              ),
            ),
            _MenuRow(
              title: l10n.settingsLanguage,
              details: LanguagePage.nameOf(settings.language, l10n),
              onTap: onLanguage,
            ),
            _MenuRow(
              title: l10n.aboutTitle,
              details: l10n.aboutSubtitle,
              onTap: onAbout,
            ),
          ],
        ),
      ],
    );
  }
}

class const _Setting({required final Widget child, final String? title})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 72),
      padding: const .symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: context.colors.line)),
      ),
      child: Column(
        mainAxisAlignment: .center,
        crossAxisAlignment: .stretch,
        children: [
          if (title case final title?)
            Padding(
              padding: const .only(bottom: 8),
              child: Semantics(
                header: true,
                child: Text(title, style: AppText.label),
              ),
            ),
          child,
        ],
      ),
    );
  }
}

/// Leads to another page.
class const _MenuRow({
  required final String title,
  required final String details,
  required final VoidCallback onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Tappable(
      onTap: onTap,
      child: _Setting(
        child: Row(
          children: [
            Expanded(
              child: TitleWithDetails(title: title, details: details),
            ),
            const AppIcon(AppIcons.next),
          ],
        ),
      ),
    );
  }
}
