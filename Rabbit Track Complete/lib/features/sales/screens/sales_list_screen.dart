import '../../../widgets/journal_app_bar.dart';
import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';
import '../../../models/sale_model.dart';
import '../../../providers/farm_providers.dart';
import '../../../widgets/common_widgets.dart';

class SalesListScreen extends ConsumerStatefulWidget {
  const SalesListScreen({super.key});

  @override
  ConsumerState<SalesListScreen> createState() => _SalesListScreenState();
}

class _SalesListScreenState extends ConsumerState<SalesListScreen> {
  PaymentStatus? _statusFilter;

  Color _payColor(PaymentStatus s) {
    switch (s) {
      case PaymentStatus.paid:
        return AppColors.success;
      case PaymentStatus.pending:
        return AppColors.warning;
      case PaymentStatus.partial:
        return AppColors.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    final salesAsync = ref.watch(salesStreamProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: journalAppBar(section: 'FINANCES', subtitle: 'Sales and payment records.', title: const Text('Sales & Revenue')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add_sale_fab',
        onPressed: () => context.push('/sales/add'),
        icon: const Icon(Icons.add),
        label: const Text('Record Sale'),
      ),
      body: salesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error loading sales: $e')),
        data: (sales) {
          final totalRevenue =
              sales.fold<double>(0, (s, x) => s + x.totalPrice);
          final pending = sales
              .where((s) => s.paymentStatus != PaymentStatus.paid)
              .fold<double>(0, (s, x) => s + x.totalPrice);

          final filtered = _statusFilter == null
              ? sales
              : sales.where((s) => s.paymentStatus == _statusFilter).toList();

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            children: [
              FadeInDown(
                duration: const Duration(milliseconds: 360),
                child: Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        label: 'Total Revenue',
                        value: AppUtils.formatCurrency(totalRevenue),
                        icon: Icons.trending_up_rounded,
                        color: AppColors.success,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatCard(
                        label: 'Pending Dues',
                        value: AppUtils.formatCurrency(pending),
                        icon: Icons.pending_actions_outlined,
                        color: pending > 0 ? AppColors.warning : AppColors.info,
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
                      selected: _statusFilter == null,
                      selectedColor: AppColors.primary,
                      checkmarkColor: Colors.white,
                      labelStyle: TextStyle(
                        color: _statusFilter == null
                            ? Colors.white
                            : AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                      onSelected: (_) => setState(() => _statusFilter = null),
                    ),
                    ...PaymentStatus.values.map(
                      (s) => Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: FilterChip(
                          label: Text(s.displayName),
                          selected: _statusFilter == s,
                          selectedColor: AppColors.primary,
                          checkmarkColor: Colors.white,
                          labelStyle: TextStyle(
                            color: _statusFilter == s
                                ? Colors.white
                                : AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                          onSelected: (_) => setState(() => _statusFilter = s),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (filtered.isEmpty)
                EmptyState(
                  icon: Icons.sell_outlined,
                  title: 'No sales recorded',
                  subtitle: 'Record rabbit, kit, meat or breeding stock sales.',
                  buttonLabel: 'Record Sale',
                  onButton: () => context.push('/sales/add'),
                )
              else
                ...filtered.asMap().entries.map((entry) {
                  final s = entry.value;
                  final color = _payColor(s.paymentStatus);
                  return FadeInUp(
                    delay: Duration(milliseconds: (entry.key % 6) * 45),
                    duration: const Duration(milliseconds: 340),
                    child: Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        leading: CircleAvatar(
                          backgroundColor: color.withValues(alpha: 0.14),
                          child: Icon(Icons.sell_outlined, color: color),
                        ),
                        title: Text(s.customerName,
                            style: AppTextStyles.titleLarge),
                        subtitle: Text(
                          '${s.saleType.displayName} • ${DateFormat('dd MMM yyyy').format(s.saleDate)}'
                          '${s.rabbitTags.isNotEmpty ? '\nTags: ${s.rabbitTags.join(", ")}' : ''}',
                          style: AppTextStyles.bodySmall,
                        ),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              AppUtils.formatCurrencyFull(s.totalPrice),
                              style: AppTextStyles.titleLarge
                                  .copyWith(color: AppColors.primary),
                            ),
                            const SizedBox(height: 4),
                            StatusBadge(
                                label: s.paymentStatus.displayName, color: color),
                          ],
                        ),
                        onTap: () => context.push('/sales/${s.id}'),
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
