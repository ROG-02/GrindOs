// lib/core/router/app_router.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/local/database_provider.dart';
import '../../features/onboarding/screens/welcome_screen.dart';
import '../../features/onboarding/screens/name_screen.dart';
import '../../features/onboarding/screens/how_it_works_screen.dart';
import '../../features/onboarding/screens/first_day_screen.dart';
import '../../features/workout/screens/workout_session_screen.dart';
import '../../features/progress/screens/progress_screen.dart';
import '../../features/settings/screens/settings_screen.dart';
import '../../screens/home/home_screen.dart';
import '../../screens/coach/coach_screen.dart';
import '../constants/constants.dart';
import 'shell_scaffold.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final userId = ref.watch(currentUserIdProvider);

  return GoRouter(
    initialLocation: '/onboarding/welcome',
    debugLogDiagnostics: true,
    routes: [
      // Onboarding routes
      GoRoute(
        path: '/onboarding/welcome',
        name: 'welcome',
        pageBuilder: (context, state) => _buildPage(
          const WelcomeScreen(),
          state,
        ),
      ),
      GoRoute(
        path: '/onboarding/name',
        name: 'name',
        pageBuilder: (context, state) => _buildPage(
          const NameScreen(),
          state,
        ),
      ),
      GoRoute(
        path: '/onboarding/how-it-works',
        name: 'howItWorks',
        pageBuilder: (context, state) => _buildPage(
          const HowItWorksScreen(),
          state,
        ),
      ),
      GoRoute(
        path: '/onboarding/first-day',
        name: 'firstDay',
        pageBuilder: (context, state) => _buildPage(
          const FirstDayScreen(),
          state,
        ),
      ),

      // Main app shell
      ShellRoute(
        builder: (context, state, child) => ShellScaffold(child: child),
        routes: [
          GoRoute(
            path: '/home',
            name: 'home',
            pageBuilder: (context, state) => _buildPage(
              const HomeScreen(),
              state,
            ),
          ),
          GoRoute(
            path: '/progress',
            name: 'progress',
            pageBuilder: (context, state) {
              return _buildPage(
                ProgressScreen(userId: userId),
                state,
              );
            },
          ),
          GoRoute(
            path: '/coach',
            name: 'coach',
            pageBuilder: (context, state) {
              return _buildPage(
                CoachScreen(userId: userId),
                state,
              );
            },
          ),
          GoRoute(
            path: '/settings',
            name: 'settings',
            pageBuilder: (context, state) => _buildPage(
              const SettingsScreen(),
              state,
            ),
          ),
        ],
      ),

      // Workout session (full screen, no bottom nav)
      GoRoute(
        path: '/home/workout/session',
        name: 'workoutSession',
        pageBuilder: (context, state) {
          return _buildPage(
            WorkoutSessionScreen(userId: userId),
            state,
          );
        },
      ),
      GoRoute(
        path: '/workout/session',
        name: 'workoutSessionLegacy',
        pageBuilder: (context, state) {
          return _buildPage(
            WorkoutSessionScreen(userId: userId),
            state,
          );
        },
      ),
    ],
  );
});

CustomTransitionPage _buildPage(Widget child, GoRouterState state) {
  return CustomTransitionPage(
    key: state.pageKey,
    child: child,
    transitionDuration: AppDurations.pageTransition,
    reverseTransitionDuration: AppDurations.pageTransition,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(
        opacity: CurveTween(curve: AppCurves.standard).animate(animation),
        child: child,
      );
    },
  );
}
