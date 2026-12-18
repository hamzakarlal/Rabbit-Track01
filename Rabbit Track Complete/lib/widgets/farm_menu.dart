import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/app_theme.dart';

Future<void> openFarmMenu(BuildContext context) async {
  final path = await showGeneralDialog<String>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Close menu',
    barrierColor: Colors.black54,
    transitionDuration: const Duration(milliseconds: 240),
    pageBuilder: (ctx, _, _) => Align(
      alignment: Alignment.centerLeft,
      child: SafeArea(
        child: Material(
          color: AppColors.background,
          borderRadius: const BorderRadius.horizontal(
            right: Radius.circular(20),
          ),
          clipBehavior: Clip.antiAlias,
          child: SizedBox(
            width: MediaQuery.sizeOf(ctx).width.clamp(0.0, 310.0),
            height: double.infinity,
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                Container(
                  color: AppColors.primaryDark,
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      const Icon(Icons.pets, color: Colors.white, size: 28),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Rabbit Track',
                          style: AppTextStyles.headlineLarge.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(ctx),
                        icon: const Icon(Icons.close, color: Colors.white),
                      ),
                    ],
                  ),
                ),
                for (final group in _menuGroups) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 16, 5),
                    child: Text(
                      group.$1.toUpperCase(),
                      style: AppTextStyles.labelSmall.copyWith(
                        letterSpacing: 1.4,
                      ),
                    ),
                  ),
                  for (final item in group.$2)
                    ListTile(
                      dense: true,
                      leading: Icon(item.$1, color: AppColors.primary),
                      title: Text(item.$2, style: AppTextStyles.titleLarge),
                      onTap: () => Navigator.pop(ctx, item.$3),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    ),
    transitionBuilder: (_, animation, _, child) => SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(-1, 0),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
      child: child,
    ),
  );
  if (path != null && context.mounted) context.go(path);
}

const _menuGroups = [
  (
    'Workspace',
    [
      (Icons.home_outlined, 'Dashboard', '/'),
      (Icons.pets_outlined, 'Rabbits', '/rabbits'),
      (Icons.home_work_outlined, 'Housing', '/cages'),
      (Icons.favorite_border, 'Breeding', '/breeding'),
      (Icons.child_care_outlined, 'Kindling', '/kindling'),
    ],
  ),
  (
    'Animal care',
    [
      (Icons.health_and_safety_outlined, 'Health records', '/health'),
      (Icons.vaccines_outlined, 'Vaccinations', '/vaccination'),
      (Icons.restaurant_outlined, 'Feeding', '/feeding'),
    ],
  ),
  (
    'Farm business',
    [
      (Icons.account_balance_wallet_rounded, 'Farm finance', '/finance'),
      (Icons.inventory_2_outlined, 'Inventory', '/inventory'),
      (Icons.receipt_long_outlined, 'Expenses', '/expenses'),
      (Icons.sell_outlined, 'Sales', '/sales'),
      (Icons.bar_chart_outlined, 'Reports', '/reports'),
    ],
  ),
  (
    'Options',
    [
      (Icons.auto_awesome_rounded, 'Farm assistants', '/assistant'),
      (Icons.notifications_outlined, 'Notifications', '/notifications'),
      (Icons.wb_sunny_outlined, 'Farm weather', '/weather'),
      (Icons.person_outline, 'Farm profile', '/profile'),
      (Icons.settings_outlined, 'Settings', '/profile/settings'),
    ],
  ),
];
