import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../../models/rabbit_model.dart';
import '../../../providers/rabbit_provider.dart';
import '../../../features/auth/providers/auth_provider.dart';

class AddRabbitScreen extends ConsumerStatefulWidget {
  final String? parentId;
  final RabbitModel? existingRabbit;
  const AddRabbitScreen({super.key, this.parentId, this.existingRabbit});

  @override
  ConsumerState<AddRabbitScreen> createState() => _AddRabbitScreenState();
}

class _AddRabbitScreenState extends ConsumerState<AddRabbitScreen> {
  final _formKey = GlobalKey<FormState>();
  final _earTagCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _breedCtrl = TextEditingController();
  final _colorCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();
  final _cageCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  RabbitGender _gender = RabbitGender.male;
  DateTime _dob = DateTime.now().subtract(const Duration(days: 90));
  bool _loading = false;
  Uint8List? _photoBytes;
  String? _photoName;
  String? _photoUrl;

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final file = await ImagePicker().pickImage(source: source, maxWidth: 1600, maxHeight: 1600, imageQuality: 85);
      if (file == null) return;
      if (await file.length() > 8 * 1024 * 1024) {
        throw const FormatException('Please choose a photo under 8 MB.');
      }
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() {
        _photoBytes = bytes;
        _photoName = file.name;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(e is FormatException ? e.message : 'Could not select a photo.'),
      ));
    }
  }

  Future<void> _choosePhoto() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(leading: const Icon(Icons.photo_library_outlined), title: const Text('Choose from gallery'), onTap: () => Navigator.pop(context, ImageSource.gallery)),
          ListTile(leading: const Icon(Icons.camera_alt_outlined), title: const Text('Take a photo'), onTap: () => Navigator.pop(context, ImageSource.camera)),
        ],
      )),
    );
    if (source != null && mounted) await _pickPhoto(source);
  }

  @override
  void initState() {
    super.initState();
    final r = widget.existingRabbit;
    if (r != null) {
      _photoUrl = r.photoUrl;
      _earTagCtrl.text = r.earTag; _nameCtrl.text = r.name ?? '';
      _breedCtrl.text = r.breed; _colorCtrl.text = r.color ?? '';
      _weightCtrl.text = r.weight?.toString() ?? ''; _cageCtrl.text = r.cageNumber ?? '';
      _notesCtrl.text = r.notes ?? ''; _gender = r.gender; _dob = r.dateOfBirth;
    }
  }

  @override
  void dispose() {
    _earTagCtrl.dispose();
    _nameCtrl.dispose();
    _breedCtrl.dispose();
    _colorCtrl.dispose();
    _weightCtrl.dispose();
    _cageCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _dob,
      firstDate: DateTime(2015),
      lastDate: DateTime.now(),
    );
    if (d != null) setState(() => _dob = d);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final farmId = ref.read(currentFarmIdProvider);
    if (farmId == null) {
      setState(() => _loading = false);
      return;
    }
    if (_photoBytes != null) {
      try {
        final name = (_photoName ?? '').toLowerCase();
        final extension = name.endsWith('.png') ? 'png' : name.endsWith('.webp') ? 'webp' : 'jpg';
        final contentType = extension == 'jpg' ? 'image/jpeg' : 'image/$extension';
        final rabbitFolder = widget.existingRabbit?.id ?? const Uuid().v4();
        final photo = FirebaseStorage.instance.ref().child('farms/$farmId/rabbits/$rabbitFolder/${const Uuid().v4()}.$extension');
        await photo.putData(_photoBytes!, SettableMetadata(contentType: contentType));
        _photoUrl = await photo.getDownloadURL();
        _photoBytes = null;
      } catch (_) {
        if (!mounted) return;
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Photo upload failed. Please try again.')));
        return;
      }
    }
    final old = widget.existingRabbit;
    final rabbit = RabbitModel(
      id: old?.id ?? '',
      farmId: farmId,
      earTag: _earTagCtrl.text.trim(),
      name: _nameCtrl.text.trim().isEmpty ? null : _nameCtrl.text.trim(),
      gender: _gender,
      breed: _breedCtrl.text.trim(),
      color: _colorCtrl.text.trim().isEmpty ? null : _colorCtrl.text.trim(),
      dateOfBirth: _dob,
      weight: double.tryParse(_weightCtrl.text),
      status: old?.status ?? RabbitStatus.active,
      photoUrl: _photoUrl,
      cageNumber: _cageCtrl.text.trim().isEmpty ? null : _cageCtrl.text.trim(),
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      createdAt: old?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
    );
    final result = old == null
        ? await ref.read(rabbitCrudProvider.notifier).addRabbit(rabbit)
        : (await ref.read(rabbitCrudProvider.notifier).updateRabbit(rabbit) ? old.id : null);
    if (mounted) {
      if (result != null && old != null) ref.invalidate(rabbitDetailProvider(old.id));
      if (result != null) ref.invalidate(rabbitsStreamProvider);
      setState(() => _loading = false);
      if (result == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not save rabbit. Please try again.')));
      } else { Navigator.pop(context); }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.existingRabbit == null ? 'Add Rabbit' : 'Edit Rabbit')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(child: Column(children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(width: 150, height: 120, child: _photoBytes != null
                    ? Image.memory(_photoBytes!, fit: BoxFit.cover)
                    : _photoUrl != null && _photoUrl!.startsWith('https://')
                        ? Image.network(_photoUrl!, fit: BoxFit.cover, errorBuilder: (_, _, _) => const Icon(Icons.pets, size: 48))
                        : _photoUrl != null && _photoUrl!.startsWith('assets/')
                            ? Image.asset(_photoUrl!, fit: BoxFit.cover)
                            : const Icon(Icons.add_a_photo_outlined, size: 48)),
              ),
              TextButton.icon(onPressed: _loading ? null : _choosePhoto, icon: const Icon(Icons.add_a_photo_outlined), label: Text(_photoBytes != null || _photoUrl != null ? 'Change rabbit photo' : 'Add rabbit photo')),
              if (_photoBytes != null || _photoUrl != null)
                TextButton(onPressed: _loading ? null : () => setState(() { _photoBytes = null; _photoName = null; _photoUrl = null; }), child: const Text('Remove photo')),
            ])),
            const SizedBox(height: 12),
            TextFormField(
              controller: _earTagCtrl,
              decoration: const InputDecoration(
                  labelText: 'Ear Tag *', prefixIcon: Icon(Icons.tag)),
              validator: (v) =>
                  v == null || v.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                  labelText: 'Name (optional)',
                  prefixIcon: Icon(Icons.pets_outlined)),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<RabbitGender>(
              initialValue: _gender,
              decoration: const InputDecoration(
                  labelText: 'Gender', prefixIcon: Icon(Icons.wc)),
              items: RabbitGender.values
                  .map((g) => DropdownMenuItem(
                      value: g, child: Text(g.displayName)))
                  .toList(),
              onChanged: (v) => setState(() => _gender = v!),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _breedCtrl,
              decoration: const InputDecoration(
                  labelText: 'Breed *',
                  prefixIcon: Icon(Icons.category_outlined)),
              validator: (v) =>
                  v == null || v.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_today_outlined),
              title: const Text('Date of Birth'),
              subtitle:
                  Text(DateFormat('dd MMM yyyy').format(_dob)),
              trailing: const Icon(Icons.chevron_right),
              onTap: _pickDate,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _colorCtrl,
              decoration: const InputDecoration(
                  labelText: 'Color',
                  prefixIcon: Icon(Icons.color_lens_outlined)),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _weightCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                  labelText: 'Weight (kg)',
                  prefixIcon: Icon(Icons.monitor_weight_outlined)),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _cageCtrl,
              decoration: const InputDecoration(
                  labelText: 'Cage Number',
                  prefixIcon: Icon(Icons.grid_4x4)),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notesCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                  labelText: 'Notes',
                  prefixIcon: Icon(Icons.notes_outlined)),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _loading ? null : _save,
              child: _loading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : Text(widget.existingRabbit == null ? 'Save Rabbit' : 'Update Rabbit'),
            ),
          ],
        ),
      ),
    );
  }
}
