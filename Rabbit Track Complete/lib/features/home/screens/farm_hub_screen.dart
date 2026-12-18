import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/section_palette.dart';
import '../../../widgets/motion_card.dart';
import '../../auth/providers/auth_provider.dart';

class FarmHubScreen extends ConsumerWidget {
  const FarmHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final farm = ref.watch(currentFarmProvider).valueOrNull;
    final links = [
      (Icons.home_work_outlined, 'Housing', '/cages'),
      (Icons.favorite_border, 'Breeding', '/breeding'),
      (Icons.health_and_safety_outlined, 'Health', '/health'),
      (Icons.restaurant_outlined, 'Feeding', '/feeding'),
      (Icons.inventory_2_outlined, 'Inventory', '/inventory'),
      (Icons.account_balance_wallet_rounded, 'Finances', '/finance'),
      (Icons.auto_awesome_rounded, 'Farm assistants', '/assistant'),
      (Icons.bar_chart_outlined, 'Reports', '/reports'),
      (Icons.settings_outlined, 'Settings', '/profile/settings'),
      (Icons.child_care_outlined, 'Kindling', '/kindling'),
      (Icons.vaccines_outlined, 'Vaccination', '/vaccination'),
      (Icons.sell_outlined, 'Sales', '/sales'),
      (Icons.notifications_outlined, 'Notifications', '/notifications'),
    ];
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'WORKSPACE',
              style: AppTextStyles.labelSmall.copyWith(letterSpacing: 1.5),
            ),
            const SizedBox(height: 5),
            Text('Your farm', style: AppTextStyles.displayMedium),
            Text(
              farm?.location.isNotEmpty == true
                  ? '${farm!.farmName} · ${farm.location}'
                  : farm?.farmName ?? 'Farm workspace',
              style: AppTextStyles.bodyMedium,
            ),
            const SizedBox(height: 18),
            InkWell(
              onTap: () => context.go('/profile'),
              borderRadius: BorderRadius.circular(16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Column(
                  children: [
                    Image.asset(
                      'assets/images/cage_hutch.jpg',
                      height: 170,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                    Container(
                      color: AppColors.primaryDark,
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  farm?.farmName ?? 'Farm profile',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const Text(
                                  'Farm profile & owner portfolio',
                                  style: TextStyle(
                                    color: Color(0xFFC9D7C5),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.arrow_forward, color: Colors.white),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),
            Text('Manage the farm', style: AppTextStyles.headlineLarge),
            const SizedBox(height: 10),
            for (var i = 0; i < links.length; i += 2)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    for (var j = i; j < i + 2 && j < links.length; j++) ...[
                      if (j > i) const SizedBox(width: 8),
                      Expanded(
                        child: MotionCard(
                          color: SectionPalette.forPath(links[j].$3).tint,
                          onTap: () => context.go(links[j].$3),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 13,
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 16,
                                  backgroundColor: Colors.white.withValues(
                                    alpha: .65,
                                  ),
                                  child: Icon(
                                    links[j].$1,
                                    size: 19,
                                    color: SectionPalette.forPath(links[j].$3)
                                        .accent,
                                  ),
                                ),
                                const SizedBox(width: 9),
                                Flexible(
                                  child: Text(
                                    links[j].$2,
                                    style: AppTextStyles.titleLarge,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
