import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/theme/app_theme.dart';
import '../../../models/rabbit_model.dart';
import '../../../providers/rabbit_provider.dart';

class RabbitsListScreen extends ConsumerStatefulWidget {
  const RabbitsListScreen({super.key});

  @override
  ConsumerState<RabbitsListScreen> createState() => _RabbitsListScreenState();
}

class _RabbitsListScreenState extends ConsumerState<RabbitsListScreen> {
  final _search = TextEditingController();
  RabbitStatus? _status;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      final value = p.getString('rabbit_status_filter');
      if (!mounted) return;
      final matches = RabbitStatus.values.where((s) => s.name == value);
      setState(() {
        _status = matches.isEmpty ? null : matches.first;
        _search.text = p.getString('rabbit_search') ?? '';
      });
    });
  }

  @override
  void dispose() { _search.dispose(); super.dispose(); }

  Color _statusColor(RabbitStatus s) {
    switch (s) {
      case RabbitStatus.active: return AppColors.statusActive;
      case RabbitStatus.sick: return AppColors.statusSick;
      case RabbitStatus.pregnant: return AppColors.statusPregnant;
      case RabbitStatus.sold: return AppColors.statusSold;
      case RabbitStatus.deceased: return AppColors.statusDeceased;
      case RabbitStatus.retired: return AppColors.statusRetired;
      default: return AppColors.textHint;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ref = this.ref;
    final rabbitsAsync = ref.watch(rabbitsStreamProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Rabbits'),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner_outlined),
            onPressed: () => context.push('/qr-scanner'),
            tooltip: 'Scan QR',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add_rabbit',
        onPressed: () => context.push('/rabbits/add'),
        icon: const Icon(Icons.add),
        label: const Text('Add Rabbit'),
      ),
      body: rabbitsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.cloud_off_outlined, size: 48),
          const Text('Could not load rabbits. Check your connection and try again.'),
          TextButton(onPressed: () => ref.invalidate(rabbitsStreamProvider), child: const Text('Retry')),
        ])),
        data: (rabbits) {
          final query = _search.text.trim().toLowerCase();
          final filtered = rabbits.where((r) =>
            (_status == null || r.status == _status) &&
            (query.isEmpty || '${r.displayName} ${r.earTag} ${r.breed} ${r.gender.shortName}'.toLowerCase().contains(query))
          ).toList();
          if (rabbits.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.pets, size: 80,
                      color: AppColors.textHint.withValues(alpha: 0.4)),
                  const SizedBox(height: 16),
                  Text('No rabbits yet', style: AppTextStyles.headlineSmall),
                  const SizedBox(height: 8),
                  Text('Add your first rabbit to get started',
                      style: AppTextStyles.bodyMedium),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () => context.push('/rabbits/add'),
                    icon: const Icon(Icons.add),
                    label: const Text('Add Rabbit'),
                  ),
                ],
              ),
            );
          }
          return Column(children: [
            Padding(padding: const EdgeInsets.fromLTRB(16, 10, 16, 4), child: TextField(
              controller: _search,
              onChanged: (v) { setState(() {}); SharedPreferences.getInstance().then((p) => p.setString('rabbit_search', v)); },
              decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search name, tag, breed or gender'),
            )),
            SingleChildScrollView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12), child: Row(children: [
              FilterChip(label: const Text('All'), selected: _status == null, onSelected: (_) { setState(() => _status = null); SharedPreferences.getInstance().then((p) => p.remove('rabbit_status_filter')); }),
              ...RabbitStatus.values.map((s) => Padding(padding: const EdgeInsets.only(left: 6), child: FilterChip(label: Text(s.displayName), selected: _status == s, onSelected: (_) { setState(() => _status = s); SharedPreferences.getInstance().then((p) => p.setString('rabbit_status_filter', s.name)); }))),
            ])),
            Expanded(child: filtered.isEmpty ? const Center(child: Text('No rabbits match this search or filter.')) : ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
            itemCount: filtered.length,
            separatorBuilder: (context, index) => const SizedBox(height: 8),
            itemBuilder: (context, i) {
              final rabbit = filtered[i];
              final label = rabbit.earTag.length >= 2
                  ? rabbit.earTag.substring(0, 2).toUpperCase()
                  : rabbit.earTag.toUpperCase();
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primarySurface,
                    child: Text(
                      label,
                      style: AppTextStyles.labelLarge
                          .copyWith(color: AppColors.primary),
                    ),
                  ),
                  title: Text(rabbit.displayName,
                      style: AppTextStyles.titleLarge),
                  subtitle: Text(
                      '${rabbit.breed} • ${rabbit.gender.shortName} • ${rabbit.ageDisplay}',
                      style: AppTextStyles.bodySmall),
                  trailing: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _statusColor(rabbit.status)
                          .withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      rabbit.status.displayName,
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: _statusColor(rabbit.status)),
                    ),
                  ),
                  onTap: () => context.push('/rabbits/${rabbit.id}'),
                ),
              );
            },
          )),
          ]);
        },
      ),
    );
  }
}
