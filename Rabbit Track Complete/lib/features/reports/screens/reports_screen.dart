import '../../../widgets/journal_app_bar.dart';
import 'package:animate_do/animate_do.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../models/feeding_model.dart';
import '../../../models/rabbit_model.dart';
import '../../../providers/farm_providers.dart';
import '../../../providers/rabbit_provider.dart';
import '../../../widgets/common_widgets.dart';

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  Future<void> _exportPdf(
    BuildContext context, {
    required String farmName,
    required String location,
    required int totalRabbits,
    required int bucks,
    required int does,
    required double totalRevenue,
    required double totalExpenses,
    required int totalLitters,
    required double survivalRate,
  }) async {
    final doc = pw.Document();
    final profit = totalRevenue - totalExpenses;

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (ctx) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              'Rabbit Track - Farm Report',
              style: pw.TextStyle(
                fontSize: 22,
                fontWeight: pw.FontWeight.bold,
                color: PdfColor.fromInt(0xFF1B4332),
              ),
            ),
            pw.SizedBox(height: 4),
            pw.Text('$farmName • $location'),
            pw.Text(
                'Generated: ${DateFormat('dd MMM yyyy, HH:mm').format(DateTime.now())}'),
            pw.Divider(height: 24),
            pw.Text('Herd Summary',
                style: pw.TextStyle(
                    fontSize: 15, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 8),
            pw.Text('Total Rabbits: $totalRabbits (Bucks: $bucks, Does: $does)'),
            pw.Text('Total Litters: $totalLitters'),
            pw.Text(
                'Kindling Survival Rate: ${survivalRate.toStringAsFixed(1)}%'),
            pw.SizedBox(height: 18),
            pw.Text('Financial Summary',
                style: pw.TextStyle(
                    fontSize: 15, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 8),
            pw.Text(
                'Total Revenue: ${AppUtils.formatCurrencyFull(totalRevenue)}'),
            pw.Text(
                'Total Expenses: ${AppUtils.formatCurrencyFull(totalExpenses)}'),
            pw.Text(
              'Net Profit: ${AppUtils.formatCurrencyFull(profit)}',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
          ],
        ),
      ),
    );

    await Printing.layoutPdf(
      onLayout: (_) async => doc.save(),
      name: 'rabbit_track_report.pdf',
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final farm = ref.watch(currentFarmProvider).valueOrNull;
    final rabbits = ref.watch(rabbitsStreamProvider).valueOrNull ?? [];
    final sales = ref.watch(salesStreamProvider).valueOrNull ?? [];
    final expenses = ref.watch(expensesStreamProvider).valueOrNull ?? [];
    final kindlings = ref.watch(kindlingsStreamProvider).valueOrNull ?? [];

    final totalRevenue = sales.fold<double>(0, (s, x) => s + x.totalPrice);
    final totalExpenses = expenses.fold<double>(0, (s, x) => s + x.amount);
    final netProfit = totalRevenue - totalExpenses;

    final totalKits = kindlings.fold<int>(0, (s, k) => s + k.totalKits);
    final liveKits = kindlings.fold<int>(0, (s, k) => s + k.liveKits);
    final survivalRate = totalKits == 0 ? 0.0 : (liveKits / totalKits) * 100;
    final avgLitter =
        kindlings.isEmpty ? 0.0 : totalKits / kindlings.length.toDouble();

    final bucks = rabbits.where((r) => r.gender == RabbitGender.male).length;
    final does = rabbits.where((r) => r.gender == RabbitGender.female).length;

    // Expense breakdown by category
    final Map<ExpenseCategory, double> byCategory = {};
    for (final e in expenses) {
      byCategory[e.category] = (byCategory[e.category] ?? 0) + e.amount;
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: journalAppBar(section: 'FARM INSIGHTS', subtitle: 'Herd and financial summaries.', 
        title: const Text('Farm Reports & Analytics'),
        actions: [
          IconButton(
            tooltip: 'Export PDF Report',
            icon: const Icon(Icons.picture_as_pdf_outlined),
            onPressed: () => _exportPdf(
              context,
              farmName: farm?.farmName ?? 'My Rabbit Farm',
              location: farm?.location ?? '',
              totalRabbits: rabbits.length,
              bucks: bucks,
              does: does,
              totalRevenue: totalRevenue,
              totalExpenses: totalExpenses,
              totalLitters: kindlings.length,
              survivalRate: survivalRate,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        children: [
          FadeInDown(
            duration: const Duration(milliseconds: 360),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1B4332), Color(0xFF2D6A4F)],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Net Farm Profit',
                          style: TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          AppUtils.formatCurrencyFull(netProfit),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Revenue ${AppUtils.formatCurrency(totalRevenue)} · Expenses ${AppUtils.formatCurrency(totalExpenses)}',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.primaryDark,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                    ),
                    onPressed: () => _exportPdf(
                      context,
                      farmName: farm?.farmName ?? 'My Rabbit Farm',
                      location: farm?.location ?? '',
                      totalRabbits: rabbits.length,
                      bucks: bucks,
                      does: does,
                      totalRevenue: totalRevenue,
                      totalExpenses: totalExpenses,
                      totalLitters: kindlings.length,
                      survivalRate: survivalRate,
                    ),
                    icon: const Icon(Icons.download_rounded, size: 18),
                    label: const Text('PDF'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          const SectionHeader(title: 'Breeding & Kindling KPIs'),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  label: 'Total Litters',
                  value: '${kindlings.length}',
                  icon: Icons.child_care_outlined,
                  color: AppColors.statusPregnant,
                  compact: true,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatCard(
                  label: 'Survival Rate',
                  value: '${survivalRate.toStringAsFixed(0)}%',
                  icon: Icons.favorite_outline,
                  color: AppColors.success,
                  compact: true,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatCard(
                  label: 'Avg Litter',
                  value: avgLitter.toStringAsFixed(1),
                  icon: Icons.groups_outlined,
                  color: AppColors.info,
                  compact: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),

          const SectionHeader(title: 'Expenses by Category'),
          const SizedBox(height: 10),
          if (byCategory.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Center(
                  child: Text('Record expenses to see category analytics.'),
                ),
              ),
            )
          else
            FadeInUp(
              duration: const Duration(milliseconds: 380),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 135,
                        height: 135,
                        child: PieChart(
                          PieChartData(
                            sections: byCategory.entries
                                .toList()
                                .asMap()
                                .entries
                                .map((entry) {
                              final color = AppColors.chartColors[
                                  entry.key % AppColors.chartColors.length];
                              return PieChartSectionData(
                                value: entry.value.value,
                                color: color,
                                radius: 44,
                                title: '',
                              );
                            }).toList(),
                            sectionsSpace: 2,
                            centerSpaceRadius: 24,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: byCategory.entries
                              .toList()
                              .asMap()
                              .entries
                              .map((entry) {
                            final color = AppColors.chartColors[
                                entry.key % AppColors.chartColors.length];
                            final cat = entry.value.key;
                            final amt = entry.value.value;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 7),
                              child: Row(
                                children: [
                                  Container(
                                    width: 9,
                                    height: 9,
                                    decoration: BoxDecoration(
                                      color: color,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      cat.displayName,
                                      style: AppTextStyles.bodySmall.copyWith(
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    AppUtils.formatCurrency(amt),
                                    style: AppTextStyles.bodySmall.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: color,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
