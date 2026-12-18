import '../../../widgets/farm_menu.dart';
import '../../../widgets/farm_header_slider.dart';
import 'dashboard_insights.dart';
import 'farm_briefing.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/services/demo_seed_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../models/inventory_model.dart';
import '../../../models/rabbit_model.dart';
import '../../../providers/farm_providers.dart';
import '../../../providers/rabbit_provider.dart';
import '../../../widgets/common_widgets.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  String? _checkedFarm;
  bool _showAllCare = false;

  Future<void> _checkSamples(String farmId, List<RabbitModel> rabbits) async {
    if (_checkedFarm == farmId) return;
    _checkedFarm = farmId;
    if (rabbits.isNotEmpty) return;
    try {
      final farm = await FirebaseFirestore.instance
          .collection(AppConstants.farmsCollection)
          .doc(farmId)
          .get();
      if (farm.exists && farm.data()?['seededDemoAt'] == null) {
        await DemoSeedService.seedFarmData(farmId);
      }
    } catch (_) {
      if (mounted) {
        showErrorSnackbar(
          context,
          'Sample data could not be loaded. Retry in Settings.',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final farm = ref.watch(currentFarmProvider).valueOrNull;
    final farmId = ref.watch(currentFarmIdProvider);
    final user = ref.watch(currentUserProvider).valueOrNull;
    final rabbitState = ref.watch(rabbitsStreamProvider);
    final rabbits = rabbitState.valueOrNull ?? [];
    final cages = ref.watch(cagesStreamProvider).valueOrNull ?? [];
    final sales = ref.watch(salesStreamProvider).valueOrNull ?? [];
    final expenses = ref.watch(expensesStreamProvider).valueOrNull ?? [];
    final sick = rabbits.where((r) => r.status == RabbitStatus.sick).length;
    final breeding = ref.watch(activeBreedingsStreamProvider).valueOrNull ?? [];
    final vaccines =
        ref.watch(upcomingVaccinationsStreamProvider).valueOrNull ?? [];
    final inventory = ref.watch(inventoryStreamProvider).valueOrNull ?? [];
    final unread = ref.watch(unreadNotificationCountProvider).valueOrNull ?? 0;
    if (farmId != null && farmId.isNotEmpty && rabbitState.hasValue) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _checkSamples(farmId, rabbits);
      });
    }
    final firstName = (user?.fullName.trim().isNotEmpty ?? false)
        ? user!.fullName.trim().split(RegExp(r'\s+')).first
        : 'Farmer';
    final farmName = farm?.farmName ?? 'Rabbit Track';
    final lowStock = inventory
        .where(
          (i) =>
              i.stockStatus == StockStatus.lowStock ||
              i.stockStatus == StockStatus.outOfStock,
        )
        .toList();
    final care = <_CareItem>[
      if (sick > 0)
        _CareItem(
          Icons.health_and_safety_outlined,
          '$sick sick rabbits',
          'Review health records',
          'Attention',
          '/health',
        ),
      for (final v in vaccines)
        _CareItem(
          Icons.vaccines_outlined,
          '${v.rabbitTag} vaccination',
          v.vaccineName,
          'Due soon',
          '/vaccination',
        ),
      for (final i in lowStock)
        _CareItem(
          Icons.inventory_2_outlined,
          '${i.name} running low',
          '${i.quantity} ${i.unit} remaining',
          'Low',
          '/inventory',
        ),
      for (final b in breeding)
        _CareItem(
          Icons.favorite_border,
          '${b.doeTag} kindling',
          DateFormat('MMM d').format(b.expectedKindlingDate),
          'Upcoming',
          '/breeding',
        ),
    ];
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primaryDark, AppColors.primary],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Open menu',
                    onPressed: () => openFarmMenu(context),
                    icon: const Icon(Icons.menu, color: Colors.white),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      farmName.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Notifications',
                    onPressed: () => context.go('/notifications'),
                    icon: Badge(
                      isLabelVisible: unread > 0,
                      child: const Icon(
                        Icons.notifications_none,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Text(
              DateFormat('EEEE / MMMM d').format(DateTime.now()).toUpperCase(),
              style: AppTextStyles.labelSmall.copyWith(letterSpacing: 1.4),
            ),
            const SizedBox(height: 6),
            Text(
              'Good ${_greeting()}, $firstName.',
              style: AppTextStyles.displayMedium,
            ),
            const SizedBox(height: 5),
            Text(
              "Here's what needs your attention today.",
              style: AppTextStyles.bodyMedium,
            ),
            const SizedBox(height: 16),
            FarmHeaderSlider(
              farmName: farmName,
              location: farm?.location ?? '',
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _Stat(
                  'Rabbits',
                  rabbits.length,
                  Icons.pets_rounded,
                  const Color(0xFFEAD6C2),
                  '/rabbits',
                ),
                const SizedBox(width: 8),
                _Stat(
                  'Hutches',
                  cages.length,
                  Icons.home_work_rounded,
                  const Color(0xFFD4E1F5),
                  '/cages',
                ),
                const SizedBox(width: 8),
                _Stat(
                  'Breeding',
                  breeding.length,
                  Icons.favorite_rounded,
                  const Color(0xFFEAD3E2),
                  '/breeding',
                ),
              ],
            ),
            const SizedBox(height: 22),
            FarmBriefing(
              rabbits: rabbits.length,
              housing: cages.length,
              breeding: breeding.length,
              careItems: care.length,
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: Text(
                    "Today’s care",
                    style: AppTextStyles.headlineLarge,
                  ),
                ),
                if (care.length > 3)
                  TextButton(
                    onPressed: () =>
                        setState(() => _showAllCare = !_showAllCare),
                    child: Text(_showAllCare ? 'Show less' : 'View all'),
                  ),
              ],
            ),
            if (care.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'No upcoming care items.',
                  style: AppTextStyles.bodyMedium,
                ),
              ),
            for (final item in _showAllCare ? care : care.take(3)) ...[
              _CareTile(item: item),
              const SizedBox(height: 8),
            ],
            DashboardInsights(
              rabbits: rabbits,
              sales: sales,
              expenses: expenses,
              activeBreedings: breeding.length,
            ),
          ],
        ),
      ),
    );
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    return hour < 12
        ? 'morning'
        : hour < 17
        ? 'afternoon'
        : 'evening';
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final int value;
  final IconData icon;
  final Color color;
  final String path;
  const _Stat(this.label, this.value, this.icon, this.color, this.path);

  @override
  Widget build(BuildContext context) => Expanded(
    child: Material(
      color: AppColors.surfaceFor(color, Theme.of(context).brightness),
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.go(path),
        child: Container(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                icon,
                color: Theme.of(context).colorScheme.onSurface,
                size: 21,
              ),
              const SizedBox(height: 5),
              Text('$value', style: AppTextStyles.headlineLarge),
              const SizedBox(height: 2),
              Text(
                label,
                style: AppTextStyles.bodySmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _CareItem {
  final IconData icon;
  final String title, subtitle, badge, path;
  const _CareItem(this.icon, this.title, this.subtitle, this.badge, this.path);
}

class _CareTile extends StatelessWidget {
  final _CareItem item;
  const _CareTile({required this.item});
  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      onTap: () => context.go(item.path),
      leading: CircleAvatar(
        backgroundColor: AppColors.primarySurface,
        child: Icon(item.icon, color: AppColors.primary, size: 20),
      ),
      title: Text(item.title, style: AppTextStyles.titleLarge),
      subtitle: Text(item.subtitle, style: AppTextStyles.bodySmall),
      trailing: Text(item.badge, style: AppTextStyles.labelSmall),
    ),
  );
}
