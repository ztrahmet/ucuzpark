import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ucuzpark/presentation/navigation/app_address.dart';

/// Knows the [address] that the app shows, and changes it.
///
/// Flutter's [Router] asks it what to build, tells it about the back button,
/// and keeps the address while the app is closed.
class AppNavigator({
  required final Widget Function(BuildContext context, AppNavigator navigator)
  _builder,
}) extends RouterDelegate<AppAddress> with ChangeNotifier {
  AppAddress _address = const AppAddress();
  AppAddress get address => _address;

  void go(AppAddress address) {
    if (address == _address) return;
    _address = address;
    notifyListeners();
  }

  /// Leaves the visible page.
  void goBack() => popRoute().ignore();

  /// Also called for the back button of the phone, which closes the app if this
  /// returns false.
  @override
  Future<bool> popRoute() {
    final below = _address.below;
    if (below != null) go(below);
    return SynchronousFuture(below != null);
  }

  @override
  AppAddress get currentConfiguration => _address;

  @override
  Future<void> setNewRoutePath(AppAddress configuration) {
    _address = configuration;
    return SynchronousFuture(null);
  }

  @override
  Widget build(BuildContext context) => _builder(context, this);
}

class const AppAddressParser() extends RouteInformationParser<AppAddress> {
  @override
  Future<AppAddress> parseRouteInformation(RouteInformation routeInformation) {
    return SynchronousFuture(AppAddress.parse(routeInformation.uri));
  }

  @override
  RouteInformation restoreRouteInformation(AppAddress configuration) {
    return RouteInformation(uri: configuration.toUri());
  }
}
