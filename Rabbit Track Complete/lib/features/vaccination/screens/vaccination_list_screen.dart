import '../../../widgets/journal_app_bar.dart';
import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';
import '../../../models/health_model.dart';
import '../../../providers/farm_providers.dart';
import '../../../widgets/common_widgets.dart';

class VaccinationListScreen extends ConsumerStatefulWidget {
  const VaccinationListScreen({super.key});

  @override
  ConsumerState<VaccinationListScreen> createState() =>
      _VaccinationListScreenState();
}

class _VaccinationListScreenState
    extends ConsumerState<VaccinationListScreen> {
  String _filter = 'All';

  bool _isCompleted(VaccinationModel v) =>
      v.notes?.contains('[COMPLETED]') == true;

  Future<void> _toggleCompleted(VaccinationModel v) async {
    final completed = _isCompleted(v);
    final rawNotes = (v.notes ?? '').replaceAll('[COMPLETED]', '').trim();
    final updated = v.copyWith(
      notes: completed
          ? rawNotes
          : (rawNotes.isEmpty ? '[COMPLETED]' : '[COMPLETED] $rawNotes'),
      dateAdministered: completed ? v.dateAdministered : DateTime.now(),
      nextVaccinationDate: completed
          ? v.nextVaccinationDate
          : DateTime.now().add(const Duration(days: 180)),
      updatedAt: DateTime.now(),
    );
    final ok = await ref
        .read(healthNotifierProvider.notifier)
        .updateVaccination(updated);
    if (mounted) {
      if (ok) {
        showSuccessSnackbar(
          context,
          completed
              ? '${v.vaccineName} moved back to upcoming.'
              : '${v.vaccineName} marked completed! Next booster set +6 months.',
        );
      } else {
        showErrorSnackbar(context, 'Failed to update vaccination.');
      }
    }
  }

  Future<void> _delete(VaccinationModel v) async {
    final confirm = await showConfirmationDialog(
      context,
      title: 'Delete Vaccination?',
      content: 'Remove ${v.vaccineName} record for ${v.rabbitTag}?',
    );
    if (!confirm || !mounted) return;
    final ok = await ref
        .read(healthNotifierProvider.notifier)
        .deleteVaccination(v.id);
    if (mounted && ok) {
      showSuccessSnackbar(context, 'Vaccination record deleted.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final vaccinationsAsync = ref.watch(vaccinationsStreamProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: journalAppBar(section: 'ANIMAL CARE', subtitle: 'Upcoming and completed appointments.', 
        title: const Text('Vaccination Schedule'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            tooltip: 'Schedule Vaccine',
            onPressed: () => context.push('/vaccination/add'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add_vaccination_fab',
        onPressed: () => context.push('/vaccination/add'),
        icon: const Icon(Icons.add),
        label: const Text('Schedule Vaccine'),
      ),
      body: vaccinationsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error loading vaccinations: $e')),
        data: (records) {
          final upcoming = records.where((r) => !_isCompleted(r)).toList();
          final completed = records.where(_isCompleted).toList();
          final overdue = upcoming.where((r) => r.isOverdue).toList();

          final displayList = switch (_filter) {
            'Upcoming' => upcoming,
            'Overdue' => overdue,
            'Completed' => completed,
            _ => records,
          };

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            children: [
              // Summary Chips
              Row(
                children: [
                  Expanded(
                    child: FadeInUp(
                      duration: const Duration(milliseconds: 360),
                      child: _SummaryChip(
                        icon: Icons.schedule,
                        value: '${upcoming.length}',
                        label: 'Upcoming',
                        color: AppColors.warning,
                        isActive: _filter == 'Upcoming',
                        onTap: () => setState(() => _filter = 'Upcoming'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FadeInUp(
                      delay: const Duration(milliseconds: 60),
                      duration: const Duration(milliseconds: 360),
                      child: _SummaryChip(
                        icon: Icons.check_circle,
                        value: '${completed.length}',
                        label: 'Completed',
                        color: AppColors.success,
                        isActive: _filter == 'Completed',
                        onTap: () => setState(() => _filter = 'Completed'),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: ['All', 'Upcoming', 'Overdue', 'Completed'].map((f) {
                    final selected = _filter == f;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        selected: selected,
                        label: Text(f),
                        selectedColor: AppColors.primary,
                        checkmarkColor: Colors.white,
                        labelStyle: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color:
                              selected ? Colors.white : AppColors.textSecondary,
                        ),
                        onSelected: (_) => setState(() => _filter = f),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 14),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '$_filter Records (${displayList.length})',
                    style: AppTextStyles.headlineSmall,
                  ),
                  Text('Tap to toggle status', style: AppTextStyles.bodySmall),
                ],
              ),
              const SizedBox(height: 10),

              if (displayList.isEmpty)
                EmptyState(
                  icon: Icons.vaccines_outlined,
                  title: 'No vaccination records',
                  subtitle: records.isEmpty
                      ? 'Schedule vaccines to track RHDV and Myxomatosis boosters.'
                      : 'No records under "$_filter".',
                  buttonLabel:
                      records.isEmpty ? 'Schedule Vaccination' : null,
                  onButton: records.isEmpty
                      ? () => context.push('/vaccination/add')
                      : null,
                )
              else
                ...displayList.asMap().entries.map((entry) {
                  final v = entry.value;
                  final done = _isCompleted(v);
                  final isOverdue = !done && v.isOverdue;
                  final badgeColor = done
                      ? AppColors.success
                      : isOverdue
                          ? AppColors.error
                          : AppColors.warning;
                  final badgeLabel = done
                      ? 'Completed'
                      : isOverdue
                          ? 'Overdue'
                          : AppUtils.daysUntil(v.nextVaccinationDate);

                  return FadeInUp(
                    delay: Duration(milliseconds: (entry.key % 6) * 45),
                    duration: const Duration(milliseconds: 340),
                    child: Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        onTap: () => _toggleCompleted(v),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 22,
                                backgroundColor:
                                    badgeColor.withValues(alpha: 0.14),
                                child: Icon(
                                  done
                                      ? Icons.check_circle
                                      : Icons.vaccines_outlined,
                                  color: badgeColor,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      v.vaccineName,
                                      style: AppTextStyles.titleLarge,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Rabbit: ${v.rabbitTag}${v.dose != null ? ' • ${v.dose}' : ''}',
                                      style: AppTextStyles.bodyMedium
                                          .copyWith(fontSize: 12.5),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.calendar_month_outlined,
                                          size: 13,
                                          color: AppColors.textHint,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          done
                                              ? 'Given ${DateFormat('dd MMM yyyy').format(v.dateAdministered)}'
                                              : 'Due ${DateFormat('dd MMM yyyy').format(v.nextVaccinationDate)}',
                                          style: AppTextStyles.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  StatusBadge(
                                    label: badgeLabel,
                                    color: badgeColor,
                                  ),
                                  const SizedBox(height: 4),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline,
                                        size: 18, color: AppColors.textHint),
                                    visualDensity: VisualDensity.compact,
                                    onPressed: () => _delete(v),
                                  ),
                                ],
                              ),
                            ],
                          ),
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

class _SummaryChip extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;
  final bool isActive;
  final VoidCallback onTap;

  const _SummaryChip({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isActive ? AppColors.primary : AppColors.border,
            width: isActive ? 1.8 : 1,
          ),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: color.withValues(alpha: 0.14),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
                Text(label, style: AppTextStyles.bodySmall),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
