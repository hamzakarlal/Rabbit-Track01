import '../../../widgets/journal_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';
import '../../../models/sale_model.dart';
import '../../../providers/farm_providers.dart';
import '../../../widgets/common_widgets.dart';

class SaleDetailScreen extends ConsumerWidget {
  final String saleId;
  const SaleDetailScreen({super.key, required this.saleId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final salesAsync = ref.watch(salesStreamProvider);

    return Scaffold(
      appBar: journalAppBar(section: 'FINANCES', showBack: true, title: const Text('Sale Receipt')),
      body: salesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (sales) {
          final sale = sales.where((s) => s.id == saleId).firstOrNull;
          if (sale == null) {
            return const Center(child: Text('Sale record not found.'));
          }
          final statusColor = sale.paymentStatus == PaymentStatus.paid
              ? AppColors.success
              : sale.paymentStatus == PaymentStatus.pending
                  ? AppColors.warning
                  : AppColors.info;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(sale.customerName,
                                    style: AppTextStyles.headlineMedium),
                                if (sale.customerPhone?.isNotEmpty == true)
                                  Text(sale.customerPhone!,
                                      style: AppTextStyles.bodySmall),
                              ],
                            ),
                          ),
                          StatusBadge(
                            label: sale.paymentStatus.displayName,
                            color: statusColor,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.primarySurface,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        child: Column(
                          children: [
                            Text('Total Sale Amount',
                                style: AppTextStyles.bodySmall),
                            const SizedBox(height: 4),
                            Text(
                              AppUtils.formatCurrencyFull(sale.totalPrice),
                              style: AppTextStyles.displayMedium
                                  .copyWith(color: AppColors.primaryDark),
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 28),
                      InfoRow(
                        label: 'Date',
                        value: DateFormat('dd MMM yyyy').format(sale.saleDate),
                        icon: Icons.calendar_today_outlined,
                      ),
                      InfoRow(
                        label: 'Sale Type',
                        value: sale.saleType.displayName,
                        icon: Icons.sell_outlined,
                      ),
                      InfoRow(
                        label: 'Payment Method',
                        value: sale.paymentMethod.displayName,
                        icon: Icons.account_balance_wallet_outlined,
                      ),
                      if (sale.rabbitTags.isNotEmpty)
                        InfoRow(
                          label: 'Rabbits / Tags',
                          value: sale.rabbitTags.join(', '),
                          icon: Icons.pets_outlined,
                        ),
                      if (sale.weight != null)
                        InfoRow(
                          label: 'Weight',
                          value: '${sale.weight!.toStringAsFixed(2)} kg',
                          icon: Icons.monitor_weight_outlined,
                        ),
                      if (sale.pricePerKg != null)
                        InfoRow(
                          label: 'Rate / kg',
                          value: AppUtils.formatCurrencyFull(sale.pricePerKg!),
                          icon: Icons.price_check_outlined,
                        ),
                      if (sale.notes?.isNotEmpty == true) ...[
                        const Divider(height: 24),
                        Text('Notes', style: AppTextStyles.labelLarge),
                        const SizedBox(height: 4),
                        Text(sale.notes!, style: AppTextStyles.bodyMedium),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (sale.paymentStatus != PaymentStatus.paid)
                ElevatedButton.icon(
                  onPressed: () async {
                    await ref.read(saleRepositoryProvider).updateSale(
                          sale.copyWith(
                            paymentStatus: PaymentStatus.paid,
                            updatedAt: DateTime.now(),
                          ),
                        );
                    if (context.mounted) {
                      showSuccessSnackbar(context, 'Marked as Paid!');
                    }
                  },
                  icon: const Icon(Icons.check_circle_outline),
                  label: const Text('Mark Payment as Paid'),
                ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: const BorderSide(color: AppColors.error),
                ),
                onPressed: () async {
                  final ok = await showConfirmationDialog(
                    context,
                    title: 'Delete Sale?',
                    content: 'Delete sale record for ${sale.customerName}?',
                  );
                  if (!ok || !context.mounted) return;
                  final deleted = await ref
                      .read(saleNotifierProvider.notifier)
                      .deleteSale(sale.id);
                  if (context.mounted && deleted) {
                    showSuccessSnackbar(context, 'Sale deleted.');
                    context.pop();
                  }
                },
                icon: const Icon(Icons.delete_outline),
                label: const Text('Delete Sale Record'),
              ),
            ],
          );
        },
      ),
    );
  }
}
