import '../../../widgets/journal_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_constants.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../models/health_model.dart';
import '../../../models/rabbit_model.dart';
import '../../../providers/farm_providers.dart';
import '../../../providers/rabbit_provider.dart';
import '../../../widgets/common_widgets.dart';

class AddVaccinationScreen extends ConsumerStatefulWidget {
  const AddVaccinationScreen({super.key});

  @override
  ConsumerState<AddVaccinationScreen> createState() =>
      _AddVaccinationScreenState();
}

class _AddVaccinationScreenState extends ConsumerState<AddVaccinationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _customVaccineCtrl = TextEditingController();
  final _doseCtrl = TextEditingController(text: '0.5 ml SC');
  final _vetCtrl = TextEditingController();
  final _batchCtrl = TextEditingController();
  final _costCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  RabbitModel? _selectedRabbit;
  String _selectedVaccine = AppConstants.commonVaccines.first;
  DateTime _administeredDate = DateTime.now();
  DateTime _nextDueDate = DateTime.now().add(const Duration(days: 180));
  bool _isAlreadyCompleted = false;
  bool _loading = false;

  @override
  void dispose() {
    _customVaccineCtrl.dispose();
    _doseCtrl.dispose();
    _vetCtrl.dispose();
    _batchCtrl.dispose();
    _costCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isAdministered}) async {
    final initial = isAdministered ? _administeredDate : _nextDueDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2032),
    );
    if (picked != null) {
      setState(() {
        if (isAdministered) {
          _administeredDate = picked;
        } else {
          _nextDueDate = picked;
        }
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedRabbit == null) {
      showErrorSnackbar(context, 'Please select a rabbit.');
      return;
    }
    final farmId = ref.read(currentFarmIdProvider);
    if (farmId == null || farmId.isEmpty) return;

    setState(() => _loading = true);
    final vaccineName = _selectedVaccine == 'Other'
        ? _customVaccineCtrl.text.trim()
        : _selectedVaccine;
    final baseNotes = _notesCtrl.text.trim();
    final notes = _isAlreadyCompleted
        ? (baseNotes.isEmpty ? '[COMPLETED]' : '[COMPLETED] $baseNotes')
        : (baseNotes.isEmpty ? null : baseNotes);

    final model = VaccinationModel(
      id: '',
      farmId: farmId,
      rabbitId: _selectedRabbit!.id,
      rabbitTag: _selectedRabbit!.earTag,
      vaccineName: vaccineName,
      dateAdministered: _administeredDate,
      nextVaccinationDate: _nextDueDate,
      dose: _doseCtrl.text.trim().isEmpty ? null : _doseCtrl.text.trim(),
      veterinarian:
          _vetCtrl.text.trim().isEmpty ? null : _vetCtrl.text.trim(),
      batchNumber:
          _batchCtrl.text.trim().isEmpty ? null : _batchCtrl.text.trim(),
      cost: double.tryParse(_costCtrl.text.trim()),
      notes: notes,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final id =
        await ref.read(healthNotifierProvider.notifier).addVaccination(model);
    if (mounted) {
      setState(() => _loading = false);
      if (id != null) {
        showSuccessSnackbar(context, 'Vaccination saved for ${_selectedRabbit!.displayName}!');
        Navigator.pop(context);
      } else {
        showErrorSnackbar(context, 'Could not save vaccination.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final rabbits = ref.watch(rabbitsStreamProvider).valueOrNull ?? [];

    return Scaffold(
      appBar: journalAppBar(section: 'ANIMAL CARE', showBack: true, title: const Text('Schedule Vaccination')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<RabbitModel>(
              initialValue: _selectedRabbit,
              decoration: const InputDecoration(
                labelText: 'Select Rabbit *',
                prefixIcon: Icon(Icons.pets_outlined),
              ),
              items: rabbits
                  .map(
                    (r) => DropdownMenuItem(
                      value: r,
                      child: Text('${r.earTag} - ${r.displayName}'),
                    ),
                  )
                  .toList(),
              onChanged: (v) => setState(() => _selectedRabbit = v),
              validator: (v) => v == null ? 'Please select a rabbit' : null,
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _selectedVaccine,
              decoration: const InputDecoration(
                labelText: 'Vaccine Type *',
                prefixIcon: Icon(Icons.vaccines_outlined),
              ),
              items: AppConstants.commonVaccines
                  .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _selectedVaccine = v);
              },
            ),
            if (_selectedVaccine == 'Other') ...[
              const SizedBox(height: 12),
              TextFormField(
                controller: _customVaccineCtrl,
                decoration: const InputDecoration(
                  labelText: 'Custom Vaccine Name *',
                  prefixIcon: Icon(Icons.medication_outlined),
                ),
                validator: (v) => (_selectedVaccine == 'Other' &&
                        (v == null || v.trim().isEmpty))
                    ? 'Enter vaccine name'
                    : null,
              ),
            ],
            const SizedBox(height: 14),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Already Administered (Completed)'),
              subtitle: const Text('Turn off for upcoming scheduled boosters'),
              value: _isAlreadyCompleted,
              onChanged: (val) => setState(() => _isAlreadyCompleted = val),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event_available_outlined),
              title: const Text('Date Administered'),
              subtitle:
                  Text(DateFormat('dd MMM yyyy').format(_administeredDate)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _pickDate(isAdministered: true),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event_note_outlined),
              title: const Text('Next Due / Booster Date'),
              subtitle: Text(DateFormat('dd MMM yyyy').format(_nextDueDate)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _pickDate(isAdministered: false),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _doseCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Dose',
                      prefixIcon: Icon(Icons.science_outlined),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _costCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Cost (PKR)',
                      prefixIcon: Icon(Icons.payments_outlined),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _vetCtrl,
              decoration: const InputDecoration(
                labelText: 'Veterinarian',
                prefixIcon: Icon(Icons.person_outline),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _batchCtrl,
              decoration: const InputDecoration(
                labelText: 'Batch Number',
                prefixIcon: Icon(Icons.qr_code_2_outlined),
              ),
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
              label: 'Save Vaccination',
              icon: Icons.check_circle_outline,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
