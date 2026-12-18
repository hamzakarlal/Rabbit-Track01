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

class ExpensesListScreen extends ConsumerStatefulWidget {
  const ExpensesListScreen({super.key});

  @override
  ConsumerState<ExpensesListScreen> createState() => _ExpensesListScreenState();
}

class _ExpensesListScreenState extends ConsumerState<ExpensesListScreen> {
  ExpenseCategory? _category;

  IconData _categoryIcon(ExpenseCategory c) {
    switch (c) {
      case ExpenseCategory.feed:
        return Icons.grass;
      case ExpenseCategory.medicine:
      case ExpenseCategory.vaccination:
        return Icons.medical_services_outlined;
      case ExpenseCategory.cages:
      case ExpenseCategory.equipment:
        return Icons.home_work_outlined;
      case ExpenseCategory.electricity:
        return Icons.bolt_outlined;
      case ExpenseCategory.water:
        return Icons.water_drop_outlined;
      case ExpenseCategory.transportation:
        return Icons.local_shipping_outlined;
      case ExpenseCategory.labor:
        return Icons.people_outline;
      default:
        return Icons.receipt_long_outlined;
    }
  }

  Future<void> _delete(ExpenseModel exp) async {
    final confirm = await showConfirmationDialog(
      context,
      title: 'Delete Expense?',
      content: 'Remove "${exp.description}" (${AppUtils.formatCurrencyFull(exp.amount)})?',
    );
    if (!confirm || !mounted) return;
    final ok =
        await ref.read(expenseNotifierProvider.notifier).deleteExpense(exp.id);
    if (mounted && ok) {
      showSuccessSnackbar(context, 'Expense deleted.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final expensesAsync = ref.watch(expensesStreamProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: journalAppBar(section: 'FINANCES', subtitle: 'Track farm spending.', title: const Text('Farm Expenses')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add_expense_fab',
        onPressed: () => context.push('/expenses/add'),
        icon: const Icon(Icons.add),
        label: const Text('Add Expense'),
      ),
      body: expensesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error loading expenses: $e')),
        data: (items) {
          final now = DateTime.now();
          final monthTotal = items
              .where((e) => e.date.year == now.year && e.date.month == now.month)
              .fold<double>(0, (s, e) => s + e.amount);
          final allTotal = items.fold<double>(0, (s, e) => s + e.amount);

          final filtered = _category == null
              ? items
              : items.where((e) => e.category == _category).toList();

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            children: [
              FadeInDown(
                duration: const Duration(milliseconds: 360),
                child: Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        label: 'This Month',
                        value: AppUtils.formatCurrency(monthTotal),
                        icon: Icons.calendar_month_outlined,
                        color: AppColors.warning,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatCard(
                        label: 'Total All-Time',
                        value: AppUtils.formatCurrency(allTotal),
                        icon: Icons.receipt_long_outlined,
                        color: AppColors.accentOrange,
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
                      selected: _category == null,
                      selectedColor: AppColors.primary,
                      checkmarkColor: Colors.white,
                      labelStyle: TextStyle(
                        color: _category == null
                            ? Colors.white
                            : AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                      onSelected: (_) => setState(() => _category = null),
                    ),
                    ...ExpenseCategory.values.map(
                      (c) => Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: FilterChip(
                          label: Text(c.displayName),
                          selected: _category == c,
                          selectedColor: AppColors.primary,
                          checkmarkColor: Colors.white,
                          labelStyle: TextStyle(
                            color: _category == c
                                ? Colors.white
                                : AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                          onSelected: (_) => setState(() => _category = c),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (filtered.isEmpty)
                EmptyState(
                  icon: Icons.receipt_long_outlined,
                  title: 'No expenses recorded',
                  subtitle: 'Track feed, medicine, cages, utilities and labor costs.',
                  buttonLabel: 'Add Expense',
                  onButton: () => context.push('/expenses/add'),
                )
              else
                ...filtered.asMap().entries.map((entry) {
                  final e = entry.value;
                  return FadeInUp(
                    delay: Duration(milliseconds: (entry.key % 6) * 45),
                    duration: const Duration(milliseconds: 340),
                    child: Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        leading: CircleAvatar(
                          backgroundColor:
                              AppColors.warning.withValues(alpha: 0.14),
                          child: Icon(_categoryIcon(e.category),
                              color: AppColors.accentOrange),
                        ),
                        title: Text(e.description, style: AppTextStyles.titleLarge),
                        subtitle: Text(
                          '${e.category.displayName} • ${DateFormat('dd MMM yyyy').format(e.date)}'
                          '${e.paymentMethod != null ? ' • ${e.paymentMethod}' : ''}',
                          style: AppTextStyles.bodySmall,
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              AppUtils.formatCurrencyFull(e.amount),
                              style: AppTextStyles.labelLarge
                                  .copyWith(color: AppColors.accentOrange),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline,
                                  size: 18, color: AppColors.textHint),
                              onPressed: () => _delete(e),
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
