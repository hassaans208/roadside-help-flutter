import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/auth/login_screen.dart';
import '../features/directory/directory_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/shell/app_shell.dart';
import '../features/splash/splash_screen.dart';
import 'providers/providers.dart';

final _splashMinDurationProvider = FutureProvider<void>((ref) => Future.delayed(const Duration(milliseconds: 500)));

class _RouterRefresh extends ChangeNotifier {
  _RouterRefresh(Ref ref) {
    ref.listen(authControllerProvider, (prev, next) {
      if (prev?.value?.id != next.value?.id || (prev?.isLoading ?? true) != next.isLoading) {
        notifyListeners();
      }
    });
    ref.listen(_splashMinDurationProvider, (prev, next) => notifyListeners());
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _RouterRefresh(ref);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authControllerProvider);
      final splashElapsed = ref.read(_splashMinDurationProvider).hasValue;
      final splashing = state.matchedLocation == '/splash';
      final loggingIn = state.matchedLocation == '/login';

      final ready = !auth.isLoading && splashElapsed;
      if (!ready) return splashing ? null : '/splash';

      final loggedIn = auth.value != null;
      if (splashing) return loggedIn ? '/directory' : '/login';
      if (!loggedIn && !loggingIn) return '/login';
      if (loggedIn && loggingIn) return '/directory';
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (c, s) => const SplashScreen()),
      GoRoute(path: '/login', builder: (c, s) => const LoginScreen()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(routes: [GoRoute(path: '/directory', builder: (c, s) => const DirectoryScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/profile', builder: (c, s) => const ProfileScreen())]),
        ],
      ),
    ],
  );
});
