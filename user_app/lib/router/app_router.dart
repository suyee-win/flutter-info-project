import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';
import '../screens/login_screen.dart';
import '../screens/home_screen.dart';
import '../screens/information_detail_screen.dart';

class AppRouter {
  static GoRouter createRouter(UserAuthProvider authProvider) {
    return GoRouter(
      initialLocation: '/login',
      redirect: (context, state) {
        if (authProvider.isLoading) return null;
        final isLoggedIn = authProvider.isAuthenticated;
        final isLoginPage = state.matchedLocation == '/login';

        if (!isLoggedIn && !isLoginPage) return '/login';
        if (isLoggedIn && isLoginPage) return '/home';
        return null;
      },
      refreshListenable: authProvider,
      routes: [
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/home',
          builder: (context, state) => const HomeScreen(),
        ),
        GoRoute(
          path: '/information/:id',
          builder: (context, state) => InformationDetailScreen(
            informationId: state.pathParameters['id']!,
          ),
        ),
      ],
    );
  }
}
