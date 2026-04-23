import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';
import '../screens/login_screen.dart';
import '../screens/dashboard_screen.dart';
import '../screens/user_management_screen.dart';
import '../screens/information_management_screen.dart';

class AppRouter {
  static GoRouter createRouter(AdminAuthProvider authProvider) {
    return GoRouter(
      initialLocation: '/login',
      redirect: (context, state) {
        if (authProvider.isLoading) return null;
        final isLoggedIn = authProvider.isAuthenticated && authProvider.isAdmin;
        final isLoginPage = state.matchedLocation == '/login';

        if (!isLoggedIn && !isLoginPage) return '/login';
        if (isLoggedIn && isLoginPage) return '/dashboard';
        return null;
      },
      refreshListenable: authProvider,
      routes: [
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginScreen(),
        ),
        ShellRoute(
          builder: (context, state, child) => AdminShell(child: child),
          routes: [
            GoRoute(
              path: '/dashboard',
              builder: (context, state) => const DashboardScreen(),
            ),
            GoRoute(
              path: '/users',
              builder: (context, state) => const UserManagementScreen(),
            ),
            GoRoute(
              path: '/informations',
              builder: (context, state) => const InformationManagementScreen(),
            ),
          ],
        ),
      ],
    );
  }
}

class AdminShell extends StatelessWidget {
  final Widget child;
  const AdminShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          NavigationDrawer(child: child),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class NavigationDrawer extends StatelessWidget {
  final Widget child;
  const NavigationDrawer({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    return SizedBox(
      width: 240,
      child: Drawer(
        elevation: 0,
        child: Column(
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
              ),
              child: const Center(
                child: Text(
                  'Admin Dashboard',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.dashboard),
              title: const Text('ダッシュボード'),
              selected: location == '/dashboard',
              onTap: () => context.go('/dashboard'),
            ),
            ListTile(
              leading: const Icon(Icons.people),
              title: const Text('ユーザー管理'),
              selected: location == '/users',
              onTap: () => context.go('/users'),
            ),
            ListTile(
              leading: const Icon(Icons.article),
              title: const Text('インフォメーション管理'),
              selected: location == '/informations',
              onTap: () => context.go('/informations'),
            ),
            const Spacer(),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('ログアウト'),
              onTap: () async {
                // authProvider.signOut() はProviderから呼ぶ
                context.go('/login');
              },
            ),
          ],
        ),
      ),
    );
  }
}
