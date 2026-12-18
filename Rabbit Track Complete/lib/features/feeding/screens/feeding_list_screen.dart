import '../../../widgets/journal_app_bar.dart';
import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';
import '../../../models/feeding_model.dart';
import '../../../providers/farm_providers.dart';
import '../../../widgets/common_widgets.dart';

class FeedingListScreen extends ConsumerStatefulWidget {
  const FeedingListScreen({super.key});

  @override
  ConsumerState<FeedingListScreen> createState() => _FeedingListScreenState();
}

class _FeedingListScreenState extends ConsumerState<FeedingListScreen> {
  FeedType? _filter;

  IconData _feedIcon(FeedType t) {
    switch (t) {
      case FeedType.hay:
        return Icons.grass;
      case FeedType.pellets:
        return Icons.grain;
      case FeedType.greens:
      case FeedType.vegetables:
        return Icons.eco_outlined;
      case FeedType.supplements:
        return Icons.medication_liquid;
      default:
        return Icons.restaurant_outlined;
    }
  }

  Future<void> _delete(FeedingModel item) async {
    final confirm = await showConfirmationDialog(
      context,
      title: 'Delete Feeding Record?',
      content:
          'Remove ${item.feedName ?? item.feedType.displayName} log from ${DateFormat('dd MMM').format(item.feedingDate)}?',
    );
    if (!confirm || !mounted) return;
    final ok =
        await ref.read(feedingNotifierProvider.notifier).deleteFeeding(item.id);
    if (mounted && ok) {
      showSuccessSnackbar(context, 'Feeding log deleted.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final feedingAsync = ref.watch(feedingStreamProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: journalAppBar(section: 'ANIMAL CARE', subtitle: 'Feed schedules and daily logs.', title: const Text('Feeding Schedule & Logs')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add_feeding_fab',
        onPressed: () => context.push('/feeding/add'),
        icon: const Icon(Icons.add),
        label: const Text('Log Feeding'),
      ),
      body: feedingAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error loading feeding logs: $e')),
        data: (items) {
          final filtered = _filter == null
              ? items
              : items.where((f) => f.feedType == _filter).toList();
          final totalCost =
              filtered.fold<double>(0, (s, f) => s + f.totalCost);
          final totalQty =
              filtered.fold<double>(0, (s, f) => s + f.quantity);

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            children: [
              FadeInDown(
                duration: const Duration(milliseconds: 360),
                child: Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        label: 'Total Feed Cost',
                        value: AppUtils.formatCurrency(totalCost),
                        icon: Icons.payments_outlined,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatCard(
                        label: 'Total Quantity',
                        value: '${totalQty.toStringAsFixed(1)} units',
                        icon: Icons.scale_outlined,
                        color: AppColors.success,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    FilterChip(
                      label: const Text('All'),
                      selected: _filter == null,
                      selectedColor: AppColors.primary,
                      checkmarkColor: Colors.white,
                      labelStyle: TextStyle(
                        color: _filter == null
                            ? Colors.white
                            : AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                      onSelected: (_) => setState(() => _filter = null),
                    ),
                    ...FeedType.values.map(
                      (t) => Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: FilterChip(
                          label: Text(t.displayName),
                          selected: _filter == t,
                          selectedColor: AppColors.primary,
                          checkmarkColor: Colors.white,
                          labelStyle: TextStyle(
                            color: _filter == t
                                ? Colors.white
                                : AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                          onSelected: (_) => setState(() => _filter = t),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (filtered.isEmpty)
                EmptyState(
                  icon: Icons.restaurant_outlined,
                  title: 'No feeding logs',
                  subtitle: 'Track hay, pellets, greens and supplement rations.',
                  buttonLabel: 'Log Feeding',
                  onButton: () => context.push('/feeding/add'),
                )
              else
                ...filtered.asMap().entries.map((entry) {
                  final f = entry.value;
                  return FadeInUp(
                    delay: Duration(milliseconds: (entry.key % 6) * 45),
                    duration: const Duration(milliseconds: 340),
                    child: Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        leading: CircleAvatar(
                          backgroundColor: AppColors.primarySurface,
                          child: Icon(_feedIcon(f.feedType),
                              color: AppColors.primary),
                        ),
                        title: Text(
                          f.feedName?.isNotEmpty == true
                              ? f.feedName!
                              : f.feedType.displayName,
                          style: AppTextStyles.titleLarge,
                        ),
                        subtitle: Text(
                          '${f.quantity} ${f.unit} • ${DateFormat('dd MMM yyyy').format(f.feedingDate)}'
                          '${f.group?.isNotEmpty == true ? '\nGroup: ${f.group}' : ''}',
                          style: AppTextStyles.bodySmall,
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              AppUtils.formatCurrencyFull(f.totalCost),
                              style: AppTextStyles.labelLarge
                                  .copyWith(color: AppColors.primary),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline,
                                  size: 18, color: AppColors.textHint),
                              onPressed: () => _delete(f),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
            ],
          );
        },
      ),
    );
  }
}
