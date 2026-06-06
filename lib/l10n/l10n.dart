import 'package:flutter/widgets.dart';
import 'package:ucuzpark/l10n/gen/app_localizations.dart';

export 'package:ucuzpark/l10n/gen/app_localizations.dart';

extension AppLocalizationsX on BuildContext {
  /// The texts for the current language, for example `context.l10n.appTitle`.
  AppLocalizations get l10n => AppLocalizations.of(this);
}
