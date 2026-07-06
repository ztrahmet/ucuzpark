import 'package:go_router/go_router.dart';
import 'package:ucuzpark/presentation/destination/destination_page.dart';
import 'package:ucuzpark/presentation/search/search_page.dart';

abstract final class AppRoutes {
  static const search = '/';
  static const destination = '/destination';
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
    ],
  );
}
