import 'package:go_router/go_router.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';
import 'package:ucuzpark/presentation/destination/destination_map_page.dart';
import 'package:ucuzpark/presentation/destination/destination_page.dart';
import 'package:ucuzpark/presentation/results/results_page.dart';
import 'package:ucuzpark/presentation/search/search_page.dart';

abstract final class AppRoutes {
  static const search = '/';
  static const destination = '/destination';
  static const destinationMap = '/destination/map';

  /// Needs a [ParkingSearch] as `extra`.
  static const results = '/results';
}

GoRouter createAppRouter() {
  return GoRouter(
    routes: [
      GoRoute(
        path: AppRoutes.search,
        builder: (context, state) => const SearchPage(),
      ),
      GoRoute(
        path: AppRoutes.destination,
        builder: (context, state) => const DestinationPage(),
      ),
      GoRoute(
        path: AppRoutes.destinationMap,
        builder: (context, state) => const DestinationMapPage(),
      ),
      GoRoute(
        path: AppRoutes.results,
        redirect: (context, state) {
          return state.extra is ParkingSearch ? null : AppRoutes.search;
        },
        builder: (context, state) {
          return ResultsPage(search: state.extra! as ParkingSearch);
        },
      ),
    ],
  );
}
