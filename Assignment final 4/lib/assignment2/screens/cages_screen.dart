import 'package:flutter/material.dart';

import '../models/cage.dart';
import '../theme/a2_theme.dart';

class CagesScreen extends StatefulWidget {
  const CagesScreen({super.key});

  @override
  State<CagesScreen> createState() => _CagesScreenState();
}

class _CagesScreenState extends State<CagesScreen> {
  late List<Cage> _cages;
  String _selectedFilter = 'All';

  @override
  void initState() {
    super.initState();
    _cages = List<Cage>.from(initialCages);
  }

  void _showAddCageSheet() {
    final formKey = GlobalKey<FormState>();
    final cageNumberController = TextEditingController(text: 'C-01');
    final descriptionController = TextEditingController(
      text: '2-Story wooden hutch with hay rack & nesting area',
    );
    final dimensionsController = TextEditingController(text: '135 x 65 x 100 cm');
    int selectedStories = 2;
    String selectedStatus = 'Available';
    String selectedImage = 'assets/images/cage_hutch.jpg';
    int capacity = 2;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (modalContext, setModalState) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(modalContext).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Add New Cage',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  color: A2Colors.textDark,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Register cage details and stories',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: A2Colors.textGrey,
                                ),
                              ),
                            ],
                          ),
                          IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () => Navigator.pop(modalContext),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      TextFormField(
                        controller: cageNumberController,
                        decoration: const InputDecoration(
                          labelText: 'Cage Number',
                          hintText: 'e.g. C-01, A-06',
                          prefixIcon: Icon(Icons.tag),
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Please enter a cage number';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      const Text(
                        'Number of Stories / Levels',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: A2Colors.textDark,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [1, 2, 3].map((storyCount) {
                          final isSelected = selectedStories == storyCount;
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: InkWell(
                                onTap: () {
                                  setModalState(() {
                                    selectedStories = storyCount;
                                    if (storyCount == 1) {
                                      selectedImage = 'assets/images/cage_hutch.jpg';
                                      descriptionController.text =
                                          '1-Story ground-level observation & recovery cage';
                                    } else if (storyCount == 2) {
                                      selectedImage = 'assets/images/cage_hutch.jpg';
                                      descriptionController.text =
                                          '2-Story wooden hutch with upper loft & ramp';
                                    } else {
                                      selectedImage = 'assets/images/cage_condo.jpg';
                                      descriptionController.text =
                                          '3-Story timber condo with multi-tier play levels';
                                    }
                                  });
                                },
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? A2Colors.surfaceGreen
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: isSelected
                                          ? A2Colors.primaryMedium
                                          : A2Colors.border,
                                      width: isSelected ? 1.8 : 1,
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      Icon(
                                        Icons.layers_outlined,
                                        size: 20,
                                        color: isSelected
                                          ? A2Colors.primaryMedium
                                          : A2Colors.textHint,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '$storyCount ${storyCount == 1 ? 'Story' : 'Stories'}',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: isSelected
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                          color: isSelected
                                              ? A2Colors.primaryMedium
                                              : A2Colors.textGrey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),

                      TextFormField(
                        controller: descriptionController,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'Stories Description & Features',
                          hintText: 'e.g. 2-Story hutch with upper nesting loft and ground ramp',
                          prefixIcon: Icon(Icons.notes_outlined),
                        ),
                      ),
                      const SizedBox(height: 16),

                      const Text(
                        'Cage Style & Picture',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: A2Colors.textDark,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: _ImageChoiceCard(
                              title: 'Outdoor Wooden Hutch',
                              imagePath: 'assets/images/cage_hutch.jpg',
                              isSelected: selectedImage == 'assets/images/cage_hutch.jpg',
                              onTap: () {
                                setModalState(() {
                                  selectedImage = 'assets/images/cage_hutch.jpg';
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _ImageChoiceCard(
                              title: 'Indoor Condo Hutch',
                              imagePath: 'assets/images/cage_condo.jpg',
                              isSelected: selectedImage == 'assets/images/cage_condo.jpg',
                              onTap: () {
                                setModalState(() {
                                  selectedImage = 'assets/images/cage_condo.jpg';
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: selectedStatus,
                              decoration: const InputDecoration(
                                labelText: 'Status',
                                prefixIcon: Icon(Icons.verified_outlined),
                              ),
                              items: ['Available', 'Occupied', 'Cleaning']
                                  .map(
                                    (st) => DropdownMenuItem(
                                      value: st,
                                      child: Text(st),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  setModalState(() => selectedStatus = val);
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: dimensionsController,
                              decoration: const InputDecoration(
                                labelText: 'Dimensions',
                                hintText: '140x65x100 cm',
                                prefixIcon: Icon(Icons.straighten),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      ElevatedButton.icon(
                        onPressed: () {
                          if (formKey.currentState!.validate()) {
                            final newCage = Cage(
                              id: 'c_${DateTime.now().millisecondsSinceEpoch}',
                              cageNumber: cageNumberController.text.trim().toUpperCase(),
                              stories: selectedStories,
                              storyDescription: descriptionController.text.trim(),
                              imagePath: selectedImage,
                              status: selectedStatus,
                              capacity: capacity,
                              assignedRabbits: selectedStatus == 'Occupied'
                                  ? ['Unassigned Rabbit']
                                  : [],
                              dimensions: dimensionsController.text.trim(),
                            );

                            setState(() {
                              _cages.insert(0, newCage);
                            });

                            Navigator.pop(modalContext);

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Row(
                                  children: [
                                    const Icon(Icons.check_circle_outline, color: Colors.white),
                                    const SizedBox(width: 8),
                                    Text('Cage ${newCage.cageNumber} (${newCage.stories} Stories) added!'),
                                  ],
                                ),
                                backgroundColor: A2Colors.primaryMedium,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.add_home_outlined),
                        label: const Text('Save Cage'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final occupiedCount = _cages.where((c) => c.status == 'Occupied').length;
    final availableCount = _cages.where((c) => c.status == 'Available').length;

    List<Cage> filteredCages;
    if (_selectedFilter == '1 Story') {
      filteredCages = _cages.where((c) => c.stories == 1).toList();
    } else if (_selectedFilter == '2 Stories') {
      filteredCages = _cages.where((c) => c.stories == 2).toList();
    } else if (_selectedFilter == '3 Stories') {
      filteredCages = _cages.where((c) => c.stories == 3).toList();
    } else if (_selectedFilter == 'Available') {
      filteredCages = _cages.where((c) => c.status == 'Available').toList();
    } else {
      filteredCages = _cages;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Farm Cages'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            tooltip: 'Add Cage',
            onPressed: _showAddCageSheet,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: _CageStatCard(
                    icon: Icons.apartment_outlined,
                    value: '${_cages.length}',
                    label: 'Total Cages',
                    color: A2Colors.primaryMedium,
                    bgColor: A2Colors.surfaceGreen,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _CageStatCard(
                    icon: Icons.pets,
                    value: '$occupiedCount',
                    label: 'Occupied',
                    color: const Color(0xFF2D6A4F),
                    bgColor: A2Colors.surfaceGreen,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _CageStatCard(
                    icon: Icons.check_circle_outline,
                    value: '$availableCount',
                    label: 'Available',
                    color: Colors.blue.shade700,
                    bgColor: const Color(0x181976D2),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  'All',
                  '1 Story',
                  '2 Stories',
                  '3 Stories',
                  'Available',
                ].map((filter) {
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
                        fontSize: 12.5,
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
            const SizedBox(height: 16),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Cages (${filteredCages.length})',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: A2Colors.textDark,
                  ),
                ),
                Text(
                  'Showing $_selectedFilter',
                  style: const TextStyle(fontSize: 12, color: A2Colors.textHint),
                ),
              ],
            ),
            const SizedBox(height: 12),

            if (filteredCages.isEmpty)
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
                    Icon(Icons.home_work_outlined, size: 40, color: A2Colors.textHint),
                    SizedBox(height: 8),
                    Text(
                      'No cages found under this filter.',
                      style: TextStyle(color: A2Colors.textGrey, fontSize: 13),
                    ),
                  ],
                ),
              )
            else
              ...filteredCages.map((cage) => _CageCard(cage: cage)),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddCageSheet,
        backgroundColor: A2Colors.primaryMedium,
        icon: const Icon(Icons.add_home_outlined, color: Colors.white),
        label: const Text(
          'Add Cage',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class _CageStatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;
  final Color bgColor;

  const _CageStatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: A2Colors.border),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: bgColor,
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          Text(
            label,
            style: const TextStyle(fontSize: 11.5, color: A2Colors.textGrey),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _CageCard extends StatelessWidget {
  final Cage cage;

  const _CageCard({required this.cage});

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'occupied':
        return A2Colors.primaryMedium;
      case 'available':
        return Colors.blue.shade700;
      default:
        return A2Colors.amber;
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _getStatusColor(cage.status);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              Image.asset(
                cage.imagePath,
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        A2Colors.primary.withValues(alpha: 0.88),
                        Colors.transparent,
                      ],
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.home_work_outlined,
                              size: 14,
                              color: A2Colors.primaryMedium,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Cage ${cage.cageNumber}',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: A2Colors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: A2Colors.surfaceGreen,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.layers_outlined,
                              size: 14,
                              color: A2Colors.primaryMedium,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${cage.stories} ${cage.stories == 1 ? 'Story' : 'Stories'}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: A2Colors.primaryMedium,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          cage.status,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.info_outline,
                      size: 16,
                      color: A2Colors.primaryLight,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        cage.storyDescription,
                        style: const TextStyle(
                          fontSize: 13,
                          color: A2Colors.textDark,
                          fontWeight: FontWeight.w500,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Divider(color: A2Colors.border, height: 1),
                const SizedBox(height: 10),

                Row(
                  children: [
                    const Icon(
                      Icons.straighten,
                      size: 15,
                      color: A2Colors.textHint,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      cage.dimensions,
                      style: const TextStyle(
                        fontSize: 12,
                        color: A2Colors.textGrey,
                      ),
                    ),
                    const Spacer(),
                    const Icon(
                      Icons.groups_outlined,
                      size: 16,
                      color: A2Colors.textHint,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Max ${cage.capacity} rabbits',
                      style: const TextStyle(
                        fontSize: 12,
                        color: A2Colors.textGrey,
                      ),
                    ),
                  ],
                ),

                if (cage.assignedRabbits.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: A2Colors.surfaceGreen.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.pets,
                          size: 14,
                          color: A2Colors.primaryMedium,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Occupant: ${cage.assignedRabbits.join(", ")}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: A2Colors.primaryMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ImageChoiceCard extends StatelessWidget {
  final String title;
  final String imagePath;
  final bool isSelected;
  final VoidCallback onTap;

  const _ImageChoiceCard({
    required this.title,
    required this.imagePath,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? A2Colors.primaryMedium : A2Colors.border,
            width: isSelected ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            Image.asset(
              imagePath,
              height: 70,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
            Padding(
              padding: const EdgeInsets.all(6),
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? A2Colors.primaryMedium : A2Colors.textGrey,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
