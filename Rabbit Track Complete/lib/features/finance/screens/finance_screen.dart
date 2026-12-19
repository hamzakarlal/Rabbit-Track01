import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/section_palette.dart';
import '../../../providers/farm_providers.dart';
import '../../../models/sale_model.dart';
import '../../../models/feeding_model.dart';
import '../../../widgets/journal_app_bar.dart';

class FinanceScreen extends ConsumerStatefulWidget {
  const FinanceScreen({super.key});
  @override
  ConsumerState<FinanceScreen> createState() => _FinanceScreenState();
}

class _FinanceScreenState extends ConsumerState<FinanceScreen> {
  int _months = 6;
  int? _selected;

  @override
  Widget build(BuildContext context) {
    final sales = ref.watch(salesStreamProvider);
    final expenses = ref.watch(expensesStreamProvider);
    return Scaffold(
      appBar: journalAppBar(
        section: 'FINANCES',
        title: const Text('Farm Finance'),
      ),
      body: sales.isLoading || expenses.isLoading
          ? const Center(child: CircularProgressIndicator())
          : sales.hasError || expenses.hasError
          ? const Center(child: Text('Finance records could not be loaded.'))
          : _content(sales.valueOrNull ?? [], expenses.valueOrNull ?? []),
    );
  }

  Widget _content(List<SaleModel> sales, List<ExpenseModel> expenses) {
    final now = DateTime.now();
    final months = [
      for (var i = _months - 1; i >= 0; i--) DateTime(now.year, now.month - i),
    ];
    final values = [
      for (final month in months)
        (
          sales
              .where(
                (s) =>
                    s.saleDate.year == month.year &&
                    s.saleDate.month == month.month,
              )
              .fold<double>(0, (sum, s) => sum + s.totalPrice),
          expenses
              .where(
                (e) => e.date.year == month.year && e.date.month == month.month,
              )
              .fold<double>(0, (sum, e) => sum + e.amount),
        ),
    ];
    final revenue = values.last.$1;
    final spent = values.last.$2;
    final maxValue = values.fold<double>(
      1,
      (max, v) => [max, v.$1, v.$2].reduce((a, b) => a > b ? a : b),
    );
    String money(double value) =>
        'PKR ${NumberFormat.decimalPattern('en_PK').format(value.round())}';
    const green = Color(0xFF237553);
    const rust = Color(0xFFB85A35);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF594018), Color(0xFF8E5B19)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Stack(
            children: [
              const Positioned(
                right: 0,
                top: 0,
                child: Icon(
                  Icons.account_balance_wallet_rounded,
                  size: 46,
                  color: Color(0x55FFFFFF),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'THIS MONTH · RECORDED NET',
                    style: TextStyle(
                      color: Color(0xFFF5DEAD),
                      fontSize: 11,
                      letterSpacing: 1.1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      money(revenue - spent),
                      style: AppTextStyles.headlineLarge.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Recorded sales less expenses',
                    style: TextStyle(color: Color(0xFFF5DEAD), fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _metric(
                'Sales',
                money(revenue),
                Icons.trending_up_rounded,
                green,
                '/sales',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _metric(
                'Expenses',
                money(spent),
                Icons.receipt_long_rounded,
                rust,
                '/expenses',
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: Text('CASH OVERVIEW', style: AppTextStyles.headlineMedium),
            ),
            DropdownButton<int>(
              value: _months,
              items: const [
                DropdownMenuItem(value: 6, child: Text('6 months')),
                DropdownMenuItem(value: 12, child: Text('12 months')),
              ],
              onChanged: (v) => setState(() {
                _months = v ?? 6;
                _selected = null;
              }),
            ),
          ],
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                SizedBox(
                  height: 160,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (var i = 0; i < months.length; i++)
                        Expanded(
                          child: InkWell(
                            onTap: () => setState(() => _selected = i),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Expanded(
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      for (final pair in [
                                        (values[i].$1, green),
                                        (values[i].$2, rust),
                                      ])
                                        Expanded(
                                          child: LayoutBuilder(
                                            builder: (context, constraints) => Align(
                                              alignment: Alignment.bottomCenter,
                                              child: TweenAnimationBuilder<double>(
                                                tween: Tween(begin: 0, end: 1),
                                                duration:
                                                    MediaQuery.of(context)
                                                        .disableAnimations
                                                    ? Duration.zero
                                                    : const Duration(
                                                        milliseconds: 650,
                                                      ),
                                                curve: Curves.easeOutCubic,
                                                builder:
                                                    (
                                                      context,
                                                      progress,
                                                      _,
                                                    ) => Container(
                                                      margin:
                                                          const EdgeInsets.symmetric(
                                                            horizontal: 1,
                                                          ),
                                                      height:
                                                          (pair.$1 /
                                                                  maxValue *
                                                                  constraints
                                                                      .maxHeight *
                                                                  progress)
                                                              .clamp(
                                                                0.0,
                                                                constraints
                                                                    .maxHeight,
                                                              ),
                                                      decoration: BoxDecoration(
                                                        color: pair.$2,
                                                        borderRadius:
                                                            const BorderRadius.vertical(
                                                              top:
                                                                  Radius.circular(
                                                                    4,
                                                                  ),
                                                            ),
                                                      ),
                                                    ),
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  DateFormat('MMM').format(months[i]),
                                  style: TextStyle(
                                    fontSize: _months == 12 ? 8 : 11,
                                    fontWeight: _selected == i
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                const Wrap(
                  spacing: 14,
                  children: [
                    _Legend(green, 'Sales'),
                    _Legend(rust, 'Expenses'),
                  ],
                ),
                if (_selected != null) ...[
                  const Divider(),
                  Text(
                    '${DateFormat('MMMM yyyy').format(months[_selected!])} · Sales ${money(values[_selected!].$1)} · Expenses ${money(values[_selected!].$2)}',
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text('FINANCE TOOLS', style: AppTextStyles.headlineMedium),
        for (final item in [
          (Icons.add_card_rounded, 'Record sale', '/sales/add'),
          (Icons.receipt_long_rounded, 'Add expense', '/expenses/add'),
          (Icons.bar_chart_rounded, 'Full farm reports', '/reports'),
          (Icons.auto_awesome_rounded, 'Open farm assistants', '/assistant'),
        ])
          Card(
            child: ListTile(
              leading: Icon(item.$1, color: SectionPalette.finance.accent),
              title: Text(item.$2),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(item.$3),
            ),
          ),
      ],
    );
  }

  Widget _metric(
    String title,
    String value,
    IconData icon,
    Color color,
    String path,
  ) => Card(
    child: InkWell(
      onTap: () => context.go(path),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(value, style: AppTextStyles.headlineSmall),
            ),
            Text(title, style: AppTextStyles.bodySmall),
          ],
        ),
      ),
    ),
  );
}

class _Legend extends StatelessWidget {
  final Color color;
  final String label;
  const _Legend(this.color, this.label);
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(Icons.circle, color: color, size: 10),
      const SizedBox(width: 4),
      Text(label),
    ],
  );
}
