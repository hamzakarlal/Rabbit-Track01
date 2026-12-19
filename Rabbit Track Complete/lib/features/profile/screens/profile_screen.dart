import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../auth/providers/auth_provider.dart';
import '../../../providers/rabbit_provider.dart';
import '../../../providers/farm_providers.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).valueOrNull;
    final farm = ref.watch(currentFarmProvider).valueOrNull;
    final rabbits = ref.watch(rabbitsStreamProvider).valueOrNull ?? [];
    final cages = ref.watch(cagesStreamProvider).valueOrNull ?? [];
    final breeds = rabbits.map((r) => r.breed).toSet().length;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            Row(
              children: [
                IconButton.filledTonal(
                  onPressed: () => context.go('/farm'),
                  icon: const Icon(Icons.arrow_back),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'FARM PROFILE',
                    style: AppTextStyles.labelSmall.copyWith(
                      letterSpacing: 1.4,
                    ),
                  ),
                ),
                IconButton.filledTonal(
                  onPressed: () => context.push('/profile/edit'),
                  tooltip: 'Edit profile',
                  icon: const Icon(Icons.edit_outlined),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              farm?.farmName ?? 'Farm profile',
              style: AppTextStyles.displayMedium,
            ),
            Text(farm?.location ?? '', style: AppTextStyles.bodyMedium),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Column(
                children: [
                  Image.asset(
                    'assets/images/cage_hutch.jpg',
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                  Container(
                    color: AppColors.primaryDark,
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Room to grow.',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          'A small farm journal',
                          style: TextStyle(
                            color: Color(0xFFDCE6D4),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _ProfileStat('${rabbits.length}', 'Rabbits'),
                const SizedBox(width: 8),
                _ProfileStat('${cages.length}', 'Hutches'),
                const SizedBox(width: 8),
                _ProfileStat('$breeds', 'Breeds'),
              ],
            ),
            const SizedBox(height: 18),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('ABOUT THE FARM', style: AppTextStyles.headlineMedium),
                    const SizedBox(height: 6),
                    Text(
                      farm?.description?.isNotEmpty == true
                          ? farm!.description!
                          : 'Add a description to introduce your farm.',
                      style: AppTextStyles.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.primarySurface,
                  child: const Icon(
                    Icons.person_outline,
                    color: AppColors.primary,
                  ),
                ),
                title: Text(
                  user?.fullName ?? 'Farm owner',
                  style: AppTextStyles.titleLarge,
                ),
                subtitle: const Text('Farm owner'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/profile/edit'),
              ),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => context.push('/profile/settings'),
              icon: const Icon(Icons.settings_outlined),
              label: const Text('Settings'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  final String value, label;
  const _ProfileStat(this.value, this.label);
  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: AppTextStyles.headlineLarge),
          Text(label, style: AppTextStyles.bodySmall),
        ],
      ),
    ),
  );
}
