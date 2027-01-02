import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:ucuzpark/data/phone/link_opener.dart';
import 'package:ucuzpark/data/phone/location_service.dart';
import 'package:ucuzpark/data/repositories/connection.dart';
import 'package:ucuzpark/data/repositories/parking_repository.dart';
import 'package:ucuzpark/data/repositories/place_repository.dart';
import 'package:ucuzpark/data/repositories/settings_repository.dart';
import 'package:ucuzpark/domain/models/settings.dart';
import 'package:ucuzpark/l10n/l10n.dart';
import 'package:ucuzpark/presentation/design/app_scrolling.dart';
import 'package:ucuzpark/presentation/design/app_theme.dart';
import 'package:ucuzpark/presentation/main/main_screen.dart';
import 'package:ucuzpark/presentation/map/map_canvas.dart';
import 'package:ucuzpark/presentation/navigation/app_navigator.dart';
import 'package:ucuzpark/presentation/now.dart';
import 'package:ucuzpark/presentation/settings/settings_cubit.dart';

class const UcuzParkApp({
  required final ParkingRepository parkingRepository,
  required final PlaceRepository placeRepository,
  required final SettingsRepository settingsRepository,

  /// Those at the start of the app.
  required final Settings settings,

  required final LocationService locationService,
  required final MapCanvas mapCanvas,
  required final LinkOpener linkOpener,
  required final Connection connection,
  final Now now = DateTime.now,
  super.key,
}) extends StatefulWidget {
  @override
  State<UcuzParkApp> createState() => _UcuzParkAppState();
}

class _UcuzParkAppState extends State<UcuzParkApp> {
  // Kept, because a new one would start at the first page again.
  final _navigator = AppNavigator(
    builder: (context, navigator) => BlocBuilder<SettingsCubit, Settings>(
      builder: (context, settings) => MainScreen(
        navigator: navigator,
        address: navigator.address,
        settings: settings,
      ),
    ),
  );

  @override
  void dispose() {
    _navigator.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: widget.parkingRepository),
        RepositoryProvider.value(value: widget.placeRepository),
        RepositoryProvider.value(value: widget.locationService),
        RepositoryProvider.value(value: widget.mapCanvas),
        RepositoryProvider.value(value: widget.linkOpener),
        RepositoryProvider.value(value: widget.connection),
        RepositoryProvider.value(value: widget.now),
      ],
      child: BlocProvider(
        create: (_) =>
            SettingsCubit(widget.settingsRepository, widget.settings),
        child: BlocBuilder<SettingsCubit, Settings>(
          builder: (context, settings) => WidgetsApp.router(
            // Lets the phone close the app in the background and restore it
            // later.
            restorationScopeId: 'app',
            onGenerateTitle: (context) => context.l10n.appTitle,
            color: AppColors.light.accent,
            debugShowCheckedModeBanner: false,
            locale: switch (settings.language) {
              final language? => Locale(language),
              null => null,
            },
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            routerDelegate: _navigator,
            routeInformationParser: const AppAddressParser(),
            builder: (context, child) => AppTheme(
              colors: switch (settings.theme) {
                .light => AppColors.light,
                .dark => AppColors.dark,
                .phone =>
                  MediaQuery.platformBrightnessOf(context) == .dark
                      ? AppColors.dark
                      : AppColors.light,
              },
              child: ScrollConfiguration(
                behavior: const AppScrolling(),
                child: child!,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
