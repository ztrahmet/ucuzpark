import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ucuzpark/data/phone/link_opener.dart';
import 'package:ucuzpark/data/phone/location_service.dart';
import 'package:ucuzpark/data/repositories/connection.dart';
import 'package:ucuzpark/data/repositories/place_repository.dart';
import 'package:ucuzpark/domain/istanbul.dart';
import 'package:ucuzpark/domain/models/car_park.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/domain/models/settings.dart';
import 'package:ucuzpark/domain/models/visit.dart';
import 'package:ucuzpark/l10n/l10n.dart';
import 'package:ucuzpark/presentation/about/about_page.dart';
import 'package:ucuzpark/presentation/about/licences_page.dart';
import 'package:ucuzpark/presentation/car_park/car_park_cubit.dart';
import 'package:ucuzpark/presentation/car_park/car_park_page.dart';
import 'package:ucuzpark/presentation/design/app_theme.dart';
import 'package:ucuzpark/presentation/home/current_location_cubit.dart';
import 'package:ucuzpark/presentation/home/home_page.dart';
import 'package:ucuzpark/presentation/main/connection_bar.dart';
import 'package:ucuzpark/presentation/main/home_gesture_area.dart';
import 'package:ucuzpark/presentation/main/map_content.dart';
import 'package:ucuzpark/presentation/main/map_credit.dart';
import 'package:ucuzpark/presentation/main/open_data.dart';
import 'package:ucuzpark/presentation/main/return_listener.dart';
import 'package:ucuzpark/presentation/main/short_message.dart';
import 'package:ucuzpark/presentation/main/top_bar.dart';
import 'package:ucuzpark/presentation/map/parking_map.dart';
import 'package:ucuzpark/presentation/navigation/app_address.dart';
import 'package:ucuzpark/presentation/navigation/app_navigator.dart';
import 'package:ucuzpark/presentation/now.dart';
import 'package:ucuzpark/presentation/results/results_cubit.dart';
import 'package:ucuzpark/presentation/results/results_page.dart';
import 'package:ucuzpark/presentation/search/search_page.dart';
import 'package:ucuzpark/presentation/settings/language_page.dart';
import 'package:ucuzpark/presentation/settings/settings_cubit.dart';
import 'package:ucuzpark/presentation/settings/settings_page.dart';
import 'package:ucuzpark/presentation/sheet/sheet.dart';
import 'package:ucuzpark/presentation/sheet/sheet_controller.dart';
import 'package:ucuzpark/presentation/sheet/sheet_page.dart';
import 'package:ucuzpark/presentation/sheet/sheet_room.dart';

/// The only screen of the app: a map, and the sheet with the open pages.
class const MainScreen({
  required final AppNavigator navigator,
  required final AppAddress address,
  required final Settings settings,
  super.key,
}) extends StatefulWidget {
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen>
    with SingleTickerProviderStateMixin {
  late final Connection _connection = context.read();
  late final LocationService _location = context.read();
  late final PlaceRepository _places = context.read();

  late final OpenData _data = OpenData(
    context.read(),
    _connection,
    now: context.read(),
  );
  late final _locating = CurrentLocationCubit(_location);
  late final _sheet = SheetController(vsync: this);
  final _messages = ShortMessages();

  late final StreamSubscription<List<Place>> _watchingRecent;
  late final Timer _everyMinute;

  /// The places that were chosen before, the latest first.
  List<Place> _recent = const [];

  /// Where the phone was last seen.
  CurrentLocation? _phone;

  AppAddress get _address => widget.address;

  @override
  void initState() {
    super.initState();
    // Free spaces get old, "now" moves on, and so may the phone.
    _everyMinute = Timer.periodic(const Duration(minutes: 1), (_) {
      if (WidgetsBinding.instance.lifecycleState != .resumed) return;
      _askAgain();
      _followPhone().ignore();
    });
    _connection.isOnline.addListener(_onConnection);
    _watchingRecent = _places.watchRecent().listen(
      (places) => setState(() => _recent = places),
    );
    _data
      ..city.load().ignore()
      ..open(_address, widget.settings);
    _followPhone().ignore();
  }

  @override
  void didUpdateWidget(MainScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final old = oldWidget.address;
    if (old != _address || oldWidget.settings != widget.settings) {
      _data.open(_address, widget.settings);
    }
    // The phone does not have to be found for a page that the user has left.
    if (!listEquals(old.pages, _address.pages) ||
        old.destination != _address.destination) {
      _locating.cancel();
      if (_oldNearMe != null) _followPhone().ignore();
    }
  }

  @override
  void dispose() {
    _everyMinute.cancel();
    _connection.isOnline.removeListener(_onConnection);
    _watchingRecent.cancel().ignore();
    _data.close();
    _locating.close().ignore();
    _messages.dispose();
    _sheet.dispose();
    super.dispose();
  }

  /// Nobody should have to wait or tap when the connection is back.
  void _onConnection() {
    if (_connection.isOnline.value) _askAgain();
  }

  void _askAgain() {
    _data.askAgain();
    // The times on the page follow the clock.
    setState(() {});
  }

  void _onReturn() {
    _askAgain();
    _data.carPark?.load().ignore();
    _followPhone().ignore();
  }

  /// The place that the results are about, if the phone was there a while ago.
  CurrentLocation? get _oldNearMe => switch (_address) {
    AppAddress(page: .results, destination: final CurrentLocation place)
        when place.needsRenewal(now: context.now) =>
      place,
    _ => null,
  };

  /// Looks where the phone is now, for the map and for results near it. This
  /// runs by itself, so it never asks the user for anything.
  Future<void> _followPhone() async {
    final phone = await _location.findIfAllowed();
    if (!mounted || phone == null) return;
    setState(() => _phone = phone);
    if (_oldNearMe case final place?) {
      widget.navigator.go(_address.goTo(place.renewed(phone)));
    }
  }

  void _go(AppAddress address) {
    _messages.hide();
    widget.navigator.go(address);
  }

  void _choose(Place place) {
    _places.remember(place).ignore();
    _go(_address.goTo(place));
  }

  void _onLocating(BuildContext context, CurrentLocationState state) {
    final l10n = context.l10n;
    switch (state) {
      case CurrentLocationFound(:final location):
        setState(() => _phone = location);
        _go(_address.goTo(location));
        if (location.isApproximate) {
          _messages.show(
            l10n.locationApproximate,
            action: l10n.locationSettings,
            onTap: _location.openAppSettings,
          );
        }
      case CurrentLocationFailed(:final problem):
        final (text, openSettings) = switch (problem) {
          .turnedOff => (
            l10n.locationTurnedOff,
            _location.openLocationSettings,
          ),
          .denied => (l10n.locationDenied, null),
          .deniedForever => (l10n.locationDenied, _location.openAppSettings),
          .notFound => (l10n.locationNotFound, null),
          .outsideIstanbul => (l10n.locationOutsideIstanbul, null),
        };
        _messages.show(
          text,
          action: openSettings == null ? null : l10n.locationSettings,
          onTap: openSettings,
        );
      case CurrentLocationIdle() || CurrentLocationLoading():
        break;
    }
  }

  Future<void> _openLink(Uri link) async {
    final failed = context.l10n.linkNotOpened;
    final isOpen = await context.read<LinkOpener>().open(link);
    if (!isOpen && mounted) _messages.show(failed);
  }

  Future<void> _openDirections(CarPark carPark) async {
    final failed = context.l10n.carParkNoMapsApp;
    final isOpen = await context.read<LinkOpener>().openDirections(
      carPark.location,
      name: carPark.name,
    );
    if (!isOpen && mounted) _messages.show(failed);
  }

  @override
  Widget build(BuildContext context) {
    final mapColors = switch (widget.settings.mapTheme) {
      .app => context.colors,
      .light => AppColors.light,
      .dark => AppColors.dark,
    };

    return AnnotatedRegion(
      // The status bar is over the map, and the navigation bar over the sheet.
      value: SystemUiOverlayStyle(
        statusBarColor: const Color(0x00000000),
        statusBarBrightness: mapColors.brightness,
        statusBarIconBrightness: mapColors.opposite,
        systemNavigationBarColor: const Color(0x00000000),
        systemNavigationBarIconBrightness: context.colors.opposite,
      ),
      child: ReturnListener(
        onReturn: _onReturn,
        child: BlocListener<CurrentLocationCubit, CurrentLocationState>(
          bloc: _locating,
          listener: _onLocating,
          child: _buildBelowBar(
            Stack(
              children: [
                AppTheme(
                  colors: mapColors,
                  child: Builder(builder: _buildMap),
                ),
                Sheet(
                  controller: _sheet,
                  onPulledDown: () => _go(_address.base),
                  pages: [
                    for (final page in _address.pages)
                      SheetPage(
                        key: _keyOf(page),
                        isMenu: page.isMenu,
                        child: _buildPage(page),
                      ),
                  ],
                ),
                ShortMessageView(_messages),
                const HomeGestureArea(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  ValueKey<String> _keyOf(AppPage page) => ValueKey(
    page == .carPark ? '${page.name} ${_address.carParkId}' : page.name,
  );

  Widget _buildBelowBar(Widget child) {
    return ValueListenableBuilder(
      valueListenable: _connection.isOnline,
      builder: (context, isOnline, _) => OpenDataBuilder(
        data: _data,
        builder: (context) {
          final (error, dataFrom) = _data.problem;
          return ConnectionBar(
            isOnline: isOnline,
            error: error,
            dataFrom: dataFrom,
            onRetry: _data.retry,
            child: child,
          );
        },
      ),
    );
  }

  /// The map and what lies on it.
  Widget _buildMap(BuildContext context) {
    // Without the connection bar, or the map would move whenever that appears.
    final top = MediaQuery.viewPaddingOf(this.context).top + TopBar.height;

    return Stack(
      children: [
        OpenDataBuilder(
          data: _data,
          builder: (context) => ValueListenableBuilder(
            valueListenable: _sheet.covered,
            builder: (context, covered, _) => ParkingMap(
              canvas: context.read(),
              covered: covered.copyWith(top: top),
              content: mapContentOf(_address, _data, phone: _phone?.location),
              onCarPark: (id) {
                if (id != _address.carParkId) _go(_address.openCarPark(id));
              },
              onPlace: _onPlace,
              onDestinationMoved: (point) {
                if (Istanbul.contains(point)) {
                  _go(_address.goTo(MapPoint(point)));
                }
              },
              onRadiusChanged: (radius) {
                _go(_address.change(radiusInMeters: radius));
              },
            ),
          ),
        ),
        MapCredit(sheet: _sheet, onTap: () => _openLink(AboutPage.mapLicence)),
        Padding(
          padding: .only(left: SheetRoom.of(context).covered(0).left),
          child: TopBar(
            isStart: _address.basePage == .home,
            destination: _address.destination,
            onBack: widget.navigator.goBack,
            onSearch: () => _go(_address.open(.search)),
            onSettings: () => _go(_address.open(.settings)),
          ),
        ),
      ],
    );
  }

  void _onPlace(GeoPoint point) {
    switch (_address.basePage) {
      // The edge of the map shows a bit of what is outside.
      case AppPage.home when Istanbul.contains(point):
        _go(_address.goTo(MapPoint(point)));
      case .carPark:
        widget.navigator.goBack();
      case _:
        break;
    }
  }

  Widget _buildPage(AppPage page) {
    final goBack = widget.navigator.goBack;
    // Kept for a page that is closing, when the address is already another one.
    final search = _address.search(widget.settings);

    return switch (page) {
      .home => BlocBuilder<CurrentLocationCubit, CurrentLocationState>(
        bloc: _locating,
        builder: (context, state) => HomePage(
          recent: _recent,
          isLocating: state is CurrentLocationLoading,
          onSearch: () => _go(_address.open(.search)),
          onNearMe: _locating.find,
          onChosen: _choose,
        ),
      ),
      .results => BlocBuilder<ResultsCubit, ResultsState>(
        bloc: _data.results,
        builder: (context, state) => ResultsPage(
          search: search!,
          state: state,
          onVisitChanged: (visit) => _go(_address.change(visit: visit)),
          onOrderChanged: (order) => _go(_address.change(order: order)),
          onChosen: (id) => _go(_address.openCarPark(id)),
          onRetry: _data.retry,
        ),
      ),
      .carPark => BlocBuilder<CarParkCubit, CarParkState>(
        bloc: _data.carPark,
        builder: (context, state) => CarParkPage(
          state: state,
          visit: _address.visit(widget.settings),
          onStayChanged: (stay) => _go(
            _address.change(
              visit: Visit(stay: stay, arrival: _address.arrival),
            ),
          ),
          onDirections: _openDirections,
          onLink: _openLink,
          onRetry: _data.retry,
        ),
      ),
      .search => BlocBuilder<CurrentLocationCubit, CurrentLocationState>(
        bloc: _locating,
        builder: (context, state) => SearchPage(
          recent: _recent,
          onForget: (place) => _places.forget(place).ignore(),
          isLocating: state is CurrentLocationLoading,
          onNearMe: _locating.find,
          onTapMap: () {
            _go(_address.start);
            _messages.show(context.l10n.destinationTapMapHint);
          },
          onChosen: _choose,
          onLeave: goBack,
        ),
      ),
      .settings => SettingsPage(
        settings: widget.settings,
        onChanged: (settings) {
          context.read<SettingsCubit>().change(settings).ignore();
        },
        onLanguage: () => _go(_address.open(.language)),
        onAbout: () => _go(_address.open(.about)),
        onLeave: goBack,
      ),
      .language => LanguagePage(
        language: widget.settings.language,
        onChanged: (language) {
          final settings = widget.settings.copyWith(language: () => language);
          context.read<SettingsCubit>().change(settings).ignore();
        },
        onLeave: goBack,
      ),
      .about => AboutPage(
        onLink: _openLink,
        onLicences: () => _go(_address.open(.licences)),
        onLeave: goBack,
      ),
      .licences => LicencesPage(onLeave: goBack),
    };
  }
}
