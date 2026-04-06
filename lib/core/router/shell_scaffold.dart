import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:grindos/core/design_system.dart';

class ShellScaffold extends StatelessWidget {
  const ShellScaffold({
    super.key,
    required this.child,
  });

  final Widget child;

  static const _tabs = [
    (icon: Icons.home_rounded, label: 'Today', path: '/home'),
    (icon: Icons.bar_chart_rounded, label: 'Progress', path: '/progress'),
    (icon: Icons.smart_toy_rounded, label: 'Coach', path: '/coach'),
    (icon: Icons.settings_rounded, label: 'Settings', path: '/settings'),
  ];

  int _indexForLocation(String location) {
    for (var i = 0; i < _tabs.length; i++) {
      if (location.startsWith(_tabs[i].path)) {
        return i;
      }
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    final currentIndex = _indexForLocation(location);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: child,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(
            top: BorderSide(color: AppColors.elevated, width: 1),
          ),
        ),
        child: SafeArea(
          top: false,
          child: BottomNavigationBar(
            currentIndex: currentIndex,
            onTap: (index) => context.go(_tabs[index].path),
            type: BottomNavigationBarType.fixed,
            backgroundColor: AppColors.surface,
            selectedItemColor: AppColors.primary,
            unselectedItemColor: AppColors.textMuted,
            selectedLabelStyle: AppTextStyles.labelText,
            unselectedLabelStyle: AppTextStyles.labelText,
            items: _tabs
                .map(
                  (tab) => BottomNavigationBarItem(
                    icon: Icon(tab.icon),
                    label: tab.label,
                  ),
                )
                .toList(growable: false),
          ),
        ),
      ),
    );
  }
}
