import '../../../models/rabbit_model.dart';
import '../../../models/health_model.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../providers/farm_providers.dart';
import '../../../providers/rabbit_provider.dart';
import 'rabbits_list_screen.dart';

class RabbitDetailScreen extends ConsumerWidget {
  final String rabbitId;
  const RabbitDetailScreen({super.key, required this.rabbitId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(rabbitDetailProvider(rabbitId));
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: state.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Could not load rabbit: $e')),
          data: (rabbit) {
            if (rabbit == null)
              return const Center(child: Text('Rabbit not found'));
            final health =
                (ref.watch(healthRecordsStreamProvider).valueOrNull ?? [])
                    .where((r) => r.rabbitId == rabbit.id)
                    .toList();
            final breeding =
                (ref.watch(breedingsStreamProvider).valueOrNull ?? [])
                    .where((r) => r.doeId == rabbit.id || r.buckId == rabbit.id)
                    .toList();
            Future<void> remove() async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Delete rabbit?'),
                  content: Text('Remove ${rabbit.displayName} from this farm?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('Delete'),
                    ),
                  ],
                ),
              );
              if (confirm == true && context.mounted) {
                final ok = await ref
                    .read(rabbitCrudProvider.notifier)
                    .deleteRabbit(rabbit.id);
                if (context.mounted && ok) context.go('/rabbits');
              }
            }

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              children: [
                Row(
                  children: [
                    IconButton.filledTonal(
                      onPressed: () => context.go('/rabbits'),
                      icon: const Icon(Icons.arrow_back),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'RABBIT PROFILE',
                        style: AppTextStyles.labelSmall.copyWith(
                          letterSpacing: 1.4,
                        ),
                      ),
                    ),
                    IconButton.filledTonal(
                      tooltip: 'Edit rabbit',
                      onPressed: () =>
                          context.push('/rabbits/add', extra: rabbit),
                      icon: const Icon(Icons.edit_outlined),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(rabbit.displayName, style: AppTextStyles.displayMedium),
                Text(
                  '${rabbit.breed} · ${rabbit.gender.shortName} · ${rabbit.ageDisplay}',
                  style: AppTextStyles.bodyMedium,
                ),
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Column(
                    children: [
                      Hero(
                        tag: 'rabbit-photo-${rabbit.id}',
                        child: rabbitPhotoImage(
                          rabbit,
                          height: 220,
                          width: double.infinity,
                        ),
                      ),
                      Container(
                        color: AppColors.primaryDark,
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              rabbit.displayName,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '${rabbit.status.displayName} · ${rabbit.earTag}',
                              style: const TextStyle(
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
                    _RecordStat(
                      rabbit.weight == null
                          ? '—'
                          : '${rabbit.weight!.toStringAsFixed(1)} kg',
                      'Weight',
                    ),
                    const SizedBox(width: 8),
                    _RecordStat(rabbit.ageDisplay, 'Age'),
                    const SizedBox(width: 8),
                    _RecordStat(rabbit.cageNumber ?? '—', 'Cage'),
                  ],
                ),
                const SizedBox(height: 22),
                Text('Rabbit record', style: AppTextStyles.headlineLarge),
                const SizedBox(height: 8),
                Card(
                  child: ExpansionTile(
                    leading: const Icon(Icons.description_outlined),
                    title: const Text('Full details'),
                    subtitle: Text(rabbit.earTag),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            _DetailRow('Tag', rabbit.earTag),
                            _DetailRow('Breed', rabbit.breed),
                            _DetailRow('Sex', rabbit.gender.shortName),
                            _DetailRow(
                              'Date of birth',
                              DateFormat('dd MMM yyyy')
                                  .format(rabbit.dateOfBirth),
                            ),
                            if (rabbit.color != null)
                              _DetailRow('Coat', rabbit.color!),
                            if (rabbit.cageNumber != null)
                              _DetailRow('Cage', rabbit.cageNumber!),
                            if (rabbit.notes?.isNotEmpty == true)
                              _DetailRow('Notes', rabbit.notes!),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: ExpansionTile(
                    leading: const Icon(Icons.health_and_safety_outlined),
                    title: const Text('Health history'),
                    subtitle: Text('${health.length} records'),
                    children: [
                      for (final record in health)
                        ListTile(
                          title: Text(
                            record.diagnosis ?? record.status.displayName,
                          ),
                          subtitle: Text(
                            DateFormat('dd MMM yyyy').format(record.date),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: ExpansionTile(
                    leading: const Icon(Icons.favorite_border),
                    title: const Text('Breeding history'),
                    subtitle: Text('${breeding.length} records'),
                    children: [
                      for (final record in breeding)
                        ListTile(
                          title: Text('${record.doeTag} × ${record.buckTag}'),
                          subtitle: Text(
                            DateFormat('dd MMM yyyy')
                                .format(record.breedingDate),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => context.push('/rabbits/$rabbitId/qr'),
                  icon: const Icon(Icons.qr_code),
                  label: const Text('View QR code'),
                ),
                TextButton(
                  onPressed: remove,
                  child: const Text('Delete rabbit'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _RecordStat extends StatelessWidget {
  final String value, label;
  const _RecordStat(this.value, this.label);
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
          Text(
            value,
            style: AppTextStyles.headlineSmall,
            overflow: TextOverflow.ellipsis,
          ),
          Text(label, style: AppTextStyles.bodySmall),
        ],
      ),
    ),
  );
}

class _DetailRow extends StatelessWidget {
  final String label, value;
  const _DetailRow(this.label, this.value);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 105,
          child: Text(label, style: AppTextStyles.bodySmall),
        ),
        Expanded(child: Text(value, style: AppTextStyles.bodyLarge)),
      ],
    ),
  );
}
