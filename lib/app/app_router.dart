import 'package:go_router/go_router.dart';
import 'package:ucuzpark/presentation/search/search_page.dart';

abstract final class AppRoutes {
  static const search = '/';
}

GoRouter createAppRouter() {
  return GoRouter(
    routes: [
      GoRoute(
        path: AppRoutes.search,
        builder: (context, state) => const SearchPage(),
      ),
    ],
  );
}
