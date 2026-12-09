import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../core/l10n.dart';
import '../core/routes.dart';
import '../models/models.dart';
import '../state/session_controller.dart';
import '../state/worker_controller.dart';

class _NavItem {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final bool selected;
  final int badge;
  final VoidCallback onTap;
  const _NavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.selected,
    required this.onTap,
    this.badge = 0,
  });
}

/// White bar with rounded top corners (same look for both sides of the app).
class _NavBar extends StatelessWidget {
  const _NavBar({required this.items});
  final List<_NavItem> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xF0FFFFFF),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: AppShadows.bar,
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: items.map((it) {
              final color = it.selected ? AppColors.orange : AppColors.faint;
              return InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: it.onTap,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Icon(it.selected ? it.activeIcon : it.icon, size: 24, color: color),
                          if (it.badge > 0)
                            PositionedDirectional(
                              top: -5,
                              end: -9,
                              child: Container(
                                width: 16,
                                height: 16,
                                alignment: Alignment.center,
                                decoration: const BoxDecoration(color: AppColors.orange, shape: BoxShape.circle),
                                child: Text(
                                  '${it.badge}',
                                  style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(it.label, style: context.ts(10, weight: FontWeight.w700, color: color)),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Customer bar (only on Home)
// ---------------------------------------------------------------------------
class CustomerBottomNav extends StatelessWidget {
  const CustomerBottomNav({super.key});

  @override
  Widget build(BuildContext context) {
    return _NavBar(
      items: [
        _NavItem(
          label: context.tr('Home', 'ہوم'),
          icon: Icons.home_outlined,
          activeIcon: Icons.home_rounded,
          selected: true,
          onTap: () {},
        ),
        _NavItem(
          label: context.tr('Post Job', 'نیا کام'),
          icon: Icons.add_circle_outline_rounded,
          activeIcon: Icons.add_circle_rounded,
          selected: false,
          onTap: () => Navigator.pushNamed(context, AppRoutes.categories),
        ),
        _NavItem(
          label: context.tr('Preview', 'پیش نظارہ'),
          icon: Icons.assignment_outlined,
          activeIcon: Icons.assignment_rounded,
          selected: false,
          onTap: () => Navigator.pushNamed(context, AppRoutes.preview),
        ),
        _NavItem(
          label: context.tr('Chat', 'چیٹ'),
          icon: Icons.chat_bubble_outline_rounded,
          activeIcon: Icons.chat_bubble_rounded,
          selected: false,
          onTap: () => Navigator.pushNamed(context, AppRoutes.chat),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Worker bar (09, 10, 11)
// ---------------------------------------------------------------------------
enum WorkerTab { requests, offers, work }

class WorkerBottomNav extends StatelessWidget {
  const WorkerBottomNav({super.key, required this.active});
  final WorkerTab active;

  void _go(BuildContext context, WorkerTab tab, String route) {
    if (tab == active) return;
    Navigator.pushReplacementNamed(context, route);
  }

  @override
  Widget build(BuildContext context) {
    final offers = context.watch<WorkerController>().openOffersCount;
    return _NavBar(
      items: [
        _NavItem(
          label: context.tr('Home', 'ہوم'),
          icon: Icons.home_outlined,
          activeIcon: Icons.home_rounded,
          selected: false,
          onTap: () {
            // Home = the customer home. Switch mode and reset the stack.
            context.read<SessionController>().setMode(UserRole.customer);
            Navigator.pushNamedAndRemoveUntil(context, AppRoutes.home, (r) => false);
          },
        ),
        _NavItem(
          label: context.tr('Requests', 'درخواستیں'),
          icon: Icons.description_outlined,
          activeIcon: Icons.description_rounded,
          selected: active == WorkerTab.requests,
          onTap: () => _go(context, WorkerTab.requests, AppRoutes.requests),
        ),
        _NavItem(
          label: context.tr('Offers', 'پیشکشیں'),
          icon: Icons.inbox_outlined,
          activeIcon: Icons.inbox_rounded,
          selected: active == WorkerTab.offers,
          badge: offers,
          onTap: () => _go(context, WorkerTab.offers, AppRoutes.offers),
        ),
        _NavItem(
          label: context.tr('My Work', 'میرا کام'),
          icon: Icons.work_outline_rounded,
          activeIcon: Icons.work_rounded,
          selected: active == WorkerTab.work,
          onTap: () => _go(context, WorkerTab.work, AppRoutes.work),
        ),
      ],
    );
  }
}
