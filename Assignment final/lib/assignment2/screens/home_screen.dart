import 'package:flutter/material.dart';

import '../models/rabbit.dart';
import '../theme/a2_theme.dart';
import '../widgets/rabbit_card.dart';
import 'add_rabbit_screen.dart';
import 'cages_screen.dart';
import 'login_screen.dart';
import 'rabbit_detail_screen.dart';
import 'vaccination_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  String _selectedBreedFilter = 'All';
  late List<Rabbit> _rabbits;

  @override
  void initState() {
    super.initState();
    _rabbits = List<Rabbit>.from(dummyRabbits);
  }

  void _openDetail(Rabbit rabbit) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RabbitDetailScreen(
          rabbit: rabbit,
          imagePath: rabbit.imagePath,
        ),
      ),
    );
  }

  Future<void> _openAddRabbit() async {
    final newRabbit = await Navigator.push<Rabbit>(
      context,
      MaterialPageRoute(
        builder: (context) => AddRabbitScreen(
          existingTagNumbers: _rabbits.map((rabbit) => rabbit.tagNumber).toList(),
        ),
      ),
    );

    if (newRabbit != null && mounted) {
      setState(() {
        _rabbits.insert(0, newRabbit);
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('${newRabbit.name} added to the rabbit list.'),
            behavior: SnackBarBehavior.floating,
            action: SnackBarAction(label: 'View', onPressed: () => _openDetail(newRabbit)),
          ),
        );
    }
  }

  void _openVaccinations() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const VaccinationScreen()),
    );
  }

  void _openCages() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const CagesScreen()),
    );
  }

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to return to the login screen?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: A2Colors.accentOrange,
              minimumSize: const Size(80, 40),
            ),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredRabbits = _selectedBreedFilter == 'All'
        ? _rabbits
        : _rabbits
            .where((r) => r.breed.toLowerCase().contains(_selectedBreedFilter.toLowerCase()))
            .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rabbit Track'),
        leading: Padding(
          padding: const EdgeInsets.all(8),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            padding: const EdgeInsets.all(2),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset('assets/images/logo.png', fit: BoxFit.cover),
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: 'Search Rabbits',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Use the filter chips below to filter rabbits by breed.'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
          ),
          IconButton(
            icon: const Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(Icons.notifications_outlined),
                Positioned(
                  right: 0,
                  top: 0,
                  child: CircleAvatar(
                    radius: 4,
                    backgroundColor: A2Colors.accentOrange,
                  ),
                ),
              ],
            ),
            tooltip: 'Notifications',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('3 rabbits have upcoming vaccination boosters scheduled.'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Sign Out',
            onPressed: _confirmLogout,
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                children: [
                  Image.asset(
                    'assets/images/banner.png',
                    height: 175,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            A2Colors.primary.withValues(alpha: 0.90),
                            Colors.transparent,
                          ],
                        ),
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Green Valley Rabbit Farm',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Smart monitoring, health & breeding records',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    icon: Icons.cruelty_free,
                    value: '${_rabbits.length}',
                    label: 'Rabbits',
                    onTap: () {},
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    icon: Icons.home_work_outlined,
                    value: '8',
                    label: 'Cages',
                    onTap: _openCages,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    icon: Icons.vaccines_outlined,
                    value: '3',
                    label: 'Vaccines due',
                    highlight: true,
                    onTap: _openVaccinations,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'My Rabbits',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: A2Colors.textDark,
                  ),
                ),
                TextButton.icon(
                  onPressed: () {
                    setState(() => _selectedBreedFilter = 'All');
                  },
                  icon: const Icon(Icons.refresh, size: 16),
                  label: const Text('Reset filter'),
                ),
              ],
            ),
            const SizedBox(height: 8),

            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  'All',
                  'New Zealand',
                  'Dutch',
                  'Rex',
                  'Lop',
                  'Californian',
                ].map((breed) {
                  final isSelected = _selectedBreedFilter == breed;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      selected: isSelected,
                      label: Text(breed),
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
                      onSelected: (_) {
                        setState(() => _selectedBreedFilter = breed);
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 14),

            if (filteredRabbits.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: A2Colors.border),
                ),
                child: const Column(
                  children: [
                    Icon(Icons.pets, size: 36, color: A2Colors.textHint),
                    SizedBox(height: 8),
                    Text(
                      'No rabbits found matching this filter.',
                      style: TextStyle(color: A2Colors.textGrey, fontSize: 13),
                    ),
                  ],
                ),
              )
            else
              ListView.builder(
                itemCount: filteredRabbits.length,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemBuilder: (context, index) {
                  final rabbit = filteredRabbits[index];
                  return RabbitCard(
                    rabbit: rabbit,
                    imagePath: rabbit.imagePath,
                    onTap: () => _openDetail(rabbit),
                  );
                },
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddRabbit,
        backgroundColor: A2Colors.primaryMedium,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Add Rabbit',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          if (index == 1) {
            _openVaccinations();
          } else if (index == 2) {
            _openAddRabbit();
          } else {
            setState(() => _currentIndex = 0);
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.vaccines_outlined),
            activeIcon: Icon(Icons.vaccines),
            label: 'Vaccines',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_circle_outline),
            activeIcon: Icon(Icons.add_circle),
            label: 'Add Rabbit',
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final bool highlight;
  final VoidCallback onTap;

  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    this.highlight = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          child: Column(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: highlight
                    ? const Color(0x22F4A261)
                    : A2Colors.surfaceGreen,
                child: Icon(
                  icon,
                  size: 20,
                  color: highlight ? A2Colors.amber : A2Colors.primaryMedium,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                value,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: highlight ? const Color(0xFFC76D1A) : A2Colors.primary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: const TextStyle(fontSize: 12, color: A2Colors.textGrey),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
