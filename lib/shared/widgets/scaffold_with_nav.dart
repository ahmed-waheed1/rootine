import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../icons/iconsax.dart';

class ScaffoldWithNav extends StatefulWidget {
  const ScaffoldWithNav({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  State<ScaffoldWithNav> createState() => _ScaffoldWithNavState();
}

class _ScaffoldWithNavState extends State<ScaffoldWithNav>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fadeCtrl;
  late final Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
      value: 1.0,
    );
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeIn);
  }

  @override
  void didUpdateWidget(ScaffoldWithNav old) {
    super.didUpdateWidget(old);
    if (old.navigationShell.currentIndex !=
        widget.navigationShell.currentIndex) {
      _fadeCtrl.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FadeTransition(
        opacity: _fadeAnim,
        child: widget.navigationShell,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: widget.navigationShell.currentIndex,
        onDestinationSelected: (index) => widget.navigationShell.goBranch(
          index,
          initialLocation: index == widget.navigationShell.currentIndex,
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
