import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:ucuzpark/app/app_routes.dart';
import 'package:ucuzpark/presentation/about/about_page.dart';
import 'package:ucuzpark/presentation/car_park/car_park_page.dart';
import 'package:ucuzpark/presentation/destination/destination_map_page.dart';
import 'package:ucuzpark/presentation/destination/destination_page.dart';
import 'package:ucuzpark/presentation/results/results_page.dart';
import 'package:ucuzpark/presentation/search/search_page.dart';

/// Starts at the search page if an address has no valid search.
String? _requireSearch(BuildContext context, GoRouterState state) {
  return AppRoutes.readSearch(state.uri) == null ? AppRoutes.search : null;
}

GoRouter createAppRouter() {
  return GoRouter(
    restorationScopeId: 'pages',
    // For example, an app update removed a page that Android restores.
    onException: (context, state, router) => router.go(AppRoutes.search),
    routes: [
      GoRoute(
        path: AppRoutes.search,
        builder: (context, state) {
          return SearchPage(destination: AppRoutes.readDestination(state.uri));
        },
      ),
      GoRoute(
        path: AppRoutes.about,
        builder: (context, state) => const AboutPage(),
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
        redirect: _requireSearch,
        builder: (context, state) {
          return ResultsPage(search: AppRoutes.readSearch(state.uri)!);
        },
      ),
      GoRoute(
        path: AppRoutes.carPark,
        redirect: _requireSearch,
        builder: (context, state) {
          return CarParkPage(
            carParkId: int.parse(state.pathParameters[AppRoutes.carParkId]!),
            search: AppRoutes.readSearch(state.uri)!,
          );
        },
      ),
    ],
  );
}
