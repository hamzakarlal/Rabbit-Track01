import '../../../widgets/journal_app_bar.dart';

import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../models/cage_model.dart';
import '../../../providers/farm_providers.dart';
import '../../../providers/rabbit_provider.dart';
import '../../../widgets/common_widgets.dart';

class CagesScreen extends ConsumerStatefulWidget {
  const CagesScreen({super.key});

  @override
  ConsumerState<CagesScreen> createState() => _CagesScreenState();
}

class _CagesScreenState extends ConsumerState<CagesScreen> {
  String _selectedFilter = 'All';

  void _openCageSheet({CageModel? existing}) {
    final formKey = GlobalKey<FormState>();
    final cageNumCtrl = TextEditingController(text: existing?.cageNumber ?? '');
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final descCtrl = TextEditingController(
      text:
          existing?.storyDescription ??
          '2-Story wooden hutch with upper nesting loft and ground ramp',
    );
    final dimCtrl = TextEditingController(
      text: existing?.dimensions ?? '140 x 65 x 100 cm',
    );
    final sectionCtrl = TextEditingController(text: existing?.section ?? 'A');
    final notesCtrl = TextEditingController(text: existing?.notes ?? '');
    int stories = existing?.stories ?? 2;
    int capacity = existing?.capacity ?? 2;
    String status = existing?.status ?? 'Available';
    String imagePath = existing?.imagePath ?? 'assets/images/cage_hutch.jpg';
    bool saving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (modalCtx, setModalState) {
            return Container(
              decoration: BoxDecoration(
                color: Theme.of(modalCtx).scaffoldBackgroundColor,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(28),
                ),
              ),
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(modalCtx).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                existing == null ? 'Add New Cage' : 'Edit Cage',
                                style: AppTextStyles.headlineMedium,
                              ),
                              Text(
                                'Configure cage stories, capacity & style',
                                style: AppTextStyles.bodySmall,
                              ),
                            ],
                          ),
                          IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () => Navigator.pop(modalCtx),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: cageNumCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Cage Number *',
                                hintText: 'e.g. C-01',
                                prefixIcon: Icon(Icons.tag),
                              ),
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Required'
                                  : null,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextFormField(
                              controller: sectionCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Section',
                                hintText: 'e.g. A',
                                prefixIcon: Icon(Icons.grid_view_outlined),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Number of Stories / Levels',
                        style: AppTextStyles.labelLarge,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [1, 2, 3].map((count) {
                          final selected = stories == count;
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () {
                                  setModalState(() {
                                    stories = count;
                                    if (existing == null) {
                                      capacity = count;
                                      if (count == 3) {
                                        imagePath =
                                            'assets/images/cage_condo.jpg';
                                        descCtrl.text = '3-Story indoor timber condo with multi-tier ramps';
                                      } else {
                                        imagePath =
                                            'assets/images/cage_hutch.jpg';
                                        descCtrl.text = count == 1
                                            ? '1-Story ground-level observation & recovery cage'
                                            : '2-Story wooden hutch with upper loft & ramp';
                                      }
                                    }
                                  });
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 11,
                                  ),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? AppColors.primarySurface
                                        : Theme.of(modalCtx).cardColor,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: selected
                                          ? AppColors.primary
                                          : AppColors.border,
                                      width: selected ? 1.8 : 1,
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      Icon(
                                        Icons.layers_outlined,
                                        size: 18,
                                        color: selected
                                            ? AppColors.primary
                                            : AppColors.textHint,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '$count ${count == 1 ? 'Story' : 'Stories'}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: selected
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                          color: selected
                                              ? AppColors.primary
                                              : AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 14),
                      Text('Housing Style', style: AppTextStyles.labelLarge),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: _StyleOption(
                              title: 'Wooden Hutch',
                              imagePath: 'assets/images/cage_hutch.jpg',
                              selected:
                                  imagePath == 'assets/images/cage_hutch.jpg',
                              onTap: () => setModalState(
                                () =>
                                    imagePath = 'assets/images/cage_hutch.jpg',
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _StyleOption(
                              title: 'Indoor Condo',
                              imagePath: 'assets/images/cage_condo.jpg',
                              selected:
                                  imagePath == 'assets/images/cage_condo.jpg',
                              onTap: () => setModalState(
                                () =>
                                    imagePath = 'assets/images/cage_condo.jpg',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: descCtrl,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'Story Description',
                          prefixIcon: Icon(Icons.notes_outlined),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: status,
                              decoration: const InputDecoration(
                                labelText: 'Status',
                                prefixIcon: Icon(Icons.verified_outlined),
                              ),
                              items: ['Available', 'Occupied', 'Cleaning']
                                  .map(
                                    (s) => DropdownMenuItem(
                                      value: s,
                                      child: Text(s),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) setModalState(() => status = v);
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: DropdownButtonFormField<int>(
                              initialValue: capacity.clamp(1, 6),
                              decoration: const InputDecoration(
                                labelText: 'Max Capacity',
                                prefixIcon: Icon(Icons.groups_outlined),
                              ),
                              items: [1, 2, 3, 4, 5, 6]
                                  .map(
                                    (c) => DropdownMenuItem(
                                      value: c,
                                      child: Text('$c rabbits'),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) {
                                  setModalState(() => capacity = v);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: dimCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Dimensions',
                          prefixIcon: Icon(Icons.straighten),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: notesCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Notes (optional)',
                          prefixIcon: Icon(Icons.edit_note),
                        ),
                      ),
                      const SizedBox(height: 20),
                      LoadingButton(
                        isLoading: saving,
                        label: existing == null ? 'Save Cage' : 'Update Cage',
                        icon: Icons.add_home_outlined,
                        onPressed: () async {
                          if (!formKey.currentState!.validate()) return;
                          final farmId = ref.read(currentFarmIdProvider);
                          if (farmId == null || farmId.isEmpty) return;
                          setModalState(() => saving = true);

                          final num = cageNumCtrl.text.trim().toUpperCase();
                          final displayName = nameCtrl.text.trim().isNotEmpty
                              ? nameCtrl.text.trim()
                              : 'Cage $num';
                          final isCondo = imagePath.contains('condo');
                          final cage = CageModel(
                            id: existing?.id ?? '',
                            farmId: farmId,
                            name: displayName,
                            cageNumber: num,
                            type: isCondo
                                ? 'Indoor Condo Hutch'
                                : 'Outdoor Wooden Hutch',
                            stories: stories,
                            storyDescription: descCtrl.text.trim(),
                            dimensions: dimCtrl.text.trim(),
                            section: sectionCtrl.text.trim().isEmpty
                                ? 'A'
                                : sectionCtrl.text.trim(),
                            capacity: capacity,
                            occupied:
                                existing?.occupied ??
                                (status == 'Occupied' ? 1 : 0),
                            status: status,
                            imagePath: imagePath,
                            assignedRabbits: existing?.assignedRabbits ?? [],
                            notes: notesCtrl.text.trim().isEmpty
                                ? null
                                : notesCtrl.text.trim(),
                            createdAt: existing?.createdAt ?? DateTime.now(),
                            updatedAt: DateTime.now(),
                          );

                          final notifier = ref.read(
                            cageNotifierProvider.notifier,
                          );
                          final ok = existing == null
                              ? (await notifier.addCage(cage)) != null
                              : await notifier.updateCage(cage);

                          if (modalCtx.mounted) Navigator.pop(modalCtx);
                          if (mounted) {
                            if (ok) {
                              showSuccessSnackbar(
                                context,
                                existing == null
                                    ? 'Cage $num added!'
                                    : 'Cage $num updated!',
                              );
                            } else {
                              showErrorSnackbar(
                                context,
                                'Could not save cage.',
                              );
                            }
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _deleteCage(CageModel cage) async {
    final confirm = await showConfirmationDialog(
      context,
      title: 'Delete Cage ${cage.cageNumber}?',
      content: 'This will remove the cage record from your farm.',
    );
    if (!confirm || !mounted) return;
    final ok = await ref
        .read(cageNotifierProvider.notifier)
        .deleteCage(cage.id);
    if (mounted) {
      if (ok) {
        showSuccessSnackbar(context, 'Cage ${cage.cageNumber} removed.');
      } else {
        showErrorSnackbar(context, 'Failed to delete cage.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final farmId = ref.watch(currentFarmIdProvider);
    if (farmId == null || farmId.isEmpty) {
      return const Scaffold(
        body: Center(child: Text('Set up your farm to view cages.')),
      );
    }

    final cagesAsync = ref.watch(cagesStreamProvider);
    final rabbits = ref.watch(rabbitsStreamProvider).valueOrNull ?? [];

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: journalAppBar(
        section: 'FARM OPERATIONS',
        subtitle: 'Housing and occupancy records.',
        title: const Text('Housing'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_home_outlined),
            tooltip: 'Add Cage',
            onPressed: () => _openCageSheet(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add_cage_fab',
        onPressed: () => _openCageSheet(),
        icon: const Icon(Icons.add_home_outlined),
        label: const Text('Add Cage'),
      ),
      body: cagesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off_outlined, size: 48),
                const SizedBox(height: 10),
                Text('Could not load cages: $e', textAlign: TextAlign.center),
                TextButton(
                  onPressed: () => ref.invalidate(cagesStreamProvider),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
        data: (cages) {
          // Cross-reference live rabbits per cage
          final enriched = cages.map((cage) {
            final matchingRabbits = rabbits
                .where(
                  (r) =>
                      (r.cageNumber ?? '').trim().toUpperCase() ==
                          cage.cageNumber.trim().toUpperCase() &&
                      r.status.name != 'sold' &&
                      r.status.name != 'deceased',
                )
                .map((r) => '${r.displayName} (${r.earTag})')
                .toList();
            if (matchingRabbits.isNotEmpty) {
              return cage.copyWith(
                assignedRabbits: matchingRabbits,
                occupied: matchingRabbits.length,
                status: cage.status == 'Cleaning' ? 'Cleaning' : 'Occupied',
              );
            }
            return cage;
          }).toList();

          final occupiedCount = enriched
              .where((c) => c.status == 'Occupied')
              .length;
          final availableCount = enriched
              .where((c) => c.status == 'Available')
              .length;
          final totalCap = enriched.fold<int>(0, (s, c) => s + c.capacity);
          final totalUsed = enriched.fold<int>(0, (s, c) => s + c.occupied);

          final filtered = enriched.where((c) {
            switch (_selectedFilter) {
              case '1 Story':
                return c.stories == 1;
              case '2 Stories':
                return c.stories == 2;
              case '3 Stories':
                return c.stories == 3;
              case 'Available':
              case 'Occupied':
              case 'Cleaning':
                return c.status == _selectedFilter;
              default:
                return true;
            }
          }).toList();

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
            children: [
              ClipRRect(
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
                      width: double.infinity,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'The hutch row',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '$totalUsed / $totalCap spaces occupied',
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
              const SizedBox(height: 14),

              // 3 Stat Cards
              Row(
                children: [
                  Expanded(
                    child: _StatPill(
                      icon: Icons.apartment_outlined,
                      value: '${enriched.length}',
                      label: 'Total',
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _StatPill(
                      icon: Icons.pets,
                      value: '$occupiedCount',
                      label: 'Occupied',
                      color: AppColors.success,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _StatPill(
                      icon: Icons.check_circle_outline,
                      value: '$availableCount',
                      label: 'Available',
                      color: AppColors.info,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Filter Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children:
                      [
                        'All',
                        '1 Story',
                        '2 Stories',
                        '3 Stories',
                        'Available',
                        'Occupied',
                        'Cleaning',
                      ].map((f) {
                        final selected = _selectedFilter == f;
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
                              color: selected
                                  ? Colors.white
                                  : AppColors.textSecondary,
                            ),
                            onSelected: (_) =>
                                setState(() => _selectedFilter = f),
                          ),
                        );
                      }).toList(),
                ),
              ),
              const SizedBox(height: 14),

              if (filtered.isEmpty)
                EmptyState(
                  icon: Icons.home_work_outlined,
                  title: 'No cages found',
                  subtitle: enriched.isEmpty
                      ? 'Add your first hutch or condo cage to track capacity.'
                      : 'No cages match the "$_selectedFilter" filter.',
                  buttonLabel: enriched.isEmpty ? 'Add Cage' : null,
                  onButton: enriched.isEmpty ? () => _openCageSheet() : null,
                )
              else
                ...filtered.asMap().entries.map((entry) {
                  final cage = entry.value;
                  return FadeInUp(
                    delay: Duration(milliseconds: (entry.key % 6) * 50),
                    duration: const Duration(milliseconds: 350),
                    child: _CageCard(
                      cage: cage,
                      onEdit: () => _openCageSheet(existing: cage),
                      onDelete: () => _deleteCage(cage),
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

class _StatPill extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;
  const _StatPill({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 17,
            backgroundColor: color.withValues(alpha: 0.12),
            child: Icon(icon, size: 17, color: color),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          Text(label, style: AppTextStyles.bodySmall),
        ],
      ),
    );
  }
}

class _CageCard extends StatelessWidget {
  final CageModel cage;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _CageCard({
    required this.cage,
    required this.onEdit,
    required this.onDelete,
  });

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'occupied':
        return AppColors.primary;
      case 'available':
        return AppColors.info;
      default:
        return AppColors.warning;
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(cage.status);

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              Image.asset(
                cage.imagePath,
                height: 165,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
              Positioned(
                top: 8,
                right: 8,
                child: Row(
                  children: [
                    _OverlayBtn(icon: Icons.edit_outlined, onTap: onEdit),
                    const SizedBox(width: 6),
                    _OverlayBtn(icon: Icons.delete_outline, onTap: onDelete),
                  ],
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        AppColors.primaryDark.withValues(alpha: 0.90),
                        Colors.transparent,
                      ],
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'Cage ${cage.cageNumber}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primarySurface,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${cage.stories} ${cage.stories == 1 ? 'Story' : 'Stories'}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          cage.status,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  cage.storyDescription,
                  style: AppTextStyles.bodyLarge.copyWith(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(
                      Icons.straighten,
                      size: 14,
                      color: AppColors.textHint,
                    ),
                    const SizedBox(width: 4),
                    Text(cage.dimensions, style: AppTextStyles.bodySmall),
                    const SizedBox(width: 12),
                    const Icon(
                      Icons.place_outlined,
                      size: 14,
                      color: AppColors.textHint,
                    ),
                    const SizedBox(width: 4),
                    Text('Sec ${cage.section}', style: AppTextStyles.bodySmall),
                    const Spacer(),
                    Text(
                      '${cage.occupied}/${cage.capacity} spots',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: cage.occupancyRatio,
                  minHeight: 7,
                  borderRadius: BorderRadius.circular(10),
                  backgroundColor: AppColors.primarySurface,
                  color: cage.occupancyRatio > 0.85
                      ? AppColors.warning
                      : AppColors.primary,
                ),
                if (cage.assignedRabbits.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: cage.assignedRabbits
                        .map(
                          (occ) => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primarySurface,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.pets,
                                  size: 13,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  occ,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primaryDark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ],
                if (cage.notes?.isNotEmpty == true) ...[
                  const SizedBox(height: 8),
                  Text(cage.notes!, style: AppTextStyles.bodySmall),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OverlayBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _OverlayBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: 0.45),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(7),
          child: Icon(icon, size: 18, color: Colors.white),
        ),
      ),
    );
  }
}

class _StyleOption extends StatelessWidget {
  final String title;
  final String imagePath;
  final bool selected;
  final VoidCallback onTap;
  const _StyleOption({
    required this.title,
    required this.imagePath,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
            width: selected ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            Image.asset(
              imagePath,
              height: 76,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (selected) ...[
                    const Icon(
                      Icons.check_circle,
                      size: 14,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 4),
                  ],
                  Flexible(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: selected
                            ? AppColors.primary
                            : AppColors.textSecondary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
