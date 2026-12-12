import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'data/account.dart';
import 'data/version.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/reset_password_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/more_screen.dart';
import 'screens/section_screens.dart';
import 'screens/setup_screen.dart';
import 'screens/shell.dart';
import 'screens/showcase_screen.dart';
import 'screens/status_screens.dart';

class _RouterRefresh extends ChangeNotifier {
  void notify() => notifyListeners();
}

final _rootKey = GlobalKey<NavigatorState>();

const _statusRoutes = ['/loading', '/failed', '/update'];

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _RouterRefresh();
  ref.listen(accountProvider, (_, _) => refresh.notify());
  ref.listen(versionSupportedProvider, (_, _) => refresh.notify());
  ref.onDispose(refresh.dispose);

  final router = GoRouter(
    navigatorKey: _rootKey,
    initialLocation: '/home',
    refreshListenable: refresh,
    // The same transitions as account.global.ts of the web cabinet, plus the version check.
    redirect: (context, state) {
      final version = ref.read(versionSupportedProvider);
      final account = ref.read(accountProvider);
      final path = state.matchedLocation;
      if (version.value == false) {
        return path == '/update' ? null : '/update';
      }
      if (version.isLoading || (account.isLoading && !account.hasValue)) {
        return path == '/loading' ? null : '/loading';
      }
      if (account.hasError && !account.hasValue) {
        return path == '/failed' ? null : '/failed';
      }
      final current = account.value;
      final isGuestRoute = path.startsWith('/auth');
      if (current == null) {
        return isGuestRoute ? null : '/auth/login';
      }
      if (current.company == null) {
        return path == '/setup' ? null : '/setup';
      }
      if (isGuestRoute || path == '/setup' || _statusRoutes.contains(path)) {
        return '/home';
      }
      if (path == '/more/members' && !current.isOwner) {
        return '/home';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/loading', pageBuilder: (context, state) => const NoTransitionPage(child: LoadingScreen())),
      GoRoute(path: '/failed', pageBuilder: (context, state) => const NoTransitionPage(child: AccountFailedScreen())),
      GoRoute(path: '/update', pageBuilder: (context, state) => const NoTransitionPage(child: UpdateScreen())),
      GoRoute(path: '/auth/login', pageBuilder: (context, state) => const NoTransitionPage(child: LoginScreen())),
      GoRoute(path: '/auth/signup', pageBuilder: (context, state) => const NoTransitionPage(child: SignupScreen())),
      GoRoute(path: '/auth/reset-password', pageBuilder: (context, state) => const NoTransitionPage(child: ResetPasswordScreen())),
      GoRoute(path: '/setup', pageBuilder: (context, state) => const NoTransitionPage(child: SetupScreen())),
      if (kDebugMode) GoRoute(path: '/showcase', parentNavigatorKey: _rootKey, builder: (context, state) => const ShowcaseScreen()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(routes: [GoRoute(path: '/home', builder: (context, state) => const HomeScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/work', builder: (context, state) => const WorkScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/expenses', builder: (context, state) => const ExpensesScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/money', builder: (context, state) => const MoneyScreen())]),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/more',
                builder: (context, state) => const MoreScreen(),
                routes: [
                  GoRoute(path: ':section', builder: (context, state) => MoreSectionScreen(section: state.pathParameters['section']!)),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
  router.routerDelegate.addListener(() => ref.read(accountProvider.notifier).refreshIfStale());
  ref.onDispose(router.dispose);
  return router;
});
