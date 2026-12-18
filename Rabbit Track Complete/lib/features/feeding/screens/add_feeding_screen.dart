import '../../../widgets/journal_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../models/feeding_model.dart';
import '../../../providers/farm_providers.dart';
import '../../../widgets/common_widgets.dart';

class AddFeedingScreen extends ConsumerStatefulWidget {
  const AddFeedingScreen({super.key});

  @override
  ConsumerState<AddFeedingScreen> createState() => _AddFeedingScreenState();
}

class _AddFeedingScreenState extends ConsumerState<AddFeedingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _qtyCtrl = TextEditingController(text: '5');
  final _costPerUnitCtrl = TextEditingController(text: '150');
  final _groupCtrl = TextEditingController(text: 'All Active Herd');
  final _rabbitsCountCtrl = TextEditingController(text: '6');
  final _notesCtrl = TextEditingController();

  FeedType _feedType = FeedType.pellets;
  String _unit = AppConstants.feedUnits.first;
  DateTime _date = DateTime.now();
  bool _loading = false;

  double get _totalCost {
    final q = double.tryParse(_qtyCtrl.text) ?? 0;
    final c = double.tryParse(_costPerUnitCtrl.text) ?? 0;
    return FeedingModel.calculateTotalCost(q, c);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _qtyCtrl.dispose();
    _costPerUnitCtrl.dispose();
    _groupCtrl.dispose();
    _rabbitsCountCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final farmId = ref.read(currentFarmIdProvider);
    if (farmId == null || farmId.isEmpty) return;

    setState(() => _loading = true);
    final qty = double.parse(_qtyCtrl.text.trim());
    final cpu = double.tryParse(_costPerUnitCtrl.text.trim()) ?? 0;

    final feeding = FeedingModel(
      id: '',
      farmId: farmId,
      feedType: _feedType,
      feedName: _nameCtrl.text.trim().isEmpty
          ? _feedType.displayName
          : _nameCtrl.text.trim(),
      quantity: qty,
      unit: _unit,
      costPerUnit: cpu,
      totalCost: FeedingModel.calculateTotalCost(qty, cpu),
      feedingDate: _date,
      numberOfRabbits: int.tryParse(_rabbitsCountCtrl.text.trim()),
      group: _groupCtrl.text.trim().isEmpty ? null : _groupCtrl.text.trim(),
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final id =
        await ref.read(feedingNotifierProvider.notifier).addFeeding(feeding);
    if (mounted) {
      setState(() => _loading = false);
      if (id != null) {
        showSuccessSnackbar(context, 'Feeding log saved!');
        Navigator.pop(context);
      } else {
        showErrorSnackbar(context, 'Failed to save feeding log.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: journalAppBar(section: 'ANIMAL CARE', showBack: true, title: const Text('Record Feeding')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<FeedType>(
              initialValue: _feedType,
              decoration: const InputDecoration(
                labelText: 'Feed Category *',
                prefixIcon: Icon(Icons.restaurant_outlined),
              ),
              items: FeedType.values
                  .map((t) =>
                      DropdownMenuItem(value: t, child: Text(t.displayName)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _feedType = v);
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Feed Name',
                hintText: 'e.g. Timothy Hay / Grower Pellets',
                prefixIcon: Icon(Icons.grass),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: _qtyCtrl,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      labelText: 'Quantity *',
                      prefixIcon: Icon(Icons.scale_outlined),
                    ),
                    validator: (v) {
                      final val = double.tryParse(v ?? '');
                      if (val == null || val <= 0) return 'Invalid qty';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _unit,
                    decoration: const InputDecoration(labelText: 'Unit'),
                    items: AppConstants.feedUnits
                        .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _unit = v);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _costPerUnitCtrl,
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Cost per Unit (PKR)',
                prefixIcon: Icon(Icons.payments_outlined),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.primarySurface,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Calculated Total Cost',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    AppUtils.formatCurrencyFull(_totalCost),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_today_outlined),
              title: const Text('Feeding Date'),
              subtitle: Text(DateFormat('dd MMM yyyy').format(_date)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () async {
                final d = await showDatePicker(
                  context: context,
                  initialDate: _date,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );
                if (d != null) setState(() => _date = d);
              },
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: _groupCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Group / Section',
                      prefixIcon: Icon(Icons.groups_outlined),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _rabbitsCountCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Rabbits'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notesCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Notes',
                prefixIcon: Icon(Icons.notes_outlined),
              ),
            ),
            const SizedBox(height: 24),
            LoadingButton(
              isLoading: _loading,
              label: 'Save Feeding Log',
              icon: Icons.check_circle_outline,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
