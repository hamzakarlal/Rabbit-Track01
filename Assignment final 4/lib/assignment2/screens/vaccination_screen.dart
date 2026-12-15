import 'package:flutter/material.dart';

import '../theme/a2_theme.dart';

class VaccinationRecord {
  final String id;
  final String vaccineName;
  final String rabbitName;
  final String date;
  final bool isCompleted;

  const VaccinationRecord({
    required this.id,
    required this.vaccineName,
    required this.rabbitName,
    required this.date,
    required this.isCompleted,
  });

  VaccinationRecord copyWith({bool? isCompleted}) {
    return VaccinationRecord(
      id: id,
      vaccineName: vaccineName,
      rabbitName: rabbitName,
      date: date,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

class VaccinationScreen extends StatefulWidget {
  const VaccinationScreen({super.key});

  @override
  State<VaccinationScreen> createState() => _VaccinationScreenState();
}

class _VaccinationScreenState extends State<VaccinationScreen> {
  String _selectedFilter = 'All';

  final List<VaccinationRecord> _records = [
    const VaccinationRecord(
      id: '1',
      vaccineName: 'RHDV Booster',
      rabbitName: 'Snowy (RT-001)',
      date: '02 Nov 2026',
      isCompleted: false,
    ),
    const VaccinationRecord(
      id: '2',
      vaccineName: 'Myxomatosis Vaccine',
      rabbitName: 'Shadow (RT-003)',
      date: '10 Nov 2026',
      isCompleted: false,
    ),
    const VaccinationRecord(
      id: '3',
      vaccineName: 'RHDV Booster',
      rabbitName: 'Brownie (RT-004)',
      date: '18 Nov 2026',
      isCompleted: false,
    ),
    const VaccinationRecord(
      id: '4',
      vaccineName: 'Myxomatosis Vaccine',
      rabbitName: 'Coco (RT-002)',
      date: '30 Sep 2026',
      isCompleted: true,
    ),
    const VaccinationRecord(
      id: '5',
      vaccineName: 'Primary RHDV',
      rabbitName: 'Pearl (RT-005)',
      date: '15 Aug 2026',
      isCompleted: true,
    ),
  ];

  void _toggleRecord(VaccinationRecord record) {
    final index = _records.indexWhere((r) => r.id == record.id);
    if (index != -1) {
      setState(() {
        _records[index] = record.copyWith(isCompleted: !record.isCompleted);
      });

      final newStatus = _records[index].isCompleted ? 'marked completed' : 'marked upcoming';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${record.vaccineName} for ${record.rabbitName} $newStatus'),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _showAddVaccineModal() {
    final vaccineController = TextEditingController();
    final rabbitController = TextEditingController(text: 'Snowy (RT-001)');
    final dateController = TextEditingController(text: '25 Nov 2026');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 24,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Schedule Vaccination',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: A2Colors.textDark,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: vaccineController,
                decoration: const InputDecoration(
                  labelText: 'Vaccine Name',
                  hintText: 'e.g. Viral Haemorrhagic Disease (VHD)',
                  prefixIcon: Icon(Icons.vaccines_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: rabbitController,
                decoration: const InputDecoration(
                  labelText: 'Rabbit',
                  prefixIcon: Icon(Icons.pets_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: dateController,
                decoration: const InputDecoration(
                  labelText: 'Due Date',
                  prefixIcon: Icon(Icons.calendar_today_outlined),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  if (vaccineController.text.trim().isNotEmpty) {
                    setState(() {
                      _records.insert(
                        0,
                        VaccinationRecord(
                          id: DateTime.now().millisecondsSinceEpoch.toString(),
                          vaccineName: vaccineController.text.trim(),
                          rabbitName: rabbitController.text.trim(),
                          date: dateController.text.trim(),
                          isCompleted: false,
                        ),
                      );
                    });
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Vaccination scheduled successfully!')),
                    );
                  }
                },
                child: const Text('Confirm Schedule'),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final upcomingList = _records.where((r) => !r.isCompleted).toList();
    final completedList = _records.where((r) => r.isCompleted).toList();

    List<VaccinationRecord> displayList;
    if (_selectedFilter == 'Upcoming') {
      displayList = upcomingList;
    } else if (_selectedFilter == 'Completed') {
      displayList = completedList;
    } else {
      displayList = _records;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Vaccination Schedule'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            tooltip: 'Add Schedule',
            onPressed: _showAddVaccineModal,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => setState(() => _selectedFilter = 'Upcoming'),
                    child: _SummaryChip(
                      icon: Icons.schedule,
                      value: upcomingList.length.toString(),
                      label: 'Upcoming',
                      iconColor: A2Colors.amber,
                      iconBackground: const Color(0x22F4A261),
                      isActive: _selectedFilter == 'Upcoming',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => setState(() => _selectedFilter = 'Completed'),
                    child: _SummaryChip(
                      icon: Icons.check_circle,
                      value: completedList.length.toString(),
                      label: 'Completed',
                      iconColor: A2Colors.primaryMedium,
                      iconBackground: A2Colors.surfaceGreen,
                      isActive: _selectedFilter == 'Completed',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ['All', 'Upcoming', 'Completed'].map((filter) {
                  final isSelected = _selectedFilter == filter;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      selected: isSelected,
                      label: Text(filter),
                      selectedColor: A2Colors.primaryMedium,
                      backgroundColor: Colors.white,
                      labelStyle: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isSelected ? Colors.white : A2Colors.textGrey,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(
                          color: isSelected ? A2Colors.primaryMedium : A2Colors.border,
                        ),
                      ),
                      onSelected: (_) => setState(() => _selectedFilter = filter),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 18),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '$_selectedFilter Records (${displayList.length})',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: A2Colors.textDark,
                  ),
                ),
                Text(
                  'Tap to toggle status',
                  style: TextStyle(fontSize: 12, color: A2Colors.textHint),
                ),
              ],
            ),
            const SizedBox(height: 12),

            if (displayList.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: A2Colors.border),
                ),
                child: const Column(
                  children: [
                    Icon(Icons.done_all, size: 40, color: A2Colors.primaryLight),
                    SizedBox(height: 10),
                    Text(
                      'No vaccination records in this tab.',
                      style: TextStyle(color: A2Colors.textGrey, fontSize: 14),
                    ),
                  ],
                ),
              )
            else
              ...displayList.map((record) => _VaccinationCard(
                    record: record,
                    onToggle: () => _toggleRecord(record),
                  )),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddVaccineModal,
        backgroundColor: A2Colors.primaryMedium,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Schedule Vaccine',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _SummaryChip extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color iconColor;
  final Color iconBackground;
  final bool isActive;

  const _SummaryChip({
    required this.icon,
    required this.value,
    required this.label,
    required this.iconColor,
    required this.iconBackground,
    this.isActive = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isActive ? A2Colors.primaryMedium : A2Colors.border,
          width: isActive ? 1.6 : 1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: iconBackground,
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: A2Colors.textDark,
                ),
              ),
              Text(
                label,
                style: const TextStyle(fontSize: 12, color: A2Colors.textGrey),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _VaccinationCard extends StatelessWidget {
  final VaccinationRecord record;
  final VoidCallback onToggle;

  const _VaccinationCard({
    required this.record,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final bool done = record.isCompleted;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onToggle,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: done
                    ? A2Colors.surfaceGreen
                    : const Color(0x22F4A261),
                child: Icon(
                  done ? Icons.check_circle : Icons.vaccines_outlined,
                  color: done ? A2Colors.primaryMedium : A2Colors.amber,
                  size: 20,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      record.vaccineName,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: A2Colors.textDark,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      record.rabbitName,
                      style: const TextStyle(
                        fontSize: 13,
                        color: A2Colors.textGrey,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_month_outlined,
                          size: 13,
                          color: A2Colors.textHint,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          record.date,
                          style: const TextStyle(
                            fontSize: 12,
                            color: A2Colors.textHint,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: done ? A2Colors.surfaceGreen : const Color(0x22F4A261),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  done ? 'Completed' : 'Upcoming',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: done ? A2Colors.primaryMedium : const Color(0xFFC76D1A),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
