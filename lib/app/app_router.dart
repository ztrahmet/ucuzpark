import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:ucuzpark/presentation/about/about_page.dart';
import 'package:ucuzpark/presentation/app_routes.dart';
import 'package:ucuzpark/presentation/car_park/car_park_page.dart';
import 'package:ucuzpark/presentation/destination/destination_map_page.dart';
import 'package:ucuzpark/presentation/destination/destination_page.dart';
import 'package:ucuzpark/presentation/results/results_page.dart';
import 'package:ucuzpark/presentation/search/search_page.dart';

GoRouter createAppRouter() {
  return GoRouter(
    restorationScopeId: 'pages',
    // For example, an app update removed a page that Android restores.
    onException: (context, state, router) => router.go(AppRoutes.search),
    // The paths are those of AppRoutes, one level at a time.
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => SearchPage(choices: state.choices),
        routes: [
          GoRoute(
            path: 'about',
            builder: (context, state) => const AboutPage(),
          ),
          GoRoute(
            path: 'destination',
            builder: (context, state) {
              return DestinationPage(choices: state.choices);
            },
            routes: [
              GoRoute(
                path: 'map',
                builder: (context, state) {
                  return DestinationMapPage(choices: state.choices);
                },
              ),
            ],
          ),
          GoRoute(
            path: 'results',
            redirect: _requireDestination,
            builder: (context, state) {
              return ResultsPage(search: state.choices.search!);
            },
            routes: [
              GoRoute(
                // At most 9 digits, so that the id is always a valid int.
                path: r':id(\d{1,9})',
                builder: (context, state) {
                  return CarParkPage(
                    carParkId: int.parse(state.pathParameters['id']!),
                    search: state.choices.search!,
                  );
                },
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

/// Starts at the search page if an address has no valid destination.
String? _requireDestination(BuildContext context, GoRouterState state) {
  final choices = state.choices;
  if (choices.destination != null) return null;
  return choices.addressOf(AppRoutes.search).toString();
}

extension on GoRouterState {
  SearchChoices get choices => SearchChoices.fromAddress(uri);
}
