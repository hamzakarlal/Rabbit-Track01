import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/section_palette.dart';
import '../../../models/inventory_model.dart';
import '../../../models/rabbit_model.dart';
import '../../../providers/farm_providers.dart';
import '../../../providers/rabbit_provider.dart';
import '../../../widgets/journal_app_bar.dart';

class FarmAssistantsScreen extends ConsumerStatefulWidget {
  const FarmAssistantsScreen({super.key});
  @override
  ConsumerState<FarmAssistantsScreen> createState() =>
      _FarmAssistantsScreenState();
}

class _FarmAssistantsScreenState extends ConsumerState<FarmAssistantsScreen> {
  int? _answer;
  String? _question;
  final _input = TextEditingController();

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _ask(String question) {
    final q = question.toLowerCase();
    final index =
        q.contains(RegExp(r'financ|profit|revenue|expense|money|sale'))
        ? 0
        : q.contains(RegExp(r'stock|inventory|supply|supplies|feed'))
        ? 1
        : q.contains(RegExp(r'breed|kindl|pregnan'))
        ? 3
        : q.contains(RegExp(r'health|sick|vaccin|care|rabbit'))
        ? 2
        : -1;
    setState(() {
      _question = question;
      _answer = index;
      _input.clear();
    });
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final sales = ref.watch(salesStreamProvider);
    final expenses = ref.watch(expensesStreamProvider);
    final stock = ref.watch(inventoryStreamProvider);
    final rabbits = ref.watch(rabbitsStreamProvider);
    final vaccines = ref.watch(upcomingVaccinationsStreamProvider);
    final breeding = ref.watch(activeBreedingsStreamProvider);
    final states = [sales, expenses, stock, rabbits, vaccines, breeding];
    final loading = states.any((s) => s.isLoading);
    final error = states.any((s) => s.hasError);
    final month = DateTime.now();
    final revenue = (sales.valueOrNull ?? [])
        .where(
          (s) =>
              s.saleDate.year == month.year && s.saleDate.month == month.month,
        )
        .fold<double>(0, (a, s) => a + s.totalPrice);
    final spent = (expenses.valueOrNull ?? [])
        .where((e) => e.date.year == month.year && e.date.month == month.month)
        .fold<double>(0, (a, e) => a + e.amount);
    final low = (stock.valueOrNull ?? [])
        .where((i) => i.stockStatus != StockStatus.inStock)
        .toList();
    final sick = (rabbits.valueOrNull ?? [])
        .where((r) => r.status == RabbitStatus.sick)
        .length;
    final due = (breeding.valueOrNull ?? [])
        .where((b) => b.isOverdue || b.daysUntilKindling <= 7)
        .length;
    final money = NumberFormat.decimalPattern('en_PK');
    final agents = [
      (
        Icons.account_balance_wallet_rounded,
        'Finance assistant',
        'Show my finances',
        'This month’s recorded net is PKR ${money.format((revenue - spent).round())}. Review sales and expenses for details.',
        '/finance',
      ),
      (
        Icons.inventory_2_rounded,
        'Stock assistant',
        'What stock is low?',
        low.isEmpty
            ? 'No inventory items are currently marked low or out of stock.'
            : '${low.length} items need review: ${low.map((i) => i.name).join(', ')}.',
        '/inventory',
      ),
      (
        Icons.health_and_safety_rounded,
        'Care assistant',
        'What needs care?',
        '$sick rabbits are marked sick and ${(vaccines.valueOrNull ?? []).length} vaccinations are upcoming. Review the care records.',
        '/health',
      ),
      (
        Icons.favorite_rounded,
        'Breeding assistant',
        'What breeding is due?',
        '$due active breeding records are overdue or due within seven days. Review expected dates in the breeding register.',
        '/breeding',
      ),
    ];
    return Scaffold(
      appBar: journalAppBar(
        section: 'FARM ASSISTANTS',
        title: const Text('Farm Assistants'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF194B58), Color(0xFF347B88)],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              children: [
                Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 34),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Farm assistants\nLocal insights from your farm records',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'These assistants use built-in rules. They do not send records to an AI service or change your data.',
            style: AppTextStyles.bodySmall,
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _input,
            decoration: InputDecoration(
              hintText: 'Ask about finance, stock, care or breeding',
              suffixIcon: IconButton(
                tooltip: 'Ask',
                icon: const Icon(Icons.send_rounded),
                onPressed: () {
                  if (_input.text.trim().isNotEmpty) _ask(_input.text.trim());
                },
              ),
            ),
            onSubmitted: (v) {
              if (v.trim().isNotEmpty) _ask(v.trim());
            },
          ),
          if (_question != null) ...[
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_question!, style: AppTextStyles.titleLarge),
                    const SizedBox(height: 6),
                    Text(
                      _answer == -1
                          ? 'Try asking about finances, stock, care or breeding.'
                          : loading
                          ? 'Loading farm records…'
                          : error
                          ? 'Some farm records could not be loaded. Try again later.'
                          : agents[_answer!].$4,
                    ),
                    if (_answer != null && _answer! >= 0 && !loading && !error)
                      TextButton(
                        onPressed: () => context.go(agents[_answer!].$5),
                        child: const Text('Open records'),
                      ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 18),
          for (var i = 0; i < agents.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: SectionPalette.assistant.tint,
                    child: Icon(
                      agents[i].$1,
                      color: SectionPalette.assistant.accent,
                    ),
                  ),
                  title: Text(agents[i].$2),
                  subtitle: Text(agents[i].$3),
                  trailing: const Icon(Icons.arrow_forward_rounded),
                  onTap: () => _ask(agents[i].$3),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
