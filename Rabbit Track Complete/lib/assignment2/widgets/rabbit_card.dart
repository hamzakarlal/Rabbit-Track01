import 'package:flutter/material.dart';

import '../models/rabbit.dart';
import '../theme/a2_theme.dart';

class RabbitCard extends StatelessWidget {
  final Rabbit rabbit;
  final String imagePath;
  final VoidCallback? onTap;

  const RabbitCard({
    super.key,
    required this.rabbit,
    required this.imagePath,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        splashColor: A2Colors.surfaceGreen.withValues(alpha: 0.5),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Hero(
                tag: 'rabbit_${rabbit.tagNumber}',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.asset(
                    imagePath,
                    width: 78,
                    height: 78,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            rabbit.name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: A2Colors.textDark,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: A2Colors.surfaceGreen,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            rabbit.tagNumber,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: A2Colors.primaryMedium,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          rabbit.gender == 'Male' ? Icons.male : Icons.female,
                          size: 15,
                          color: rabbit.gender == 'Male'
                              ? Colors.blue.shade700
                              : Colors.pink.shade600,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '${rabbit.breed}  •  ${rabbit.gender}',
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: A2Colors.textGrey,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.home_work_outlined,
                          size: 14,
                          color: A2Colors.primaryLight,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Cage ${rabbit.cageNumber}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: A2Colors.textGrey,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Icon(
                          Icons.calendar_today_outlined,
                          size: 13,
                          color: A2Colors.primaryLight,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          rabbit.dateOfBirth,
                          style: const TextStyle(
                            fontSize: 12,
                            color: A2Colors.textGrey,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              const Icon(
                Icons.chevron_right,
                size: 20,
                color: A2Colors.textHint,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
