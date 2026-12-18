import 'package:flutter/material.dart';

import '../models/rabbit.dart';
import '../theme/a2_theme.dart';
import 'vaccination_screen.dart';

class RabbitDetailScreen extends StatelessWidget {
  final Rabbit rabbit;
  final String imagePath;

  const RabbitDetailScreen({
    super.key,
    required this.rabbit,
    required this.imagePath,
  });

  @override
  Widget build(BuildContext context) {
    final bool isMale = rabbit.gender.toLowerCase() == 'male';

    return Scaffold(
      appBar: AppBar(
        title: Text(rabbit.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Profile link for ${rabbit.name} copied'),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.vaccines_outlined),
            tooltip: 'Vaccination Schedule',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const VaccinationScreen()),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Hero(
              tag: 'rabbit_${rabbit.tagNumber}',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Stack(
                  children: [
                    Image.asset(
                      imagePath,
                      height: 230,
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
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [
                              A2Colors.primary.withValues(alpha: 0.92),
                              Colors.transparent,
                            ],
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    rabbit.name,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 24,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${rabbit.tagNumber}  •  ${rabbit.breed}',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: isMale ? Colors.blue.shade600 : Colors.pink.shade500,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    isMale ? Icons.male : Icons.female,
                                    size: 16,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    rabbit.gender,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            const Text(
              'Basic Information',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: A2Colors.textDark,
              ),
            ),
            const SizedBox(height: 10),
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                child: Column(
                  children: [
                    _InfoRow(
                      icon: isMale ? Icons.male : Icons.female,
                      iconColor: isMale ? Colors.blue.shade700 : Colors.pink.shade600,
                      label: 'Gender',
                      value: rabbit.gender,
                    ),
                    const Divider(color: A2Colors.border, height: 1),
                    const _InfoRow(
                      icon: Icons.home_work_outlined,
                      iconColor: A2Colors.primaryMedium,
                      label: 'Cage Location',
                      value: '',
                      customValueWidget: null,
                    ),
                    _InfoRow(
                      icon: Icons.home_work_outlined,
                      iconColor: A2Colors.primaryMedium,
                      label: 'Cage Number',
                      value: rabbit.cageNumber,
                    ),
                    const Divider(color: A2Colors.border, height: 1),
                    _InfoRow(
                      icon: Icons.cake_outlined,
                      iconColor: A2Colors.accentOrange,
                      label: 'Date of Birth',
                      value: rabbit.dateOfBirth,
                    ),
                    const Divider(color: A2Colors.border, height: 1),
                    _InfoRow(
                      icon: Icons.tag,
                      iconColor: A2Colors.primaryMedium,
                      label: 'Farm Tag',
                      value: rabbit.tagNumber,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Health & Vaccination',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: A2Colors.textDark,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const VaccinationScreen()),
                    );
                  },
                  child: const Text('View All'),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                child: Column(
                  children: const [
                    _HealthRow(
                      icon: Icons.vaccines_outlined,
                      title: 'RHDV Booster',
                      subtitle: 'Scheduled: 02 Nov 2026',
                      done: false,
                    ),
                    Divider(color: A2Colors.border, height: 1),
                    _HealthRow(
                      icon: Icons.verified_outlined,
                      title: 'Myxomatosis Vaccine',
                      subtitle: 'Completed: 30 Sep 2026',
                      done: true,
                    ),
                    Divider(color: A2Colors.border, height: 1),
                    _HealthRow(
                      icon: Icons.health_and_safety_outlined,
                      title: 'Routine Health Checkup',
                      subtitle: 'Completed: 15 Aug 2026',
                      done: true,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            const Text(
              'Care & Dietary Notes',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: A2Colors.textDark,
              ),
            ),
            const SizedBox(height: 10),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.notes_rounded,
                      color: A2Colors.primaryMedium,
                      size: 22,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        '${rabbit.name} is healthy and active, with a balanced diet of '
                        'fresh timothy hay, fresh greens, and farm-grade pellets. '
                        'Bedding is refreshed regularly every 3 days.',
                        style: const TextStyle(
                          fontSize: 13.5,
                          height: 1.5,
                          color: A2Colors.textGrey,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const VaccinationScreen()),
                );
              },
              icon: const Icon(Icons.vaccines_outlined),
              label: const Text('Schedule Next Vaccination'),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final Widget? customValueWidget;

  const _InfoRow({
    required this.icon,
    this.iconColor = A2Colors.primaryMedium,
    required this.label,
    required this.value,
    this.customValueWidget,
  });

  @override
  Widget build(BuildContext context) {
    if (label == 'Cage Location') {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 17,
            backgroundColor: A2Colors.surfaceGreen,
            child: Icon(icon, size: 18, color: iconColor),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(fontSize: 13, color: A2Colors.textGrey),
            ),
          ),
          Expanded(
            child: customValueWidget ??
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: A2Colors.textDark,
                  ),
                ),
          ),
        ],
      ),
    );
  }
}

class _HealthRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool done;

  const _HealthRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.done,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 17,
            backgroundColor: done
                ? A2Colors.surfaceGreen
                : const Color(0x22F4A261),
            child: Icon(
              done ? Icons.check_circle : icon,
              size: 18,
              color: done ? A2Colors.primaryMedium : A2Colors.amber,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: A2Colors.textDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: A2Colors.textGrey,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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
    );
  }
}
