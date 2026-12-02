import 'package:go_router/go_router.dart';
import 'package:myanime_1/pages/fav_page.dart';
import 'package:myanime_1/pages/home_page.dart';
import 'package:myanime_1/pages/login_page.dart';
import 'package:myanime_1/services/auth_service.dart';

final router = GoRouter(
  initialLocation: '/home',
  // Re-run redirect whenever the user logs in or out.
  refreshListenable: AuthService.instance,
  redirect: (context, state) {
    final loggedIn = AuthService.instance.isLoggedIn;
    final onLogin = state.matchedLocation == '/login';
    if (!loggedIn) return onLogin ? null : '/login';
    if (onLogin) return '/home';
    return null;
  },
  routes: [
    GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
    GoRoute(path: '/home', builder: (context, state) => const HomePage()),
    GoRoute(path: '/fav', builder: (context, state) => const FavPage()),
  ],
);
