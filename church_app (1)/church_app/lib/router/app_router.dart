// lib/router/app_router.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';
import '../screens/splash/splash_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/members/members_screen.dart';
import '../screens/maps/maps_screen.dart';
import '../screens/calendar/calendar_screen.dart';
import '../screens/bible/bible_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/notifications/notifications_screen.dart';
import '../screens/pix/pix_screen.dart';
import '../screens/main_shell.dart';

abstract class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String members = '/members';
  static const String maps = '/maps';
  static const String calendar = '/calendar';
  static const String bible = '/bible';
  static const String profile = '/profile';
  static const String notifications = '/notifications';
  static const String pix = '/pix';
}

class AppRouter {
  static GoRouter createRouter(AuthProvider authProvider) {
    return GoRouter(
      initialLocation: AppRoutes.splash,
      debugLogDiagnostics: false,
      refreshListenable: authProvider,
      redirect: (BuildContext context, GoRouterState state) {
        final status = authProvider.status;
        final location = state.uri.toString();

        // Splash sempre passa
        if (location == AppRoutes.splash) return null;

        // Rotas públicas
        final publicRoutes = [AppRoutes.login, AppRoutes.register];
        final isPublic = publicRoutes.contains(location);

        // Carregando — não redireciona
        if (status == AuthStatus.initial || status == AuthStatus.loading) {
          return null;
        }

        // Não autenticado → login
        if (status == AuthStatus.unauthenticated && !isPublic) {
          return AppRoutes.login;
        }

        // Autenticado → não ficar em rotas públicas
        if (status == AuthStatus.authenticated && isPublic) {
          return AppRoutes.home;
        }

        return null;
      },
      routes: [
        // ── Splash ──────────────────────────────────────────────────────
        GoRoute(
          path: AppRoutes.splash,
          builder: (context, state) => const SplashScreen(),
        ),

        // ── Autenticação ────────────────────────────────────────────────
        GoRoute(
          path: AppRoutes.login,
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: AppRoutes.register,
          builder: (context, state) => const RegisterScreen(),
        ),

        // ── App principal com bottom nav (shell route) ──────────────────
        ShellRoute(
          builder: (context, state, child) => MainShell(child: child),
          routes: [
            GoRoute(
              path: AppRoutes.home,
              builder: (context, state) => const HomeScreen(),
            ),
            GoRoute(
              path: AppRoutes.members,
              builder: (context, state) => const MembersScreen(),
            ),
            GoRoute(
              path: AppRoutes.maps,
              builder: (context, state) => const MapsScreen(),
            ),
            GoRoute(
              path: AppRoutes.calendar,
              builder: (context, state) => const CalendarScreen(),
            ),
            GoRoute(
              path: AppRoutes.bible,
              builder: (context, state) => const BibleScreen(),
            ),
            GoRoute(
              path: AppRoutes.profile,
              builder: (context, state) => const ProfileScreen(),
            ),
          ],
        ),

        // ── Rotas modais (sem bottom nav) ───────────────────────────────
        GoRoute(
          path: AppRoutes.notifications,
          builder: (context, state) => const NotificationsScreen(),
        ),
        GoRoute(
          path: AppRoutes.pix,
          builder: (context, state) => const PixScreen(),
        ),
      ],
      errorBuilder: (context, state) => Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text('Página não encontrada',
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(state.uri.toString(),
                  style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => context.go(AppRoutes.home),
                child: const Text('Voltar ao início'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
