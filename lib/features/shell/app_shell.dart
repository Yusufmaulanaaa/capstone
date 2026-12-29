import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/colors.dart';
import '../../core/providers.dart';
import '../../data/models/user_model.dart';

/// Bottom navigation shell — nav items bervariasi per role:
/// - Client: Home, Chatbot, Riwayat, Profile
/// - Lawyer: Dashboard, Chatbot, Profile
/// - Admin: Dashboard, Riwayat, Profile
class AppShell extends ConsumerWidget {
  final StatefulNavigationShell navigationShell;
  const AppShell({super.key, required this.navigationShell});

  static const _clientItems = [
    _NavItemData(icon: Icons.home_rounded, label: 'Home', route: 'home', branch: 0),
    _NavItemData(icon: Icons.auto_awesome_rounded, label: 'Chatbot', route: 'chat', branch: 1),
    _NavItemData(icon: Icons.history_rounded, label: 'Riwayat', route: 'consultationHistory', branch: 2),
    _NavItemData(icon: Icons.person_rounded, label: 'Profile', route: 'profile', branch: 3),
  ];

  static const _lawyerItems = [
    _NavItemData(icon: Icons.workspace_premium_rounded, label: 'Dashboard', route: 'lawyerDashboard', branch: 4),
    _NavItemData(icon: Icons.history_rounded, label: 'Riwayat', route: 'consultationHistory', branch: 2),
    _NavItemData(icon: Icons.person_rounded, label: 'Profile', route: 'profile', branch: 3),
  ];

  static const _adminItems = [
    _NavItemData(icon: Icons.admin_panel_settings_rounded, label: 'Dashboard', route: 'adminDashboard', branch: 5),
    _NavItemData(icon: Icons.history_rounded, label: 'Riwayat', route: 'consultationHistory', branch: 2),
    _NavItemData(icon: Icons.person_rounded, label: 'Profile', route: 'profile', branch: 3),
  ];

  List<_NavItemData> _items(AppUser? user) {
    switch (user?.role) {
      case 'lawyer':
        return _lawyerItems;
      case 'admin':
        return _adminItems;
      default:
        return _clientItems;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    final items = _items(user);
    final activeBranch = navigationShell.currentIndex;
    final active = items.firstWhere((i) => i.branch == activeBranch,
        orElse: () => items.first);

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: C.white,
          border: Border(top: BorderSide(color: C.line)),
          boxShadow: [
            BoxShadow(
              color: Color(0x120A0A0F),
              blurRadius: 16,
              offset: Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          minimum: const EdgeInsets.fromLTRB(8, 6, 8, 6),
          child: Row(
            children: [
              for (final item in items)
                _NavItem(
                  icon: item.icon,
                  label: item.label,
                  active: item.branch == activeBranch,
                  onTap: () {
                    navigationShell.goBranch(item.branch,
                        initialLocation: item.branch ==
                            navigationShell.currentIndex);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItemData {
  final IconData icon;
  final String label;
  final String route;
  final int branch;
  const _NavItemData({
    required this.icon,
    required this.label,
    required this.route,
    required this.branch,
  });
}

class _NavItem extends ConsumerWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) => Expanded(
        child: Semantics(
          selected: active,
          button: true,
          label: label,
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
              decoration: BoxDecoration(
                color: active ? C.ink : Colors.transparent,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 22, color: active ? C.white : C.gray),
                  const SizedBox(height: 4),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                        color: active ? C.white : C.gray,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}
