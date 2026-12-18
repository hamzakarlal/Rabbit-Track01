import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/rabbit.dart';
import '../theme/a2_theme.dart';

class AddRabbitScreen extends StatefulWidget {
  const AddRabbitScreen({super.key, this.existingTagNumbers = const []});

  final List<String> existingTagNumbers;

  @override
  State<AddRabbitScreen> createState() => _AddRabbitScreenState();
}

class _AddRabbitScreenState extends State<AddRabbitScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _tagController = TextEditingController();
  final _cageController = TextEditingController();
  final _dobController = TextEditingController();

  String _selectedBreed = 'New Zealand White';
  String _selectedGender = 'Male';

  static const List<String> _breeds = [
    'New Zealand White',
    'Dutch',
    'Rex',
    'Lop',
    'Californian',
    'Angora',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _tagController.dispose();
    _cageController.dispose();
    _dobController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 120)),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: A2Colors.primaryMedium,
              onPrimary: Colors.white,
              onSurface: A2Colors.textDark,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _dobController.text = DateFormat('dd MMM yyyy').format(picked);
      });
    }
  }

  void _saveRabbit() {
    if (!_formKey.currentState!.validate()) return;

    final newRabbit = Rabbit(
      name: _nameController.text.trim(),
      tagNumber: _tagController.text.trim().toUpperCase(),
      breed: _selectedBreed,
      gender: _selectedGender,
      cageNumber: _cageController.text.trim(),
      dateOfBirth: _dobController.text.trim(),
      imagePath: 'assets/images/rabbit_white.png',
    );

    Navigator.pop(context, newRabbit);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add New Rabbit'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Stack(
                  children: [
                    Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        color: A2Colors.surfaceGreen,
                        shape: BoxShape.circle,
                        border: Border.all(color: A2Colors.border, width: 2),
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          'assets/images/logo.png',
                          width: 84,
                          height: 84,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: GestureDetector(
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Photo selector opened'),
                              duration: Duration(seconds: 1),
                            ),
                          );
                        },
                        child: const CircleAvatar(
                          radius: 16,
                          backgroundColor: A2Colors.primaryMedium,
                          child: Icon(
                            Icons.camera_alt_outlined,
                            size: 16,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              const Center(
                child: Text(
                  'Upload rabbit profile photo',
                  style: TextStyle(fontSize: 12, color: A2Colors.textHint),
                ),
              ),
              const SizedBox(height: 24),

              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Rabbit Name',
                  hintText: 'e.g. Snowy',
                  prefixIcon: Icon(Icons.pets_outlined),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter rabbit name';
                  }
                  if (value.trim().length < 2) {
                    return 'Name must contain at least 2 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _tagController,
                decoration: const InputDecoration(
                  labelText: 'Farm Tag Number',
                  hintText: 'e.g. RT-006',
                  prefixIcon: Icon(Icons.tag),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter tag number';
                  }
                  final tag = value.trim().toUpperCase();
                  if (!RegExp(r'^[A-Z]{1,4}-?\d{3,}$').hasMatch(tag)) {
                    return 'Use a tag such as RT-006';
                  }
                  if (widget.existingTagNumbers
                      .map((existing) => existing.toUpperCase())
                      .contains(tag)) {
                    return 'This tag number is already in use';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                initialValue: _selectedBreed,
                decoration: const InputDecoration(
                  labelText: 'Breed',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                items: _breeds
                    .map(
                      (b) => DropdownMenuItem(value: b, child: Text(b)),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedBreed = value);
                  }
                },
              ),
              const SizedBox(height: 16),

              const Text(
                'Gender',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: A2Colors.textGrey,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _GenderCard(
                      icon: Icons.male,
                      label: 'Male',
                      isSelected: _selectedGender == 'Male',
                      activeColor: Colors.blue.shade700,
                      onTap: () => setState(() => _selectedGender = 'Male'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _GenderCard(
                      icon: Icons.female,
                      label: 'Female',
                      isSelected: _selectedGender == 'Female',
                      activeColor: Colors.pink.shade600,
                      onTap: () => setState(() => _selectedGender = 'Female'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _cageController,
                decoration: const InputDecoration(
                  labelText: 'Cage Number',
                  hintText: 'e.g. B-09',
                  prefixIcon: Icon(Icons.home_work_outlined),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a cage number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _dobController,
                readOnly: true,
                onTap: _selectDate,
                decoration: InputDecoration(
                  labelText: 'Date of Birth',
                  hintText: 'Tap to pick date',
                  prefixIcon: const Icon(Icons.calendar_month_outlined),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.date_range_outlined),
                    onPressed: _selectDate,
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please select the date of birth';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 28),

              ElevatedButton.icon(
                onPressed: _saveRabbit,
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('Save Rabbit Record'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GenderCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final Color activeColor;
  final VoidCallback onTap;

  const _GenderCard({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.activeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? A2Colors.surfaceGreen : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? A2Colors.primaryMedium : A2Colors.border,
            width: isSelected ? 1.6 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 20,
              color: isSelected ? activeColor : A2Colors.textHint,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected ? A2Colors.primary : A2Colors.textGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
