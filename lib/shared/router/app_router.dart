import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/analytics/ui/analytics_screen.dart';
import '../../features/habits/ui/add_habit_screen.dart';
import '../../features/habits/ui/edit_habit_screen.dart';
import '../../features/habits/ui/habits_screen.dart';
import '../../features/settings/ui/settings_screen.dart';
import '../../features/tracking/ui/today_screen.dart';
import '../widgets/scaffold_with_nav.dart';

// Gives addHabit / editHabit a navigator above the shell so the bottom
// nav is hidden while those screens are open.
final _rootNavKey = GlobalKey<NavigatorState>();

final appRouter = GoRouter(
  navigatorKey: _rootNavKey,
  initialLocation: '/',
  routes: [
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
      builder: (context, state) => const AddHabitScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavKey,
      path: '/habits/:id',
      name: 'editHabit',
      builder: (context, state) => EditHabitScreen(
        habitId: state.pathParameters['id']!,
      ),
    ),
  ],
);
