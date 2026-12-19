import '../../../widgets/farm_menu.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/services/rabbit_photo_codec.dart';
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
  RabbitGender? _gender;
  bool _readRouteFilters = false;
  bool _grid = true;
  bool _ascending = true;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (!mounted) return;
      setState(() {
        if (_readRouteFilters) return;
        _search.text = p.getString('rabbit_search') ?? '';
        final matches = RabbitStatus.values.where(
          (s) => s.name == p.getString('rabbit_status_filter'),
        );
        _status = matches.isEmpty ? null : matches.first;
      });
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final query = GoRouterState.of(context).uri.queryParameters;
    if (!_readRouteFilters && query.isNotEmpty) {
      _readRouteFilters = true;
      _status = RabbitStatus.values
          .where((s) => s.name == query['status'])
          .firstOrNull;
      _gender = RabbitGender.values
          .where((g) => g.name == query['gender'])
          .firstOrNull;
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _filters() {
    var status = _status;
    var gender = _gender;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, update) => SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(ctx).height * .8,
            ),
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              children: [
                Text('FILTER RABBITS', style: AppTextStyles.displayMedium),
                const SizedBox(height: 12),
                Text('Status', style: AppTextStyles.titleLarge),
                Wrap(
                  spacing: 6,
                  children: [
                    for (final value in <RabbitStatus?>[
                      null,
                      ...RabbitStatus.values,
                    ])
                      ChoiceChip(
                        label: Text(value?.displayName ?? 'All'),
                        selected: status == value,
                        onSelected: (_) => update(() => status = value),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text('Sex', style: AppTextStyles.titleLarge),
                Wrap(
                  spacing: 6,
                  children: [
                    for (final value in <RabbitGender?>[
                      null,
                      ...RabbitGender.values,
                    ])
                      ChoiceChip(
                        label: Text(value?.shortName ?? 'All'),
                        selected: gender == value,
                        onSelected: (_) => update(() => gender = value),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () {
                    setState(() {
                      _status = status;
                      _gender = gender;
                    });
                    SharedPreferences.getInstance().then(
                      (p) => status == null
                          ? p.remove('rabbit_status_filter')
                          : p.setString('rabbit_status_filter', status!.name),
                    );
                    Navigator.pop(ctx);
                  },
                  child: const Text('Apply filters'),
                ),
                TextButton(
                  onPressed: () {
                    update(() {
                      status = null;
                      gender = null;
                    });
                  },
                  child: const Text('Clear filters'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(rabbitsStreamProvider);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: state.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(
            child: TextButton(
              onPressed: () => ref.invalidate(rabbitsStreamProvider),
              child: const Text('Retry loading rabbits'),
            ),
          ),
          data: (rabbits) {
            final query = _search.text.trim().toLowerCase();
            final filtered =
                rabbits
                    .where(
                      (r) =>
                          (_status == null || r.status == _status) &&
                          (_gender == null || r.gender == _gender) &&
                          (query.isEmpty ||
                              '${r.displayName} ${r.earTag} ${r.breed} ${r.gender.shortName}'
                                  .toLowerCase()
                                  .contains(query)),
                    )
                    .toList()
                  ..sort(
                    (a, b) => _ascending
                        ? a.displayName.compareTo(b.displayName)
                        : b.displayName.compareTo(a.displayName),
                  );
            return CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            IconButton(
                              tooltip: 'Open menu',
                              onPressed: () => openFarmMenu(context),
                              icon: const Icon(Icons.menu),
                            ),
                            Expanded(
                              child: Text(
                                'HERD REGISTER',
                                style: AppTextStyles.labelSmall.copyWith(
                                  letterSpacing: 1.5,
                                ),
                              ),
                            ),
                            IconButton.filledTonal(
                              onPressed: () => context.push('/rabbits/add'),
                              tooltip: 'Add rabbit',
                              icon: const Icon(Icons.add),
                            ),
                          ],
                        ),
                        Text('RABBITS', style: AppTextStyles.displayMedium),
                        Text(
                          '${rabbits.length} stock records on file',
                          style: AppTextStyles.bodyMedium,
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: _search,
                          onChanged: (v) {
                            setState(() {});
                            SharedPreferences.getInstance().then(
                              (p) => p.setString('rabbit_search', v),
                            );
                          },
                          decoration: const InputDecoration(
                            hintText: 'Search name, tag or breed',
                            prefixIcon: Icon(Icons.search),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            OutlinedButton.icon(
                              onPressed: _filters,
                              icon: const Icon(Icons.tune, size: 17),
                              label: Text(
                                _status?.displayName ??
                                    _gender?.shortName ??
                                    'Filters',
                              ),
                            ),
                            const SizedBox(width: 8),
                            OutlinedButton.icon(
                              onPressed: () =>
                                  setState(() => _ascending = !_ascending),
                              icon: const Icon(Icons.sort, size: 17),
                              label: Text(_ascending ? 'A–Z' : 'Z–A'),
                            ),
                            const Spacer(),
                            IconButton(
                              onPressed: () => setState(() => _grid = !_grid),
                              tooltip: _grid ? 'List view' : 'Grid view',
                              icon: Icon(
                                _grid
                                    ? Icons.view_list_outlined
                                    : Icons.grid_view_outlined,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                ),
                if (filtered.isEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        rabbits.isEmpty
                            ? 'No rabbits yet. Add your first rabbit above.'
                            : 'No rabbits match your search or filter.',
                        style: AppTextStyles.bodyMedium,
                      ),
                    ),
                  )
                else if (_grid)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    sliver: SliverGrid.builder(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                            mainAxisExtent: 210,
                          ),
                      itemCount: filtered.length,
                      itemBuilder: (_, i) =>
                          _RabbitCard(rabbit: filtered[i], grid: true),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    sliver: SliverList.separated(
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (_, i) =>
                          _RabbitCard(rabbit: filtered[i], grid: false),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

String rabbitPhoto(RabbitModel r) {
  if (r.photoUrl?.startsWith('assets/') == true) return r.photoUrl!;
  final breed = r.breed.toLowerCase();
  if (breed.contains('rex')) return 'assets/images/rabbit_rex.png';
  if (breed.contains('lop')) return 'assets/images/rabbit_lop.png';
  if (breed.contains('dutch')) return 'assets/images/rabbit_dutch.png';
  return 'assets/images/rabbit_white.png';
}

Widget rabbitPhotoImage(RabbitModel rabbit, {double? height, double? width}) {
  final fallback = Image.asset(
    rabbitPhoto(rabbit),
    height: height,
    width: width,
    fit: BoxFit.cover,
  );
  final url = rabbit.photoUrl;
  final storedPhoto = decodeRabbitPhoto(url);
  if (storedPhoto != null) {
    return Image.memory(storedPhoto, height: height, width: width,
      fit: BoxFit.cover, errorBuilder: (_, _, _) => fallback);
  }
  if (url != null &&
      (url.startsWith('https://') || url.startsWith('http://'))) {
    return Image.network(
      url,
      height: height,
      width: width,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => fallback,
    );
  }
  return fallback;
}

class _RabbitCard extends StatelessWidget {
  final RabbitModel rabbit;
  final bool grid;
  const _RabbitCard({required this.rabbit, required this.grid});

  @override
  Widget build(BuildContext context) {
    final photo = Hero(
      tag: 'rabbit-photo-${rabbit.id}',
      child: rabbitPhotoImage(rabbit, width: double.infinity),
    );
    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                rabbit.displayName,
                style: AppTextStyles.headlineSmall,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.primarySurface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                rabbit.status.displayName,
                style: const TextStyle(fontSize: 9, color: AppColors.primary),
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        Text(
          '${rabbit.breed} · ${rabbit.gender.shortName}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.bodySmall,
        ),
        Text(rabbit.earTag, style: AppTextStyles.labelSmall),
      ],
    );
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/rabbits/${rabbit.id}'),
        child: grid
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: photo),
                  Padding(padding: const EdgeInsets.all(10), child: info),
                ],
              )
            : Padding(
                padding: const EdgeInsets.all(8),
                child: Row(
                  children: [
                    SizedBox(
                      width: 78,
                      height: 78,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: photo,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: info),
                  ],
                ),
              ),
      ),
    );
  }
}
