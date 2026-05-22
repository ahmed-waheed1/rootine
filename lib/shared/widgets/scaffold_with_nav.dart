import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../icons/iconsax.dart';

class ScaffoldWithNav extends StatelessWidget {
  const ScaffoldWithNav({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
        destinations: const [
          NavigationDestination(
            icon: Icon(Iconsax.home),
            selectedIcon: Icon(IconsaxBold.home),
            label: 'Today',
          ),
          NavigationDestination(
            icon: Icon(Iconsax.task_square),
            selectedIcon: Icon(IconsaxBold.task_square),
            label: 'Habits',
          ),
          NavigationDestination(
            icon: Icon(Iconsax.chart_2),
            selectedIcon: Icon(IconsaxBold.chart_2),
            label: 'Analytics',
          ),
          NavigationDestination(
            icon: Icon(Iconsax.setting_2),
            selectedIcon: Icon(IconsaxBold.setting_2),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
