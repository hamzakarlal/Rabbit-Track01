import '../../../widgets/journal_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../features/auth/providers/auth_provider.dart';
import '../../../models/rabbit_model.dart';
import '../../../models/sale_model.dart';
import '../../../providers/farm_providers.dart';
import '../../../providers/rabbit_provider.dart';
import '../../../widgets/common_widgets.dart';

class AddSaleScreen extends ConsumerStatefulWidget {
  const AddSaleScreen({super.key});

  @override
  ConsumerState<AddSaleScreen> createState() => _AddSaleScreenState();
}

class _AddSaleScreenState extends ConsumerState<AddSaleScreen> {
  final _formKey = GlobalKey<FormState>();
  final _customerCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();
  final _pricePerKgCtrl = TextEditingController();
  final _totalCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  RabbitModel? _selectedRabbit;
  SaleType _saleType = SaleType.individual;
  PaymentMethod _paymentMethod = PaymentMethod.cash;
  PaymentStatus _paymentStatus = PaymentStatus.paid;
  DateTime _saleDate = DateTime.now();
  bool _markRabbitSold = true;
  bool _loading = false;

  void _recalcTotal() {
    final w = double.tryParse(_weightCtrl.text.trim());
    final p = double.tryParse(_pricePerKgCtrl.text.trim());
    if (w != null && p != null && w > 0 && p > 0) {
      _totalCtrl.text = SaleModel.calculateTotalByWeight(w, p).toStringAsFixed(0);
    }
  }

  @override
  void dispose() {
    _customerCtrl.dispose();
    _phoneCtrl.dispose();
    _weightCtrl.dispose();
    _pricePerKgCtrl.dispose();
    _totalCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final farmId = ref.read(currentFarmIdProvider);
    if (farmId == null || farmId.isEmpty) return;

    setState(() => _loading = true);
    final total = double.parse(_totalCtrl.text.trim());
    final sale = SaleModel(
      id: '',
      farmId: farmId,
      rabbitId: _selectedRabbit?.id,
      rabbitTag: _selectedRabbit?.earTag,
      rabbitIds: _selectedRabbit != null ? [_selectedRabbit!.id] : [],
      rabbitTags: _selectedRabbit != null ? [_selectedRabbit!.earTag] : [],
      customerName: _customerCtrl.text.trim(),
      customerPhone:
          _phoneCtrl.text.trim().isEmpty ? null : _phoneCtrl.text.trim(),
      saleDate: _saleDate,
      weight: double.tryParse(_weightCtrl.text.trim()),
      pricePerKg: double.tryParse(_pricePerKgCtrl.text.trim()),
      totalPrice: total,
      saleType: _saleType,
      paymentMethod: _paymentMethod,
      paymentStatus: _paymentStatus,
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final id = await ref.read(saleNotifierProvider.notifier).addSale(sale);
    if (id != null && _selectedRabbit != null && _markRabbitSold) {
      await ref
          .read(rabbitCrudProvider.notifier)
          .updateStatus(_selectedRabbit!.id, RabbitStatus.sold);
    }
    if (mounted) {
      setState(() => _loading = false);
      if (id != null) {
        showSuccessSnackbar(context, 'Sale recorded!');
        Navigator.pop(context);
      } else {
        showErrorSnackbar(context, 'Failed to record sale.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final rabbits = (ref.watch(rabbitsStreamProvider).valueOrNull ?? [])
        .where((r) => r.status != RabbitStatus.sold && r.status != RabbitStatus.deceased)
        .toList();

    return Scaffold(
      appBar: journalAppBar(section: 'FINANCES', showBack: true, title: const Text('Record Sale')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<SaleType>(
              initialValue: _saleType,
              decoration: const InputDecoration(
                labelText: 'Sale Type',
                prefixIcon: Icon(Icons.sell_outlined),
              ),
              items: SaleType.values
                  .map((t) =>
                      DropdownMenuItem(value: t, child: Text(t.displayName)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _saleType = v);
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<RabbitModel?>(
              initialValue: _selectedRabbit,
              decoration: const InputDecoration(
                labelText: 'Select Rabbit (optional)',
                prefixIcon: Icon(Icons.pets_outlined),
              ),
              items: [
                const DropdownMenuItem<RabbitModel?>(
                  value: null,
                  child: Text('None / Bulk / Kits'),
                ),
                ...rabbits.map(
                  (r) => DropdownMenuItem<RabbitModel?>(
                    value: r,
                    child: Text('${r.earTag} - ${r.displayName}'),
                  ),
                ),
              ],
              onChanged: (v) => setState(() => _selectedRabbit = v),
            ),
            if (_selectedRabbit != null)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Mark selected rabbit as Sold'),
                value: _markRabbitSold,
                onChanged: (v) => setState(() => _markRabbitSold = v),
              ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _customerCtrl,
              decoration: const InputDecoration(
                labelText: 'Customer Name *',
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Customer Phone',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _weightCtrl,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => _recalcTotal(),
                    decoration: const InputDecoration(
                      labelText: 'Weight (kg)',
                      prefixIcon: Icon(Icons.monitor_weight_outlined),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _pricePerKgCtrl,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => _recalcTotal(),
                    decoration: const InputDecoration(
                      labelText: 'Rate / kg (PKR)',
                      prefixIcon: Icon(Icons.price_change_outlined),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _totalCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Total Price (PKR) *',
                prefixIcon: Icon(Icons.payments_outlined),
              ),
              validator: (v) {
                final val = double.tryParse(v ?? '');
                if (val == null || val <= 0) return 'Enter total price';
                return null;
              },
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<PaymentMethod>(
                    initialValue: _paymentMethod,
                    decoration: const InputDecoration(labelText: 'Method'),
                    items: PaymentMethod.values
                        .map((m) => DropdownMenuItem(
                            value: m, child: Text(m.displayName)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _paymentMethod = v);
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonFormField<PaymentStatus>(
                    initialValue: _paymentStatus,
                    decoration: const InputDecoration(labelText: 'Status'),
                    items: PaymentStatus.values
                        .map((s) => DropdownMenuItem(
                            value: s, child: Text(s.displayName)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _paymentStatus = v);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_today_outlined),
              title: const Text('Sale Date'),
              subtitle: Text(DateFormat('dd MMM yyyy').format(_saleDate)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () async {
                final d = await showDatePicker(
                  context: context,
                  initialDate: _saleDate,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );
                if (d != null) setState(() => _saleDate = d);
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notesCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Notes',
                prefixIcon: Icon(Icons.notes_outlined),
              ),
            ),
            const SizedBox(height: 24),
            LoadingButton(
              isLoading: _loading,
              label: 'Save Sale',
              icon: Icons.check_circle_outline,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
