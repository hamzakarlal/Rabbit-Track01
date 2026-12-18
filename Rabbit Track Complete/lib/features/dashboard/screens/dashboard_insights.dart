import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/section_palette.dart';
import '../../../widgets/motion_card.dart';
import '../../../models/rabbit_model.dart';
import '../../../models/sale_model.dart';
import '../../../models/feeding_model.dart';
import '../../rabbits/screens/rabbits_list_screen.dart';

class DashboardInsights extends StatelessWidget {
  final List<RabbitModel> rabbits;
  final List<SaleModel> sales;
  final List<ExpenseModel> expenses;
  final int activeBreedings;
  const DashboardInsights({
    super.key,
    required this.rabbits,
    required this.sales,
    required this.expenses,
    required this.activeBreedings,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final revenue = sales.fold<double>(0, (total, s) => total + s.totalPrice);
    final spent = expenses.fold<double>(0, (total, e) => total + e.amount);
    final monthRevenue = sales
        .where(
          (s) => s.saleDate.year == now.year && s.saleDate.month == now.month,
        )
        .fold<double>(0, (total, s) => total + s.totalPrice);
    final monthSpent = expenses
        .where((e) => e.date.year == now.year && e.date.month == now.month)
        .fold<double>(0, (total, e) => total + e.amount);
    final money = NumberFormat.decimalPattern('en_PK');
    String currency(double amount) => 'PKR ${money.format(amount.round())}';
    final stats = [
      ('Total', rabbits.length, '/rabbits'),
      (
        'Bucks',
        rabbits.where((r) => r.gender == RabbitGender.male).length,
        '/rabbits?gender=male',
      ),
      (
        'Does',
        rabbits.where((r) => r.gender == RabbitGender.female).length,
        '/rabbits?gender=female',
      ),
      (
        'Pregnant',
        rabbits.where((r) => r.status == RabbitStatus.pregnant).length,
        '/rabbits?status=pregnant',
      ),
      (
        'Sick',
        rabbits.where((r) => r.status == RabbitStatus.sick).length,
        '/rabbits?status=sick',
      ),
      (
        'Sold',
        rabbits.where((r) => r.status == RabbitStatus.sold).length,
        '/rabbits?status=sold',
      ),
    ];
    final actions = [
      (Icons.add_circle_outline, 'Add rabbit', '/rabbits/add'),
      (Icons.favorite_border, 'Record breeding', '/breeding/add'),
      (Icons.child_care_outlined, 'Record kindling', '/kindling/add'),
      (Icons.health_and_safety_outlined, 'Health record', '/health/add'),
      (Icons.vaccines_outlined, 'Vaccination', '/vaccination/add'),
      (Icons.restaurant_outlined, 'Log feeding', '/feeding/add'),
      (Icons.receipt_long_outlined, 'Add expense', '/expenses/add'),
      (Icons.inventory_2_outlined, 'Add inventory', '/inventory/add'),
      (Icons.sell_outlined, 'Record sale', '/sales/add'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        MotionCard(
          color: SectionPalette.assistant.tint,
          onTap: () => context.go('/assistant'),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: SectionPalette.assistant.accent,
                  child: const Icon(
                    Icons.auto_awesome_rounded,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Farm assistants', style: AppTextStyles.titleLarge),
                      Text(
                        'Explore care, stock and finance insights',
                        style: AppTextStyles.bodySmall,
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_rounded,
                  color: SectionPalette.assistant
                      .forBrightness(Theme.of(context).brightness)
                      .accent,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),
        Text('Quick actions', style: AppTextStyles.headlineLarge),
        const SizedBox(height: 10),
        for (var i = 0; i < actions.length; i += 2)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                for (var j = i; j < i + 2; j++) ...[
                  if (j > i) const SizedBox(width: 8),
                  Expanded(
                    child: j < actions.length
                        ? _ActionTile(
                            icon: actions[j].$1,
                            title: actions[j].$2,
                            path: actions[j].$3,
                          )
                        : const SizedBox(),
                  ),
                ],
              ],
            ),
          ),
        const SizedBox(height: 16),
        MotionCard(
          color: SectionPalette.finance.tint,
          onTap: () => context.go('/finance'),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: SectionPalette.finance.accent,
                  child: const Icon(
                    Icons.account_balance_wallet_rounded,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Farm finances',
                        style: AppTextStyles.headlineMedium,
                      ),
                      Text(
                        'This month and all-time totals',
                        style: AppTextStyles.bodySmall,
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_rounded,
                  color: SectionPalette.finance
                      .forBrightness(Theme.of(context).brightness)
                      .accent,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            _FinanceTile(
              'Revenue',
              currency(monthRevenue),
              Icons.trending_up,
              '/sales',
            ),
            const SizedBox(width: 8),
            _FinanceTile(
              'Expenses',
              currency(monthSpent),
              Icons.receipt_long_outlined,
              '/expenses',
            ),
          ],
        ),
        const SizedBox(height: 8),
        _ActionTile(
          icon: Icons.account_balance_wallet_outlined,
          title: 'Net profit · ${currency(revenue - spent)}',
          path: '/reports',
        ),
        const SizedBox(height: 22),
        Text('Rabbit overview', style: AppTextStyles.headlineLarge),
        Text(
          '$activeBreedings active breeding records',
          style: AppTextStyles.bodySmall,
        ),
        const SizedBox(height: 10),
        for (var i = 0; i < stats.length; i += 3)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                for (var j = i; j < i + 3; j++) ...[
                  if (j > i) const SizedBox(width: 8),
                  Expanded(
                    child: _CountTile(
                      label: stats[j].$1,
                      count: stats[j].$2,
                      path: stats[j].$3,
                    ),
                  ),
                ],
              ],
            ),
          ),
        const SizedBox(height: 16),
        Text('Population by status', style: AppTextStyles.headlineLarge),
        const SizedBox(height: 10),
        _PopulationBreakdown(rabbits: rabbits),
        const SizedBox(height: 22),
        _HerdPreview(rabbits: rabbits),
      ],
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String title, path;
  const _ActionTile({
    required this.icon,
    required this.title,
    required this.path,
  });
  @override
  Widget build(BuildContext context) => MotionCard(
    color: SectionPalette.forPath(path).tint,
    onTap: () => context.push(path),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
      child: Row(
        children: [
          Icon(
            icon,
            size: 22,
            color: SectionPalette.forPath(path)
                .forBrightness(Theme.of(context).brightness)
                .accent,
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(title, style: AppTextStyles.titleLarge)),
        ],
      ),
    ),
  );
}

class _FinanceTile extends StatelessWidget {
  final String label, value, path;
  final IconData icon;
  const _FinanceTile(this.label, this.value, this.icon, this.path);
  @override
  Widget build(BuildContext context) => Expanded(
    child: MotionCard(
      color: label == 'Revenue'
          ? const Color(0xFFDCEDE0)
          : const Color(0xFFF8DED0),
      onTap: () => context.go(path),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              color: label == 'Revenue'
                  ? const Color(0xFF237553)
                  : const Color(0xFFB85A35),
              size: 24,
            ),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(value, style: AppTextStyles.headlineSmall),
            ),
            Text(label, style: AppTextStyles.bodySmall),
          ],
        ),
      ),
    ),
  );
}

class _CountTile extends StatelessWidget {
  final String label, path;
  final int count;
  const _CountTile({
    required this.label,
    required this.count,
    required this.path,
  });
  @override
  Widget build(BuildContext context) => Card(
    child: InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => context.go(path),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$count', style: AppTextStyles.headlineLarge),
            Text(label, style: AppTextStyles.bodySmall),
          ],
        ),
      ),
    ),
  );
}

class _PopulationBreakdown extends StatelessWidget {
  final List<RabbitModel> rabbits;
  const _PopulationBreakdown({required this.rabbits});
  @override
  Widget build(BuildContext context) {
    final counts = [
      for (final status in RabbitStatus.values)
        (status, rabbits.where((r) => r.status == status).length),
    ];
    const colors = [
      Color(0xFF52795D),
      Color(0xFF8C9C63),
      Color(0xFFB88B58),
      Color(0xFFAC6C5D),
      Color(0xFF627F91),
      Color(0xFF817D77),
      Color(0xFF96816C),
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (rabbits.isEmpty)
              Text('No rabbit records yet.', style: AppTextStyles.bodyMedium)
            else ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  height: 18,
                  child: Row(
                    children: [
                      for (var i = 0; i < counts.length; i++)
                        if (counts[i].$2 > 0)
                          Expanded(
                            flex: counts[i].$2,
                            child: ColoredBox(
                              color: colors[i],
                              child: const SizedBox.expand(),
                            ),
                          ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              for (var i = 0; i < counts.length; i++)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(radius: 6, backgroundColor: colors[i]),
                  title: Text(
                    counts[i].$1.displayName,
                    style: AppTextStyles.bodyMedium,
                  ),
                  trailing: Text(
                    '${counts[i].$2} · ${(100 * counts[i].$2 / rabbits.length).round()}%',
                  ),
                  onTap: () =>
                      context.go('/rabbits?status=${counts[i].$1.name}'),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _HerdPreview extends StatefulWidget {
  final List<RabbitModel> rabbits;
  const _HerdPreview({required this.rabbits});
  @override
  State<_HerdPreview> createState() => _HerdPreviewState();
}

class _HerdPreviewState extends State<_HerdPreview> {
  String query = '';
  @override
  Widget build(BuildContext context) {
    final filtered = widget.rabbits
        .where(
          (r) => '${r.displayName} ${r.earTag} ${r.breed}'
              .toLowerCase()
              .contains(query.toLowerCase()),
        )
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text('Herd preview', style: AppTextStyles.headlineLarge),
            ),
            TextButton(
              onPressed: () => context.go('/rabbits'),
              child: const Text('View all'),
            ),
          ],
        ),
        TextField(
          onChanged: (v) => setState(() => query = v.trim()),
          decoration: const InputDecoration(
            hintText: 'Search name, tag or breed',
            prefixIcon: Icon(Icons.search),
          ),
        ),
        const SizedBox(height: 8),
        if (filtered.isEmpty)
          Text('No matching rabbits.', style: AppTextStyles.bodyMedium),
        for (final rabbit in filtered.take(5)) ...[
          Card(
            child: ListTile(
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: rabbitPhotoImage(rabbit, width: 48, height: 48),
              ),
              title: Text(rabbit.displayName, style: AppTextStyles.titleLarge),
              subtitle: Text(
                '${rabbit.earTag} · ${rabbit.breed}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/rabbits/${rabbit.id}'),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}
