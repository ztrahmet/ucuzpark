import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ucuzpark/app/app_router.dart';
import 'package:ucuzpark/app/app_theme.dart';
import 'package:ucuzpark/data/links/link_opener.dart';
import 'package:ucuzpark/data/location/location_service.dart';
import 'package:ucuzpark/data/map/map_tiles.dart';
import 'package:ucuzpark/data/repositories/parking_repository.dart';
import 'package:ucuzpark/data/repositories/place_repository.dart';
import 'package:ucuzpark/l10n/l10n.dart';

class UcuzParkApp extends StatefulWidget {
  const UcuzParkApp({
    required this.parkingRepository,
    required this.placeRepository,
    required this.locationService,
    required this.mapTiles,
    required this.linkOpener,
    super.key,
  });

  final ParkingRepository parkingRepository;
  final PlaceRepository placeRepository;
  final LocationService locationService;
  final MapTiles mapTiles;
  final LinkOpener linkOpener;

  @override
  State<UcuzParkApp> createState() => _UcuzParkAppState();
}

class _UcuzParkAppState extends State<UcuzParkApp> {
  // Kept in the state, because a router created in build() would send the user
  // back to the first screen on every rebuild.
  final GoRouter _router = createAppRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: widget.parkingRepository),
        RepositoryProvider.value(value: widget.placeRepository),
        RepositoryProvider.value(value: widget.locationService),
        RepositoryProvider.value(value: widget.mapTiles),
        RepositoryProvider.value(value: widget.linkOpener),
      ],
      child: MaterialApp.router(
        // Lets the phone close the app in the background and restore it later.
        restorationScopeId: 'app',
        onGenerateTitle: (context) => context.l10n.appTitle,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: _router,
      ),
    );
  }
}
