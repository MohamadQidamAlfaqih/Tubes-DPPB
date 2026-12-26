import 'package:flutter/material.dart';

class AppBottomNavBar extends StatelessWidget {
  final int currentIndex;

  const AppBottomNavBar({super.key, required this.currentIndex});

  static const List<_NavItem> _items = [
    _NavItem(
      label: 'Dashboard',
      icon: Icons.grid_view_outlined,
      activeIcon: Icons.grid_view_rounded,
      route: '/dashboard',
    ),
    _NavItem(
      label: 'Exercise',
      icon: Icons.fitness_center_outlined,
      activeIcon: Icons.fitness_center,
      route: '/exercise',
    ),
    _NavItem(
      label: 'Reminder',
      icon: Icons.alarm_outlined,
      activeIcon: Icons.alarm,
      route: '/reminder',
    ),
    _NavItem(
      label: 'Schedule',
      icon: Icons.calendar_today_outlined,
      activeIcon: Icons.calendar_today,
      route: '/jadwal',
    ),
  ];

  void _onTap(BuildContext context, int index) {
    final targetRoute = _items[index].route;
    final currentRoute = ModalRoute.of(context)?.settings.name;
    if (currentRoute == targetRoute) return;
    if (currentRoute == null && index == currentIndex) return;
    Navigator.pushNamedAndRemoveUntil(context, targetRoute, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      child: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Color(0xFFE5EFE8), width: 1)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              children: List.generate(_items.length, (index) {
                final item = _items[index];
                final isActive = index == currentIndex;
                return Expanded(
                  child: Material(
                    color: isActive
                        ? const Color(0xFFC6F0CD)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => _onTap(context, index),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isActive ? item.activeIcon : item.icon,
                              size: 20,
                              color: isActive
                                  ? const Color(0xFF006B2E)
                                  : const Color(0xFF6B7280),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              item.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: isActive
                                    ? FontWeight.bold
                                    : FontWeight.w500,
                                color: isActive
                                    ? const Color(0xFF006B2E)
                                    : const Color(0xFF6B7280),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final String route;

  const _NavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.route,
  });
}