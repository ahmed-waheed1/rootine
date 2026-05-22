import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../features/analytics/ui/analytics_screen.dart';
import '../../features/habits/ui/add_habit_screen.dart';
import '../../features/habits/ui/edit_habit_screen.dart';
import '../../features/habits/ui/habits_screen.dart';
import '../../features/onboarding/ui/onboarding_screen.dart';
import '../../features/settings/ui/settings_screen.dart';
import '../../features/tracking/ui/today_screen.dart';
import '../widgets/scaffold_with_nav.dart';

final _rootNavKey = GlobalKey<NavigatorState>();

Widget _slideUpFade(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) {
  return SlideTransition(
    position: Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
    child: FadeTransition(opacity: animation, child: child),
  );
}

final appRouter = GoRouter(
  navigatorKey: _rootNavKey,
  initialLocation: '/',
  redirect: (context, state) {
    final done =
        Hive.box('settings').get('onboarding_done') as bool? ?? false;
    if (!done && state.matchedLocation != '/onboarding') return '/onboarding';
    if (done && state.matchedLocation == '/onboarding') return '/';
    return null;
  },
  routes: [
    // ── Full-screen: onboarding (above shell, no bottom nav) ─────────────
    GoRoute(
      parentNavigatorKey: _rootNavKey,
      path: '/onboarding',
      name: 'onboarding',
      builder: (context, state) => const OnboardingScreen(),
    ),

    // ── Shell: 4 persistent bottom-nav tabs ──────────────────────────────
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          ScaffoldWithNav(navigationShell: navigationShell),
      branches: [
        // Tab 0 — Today
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/',
              name: 'today',
              builder: (context, state) => const TodayScreen(),
            ),
          ],
        ),

        // Tab 1 — Habits
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/habits',
              name: 'habits',
              builder: (context, state) => const HabitsScreen(),
            ),
          ],
        ),

        // Tab 2 — Analytics
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/analytics',
              name: 'analytics',
              builder: (context, state) => const AnalyticsScreen(),
            ),
          ],
        ),

        // Tab 3 — Settings
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/settings',
              name: 'settings',
              builder: (context, state) => const SettingsScreen(),
            ),
          ],
        ),
      ],
    ),

    // ── Full-screen routes (above shell, no bottom nav) ──────────────────
    GoRoute(
      parentNavigatorKey: _rootNavKey,
      path: '/habits/add',
      name: 'addHabit',
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const AddHabitScreen(),
        transitionsBuilder: _slideUpFade,
      ),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavKey,
      path: '/habits/:id',
      name: 'editHabit',
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: EditHabitScreen(habitId: state.pathParameters['id']!),
        transitionsBuilder: _slideUpFade,
      ),
    ),
  ],
);
