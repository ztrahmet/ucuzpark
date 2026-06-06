import 'package:flutter/material.dart';
import 'package:ucuzpark/l10n/l10n.dart';

class UcuzParkApp extends StatelessWidget {
  const UcuzParkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => context.l10n.appTitle,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(child: Text(context.l10n.searchIntroTitle)),
        ),
      ),
    );
  }
}
