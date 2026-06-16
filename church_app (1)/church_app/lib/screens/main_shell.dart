// lib/screens/main_shell.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../core/enums.dart';
import '../providers/auth_provider.dart';
import '../router/app_router.dart';

class MainShell extends StatelessWidget {
  final Widget child;

  const MainShell({super.key, required this.child});

  static const _allTabs = [
    _TabItem(route: AppRoutes.home,     icon: Icons.home_outlined,      activeIcon: Icons.home,      label: 'Home'),
    _TabItem(route: AppRoutes.members,  icon: Icons.people_outline,     activeIcon: Icons.people,    label: 'Membros'),
    _TabItem(route: AppRoutes.maps,     icon: Icons.map_outlined,       activeIcon: Icons.map,       label: 'Mapa'),
    _TabItem(route: AppRoutes.calendar, icon: Icons.event_outlined,     activeIcon: Icons.event,     label: 'Agenda'),
    _TabItem(route: AppRoutes.bible,    icon: Icons.menu_book_outlined, activeIcon: Icons.menu_book, label: 'Bíblia'),
    _TabItem(route: AppRoutes.profile,  icon: Icons.person_outline,     activeIcon: Icons.person,    label: 'Perfil'),
  ];

  // Membros só aparece para líder e admin
  List<_TabItem> _visibleTabs(UserRole role) {
    if (role == UserRole.member) {
      return _allTabs.where((t) => t.route != AppRoutes.members).toList();
    }
    return _allTabs;
  }

  int _currentIndex(BuildContext context, List<_TabItem> tabs) {
    final location = GoRouterState.of(context).uri.toString();
    final idx = tabs.indexWhere((t) => location.startsWith(t.route));
    return idx < 0 ? 0 : idx;
  }

  @override
  Widget build(BuildContext context) {
    final role = context.watch<AuthProvider>().userRole;
    final tabs = _visibleTabs(role);
    final currentIndex = _currentIndex(context, tabs);

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (i) => context.go(tabs[i].route),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: tabs
            .map((t) => NavigationDestination(
                  icon: Icon(t.icon),
                  selectedIcon: Icon(t.activeIcon),
                  label: t.label,
                ))
            .toList(),
      ),
    );
  }
}

class _TabItem {
  final String route;
  final IconData icon;
  final IconData activeIcon;
  final String label;

  const _TabItem({
    required this.route,
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}
