import '../../../widgets/journal_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../widgets/common_widgets.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _farmNameCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  bool _initialized = false;
  bool _saving = false;

  @override
  void dispose() {
    _fullNameCtrl.dispose();
    _phoneCtrl.dispose();
    _farmNameCtrl.dispose();
    _locationCtrl.dispose();
    _contactCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  void _populateOnce() {
    if (_initialized) return;
    final user = ref.read(currentUserProvider).valueOrNull;
    final farm = ref.read(currentFarmProvider).valueOrNull;
    if (user != null) {
      _fullNameCtrl.text = user.fullName;
      _phoneCtrl.text = user.phoneNumber;
    }
    if (farm != null) {
      _farmNameCtrl.text = farm.farmName;
      _locationCtrl.text = farm.location;
      _contactCtrl.text = farm.contactNumber ?? '';
      _descCtrl.text = farm.description ?? '';
    }
    if (user != null || farm != null) {
      _initialized = true;
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final user = ref.read(currentUserProvider).valueOrNull;
    final farm = ref.read(currentFarmProvider).valueOrNull;
    if (user == null) return;

    setState(() => _saving = true);
    try {
      await ref.read(authRepositoryProvider).updateUserDocument(
            user.copyWith(
              fullName: _fullNameCtrl.text.trim(),
              phoneNumber: _phoneCtrl.text.trim(),
              updatedAt: DateTime.now(),
            ),
          );
      if (farm != null) {
        await ref.read(farmRepositoryProvider).updateFarm(
              farm.copyWith(
                farmName: _farmNameCtrl.text.trim(),
                location: _locationCtrl.text.trim(),
                contactNumber: _contactCtrl.text.trim().isEmpty
                    ? null
                    : _contactCtrl.text.trim(),
                description: _descCtrl.text.trim().isEmpty
                    ? null
                    : _descCtrl.text.trim(),
                updatedAt: DateTime.now(),
              ),
            );
      }
      if (mounted) {
        showSuccessSnackbar(context, 'Profile & farm details updated!');
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        showErrorSnackbar(context, 'Update failed: $e');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    _populateOnce();

    return Scaffold(
      appBar: journalAppBar(section: 'OWNER SETTINGS', showBack: true, title: const Text('Edit Profile & Farm')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('OWNER DETAILS',
                style: AppTextStyles.headlineSmall
                    .copyWith(color: AppColors.primary)),
            const SizedBox(height: 12),
            TextFormField(
              controller: _fullNameCtrl,
              decoration: const InputDecoration(
                labelText: 'Full Name *',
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
                labelText: 'Phone Number',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
            ),
            const SizedBox(height: 24),
            Text('FARM DETAILS',
                style: AppTextStyles.headlineSmall
                    .copyWith(color: AppColors.primary)),
            const SizedBox(height: 12),
            TextFormField(
              controller: _farmNameCtrl,
              decoration: const InputDecoration(
                labelText: 'Farm Name *',
                prefixIcon: Icon(Icons.home_work_outlined),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _locationCtrl,
              decoration: const InputDecoration(
                labelText: 'Location *',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _contactCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Farm Contact Number',
                prefixIcon: Icon(Icons.call_outlined),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Farm Description',
                prefixIcon: Icon(Icons.notes_outlined),
              ),
            ),
            const SizedBox(height: 28),
            LoadingButton(
              isLoading: _saving,
              label: 'Save Changes',
              icon: Icons.save_outlined,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
