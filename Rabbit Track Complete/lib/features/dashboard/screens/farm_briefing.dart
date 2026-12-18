import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/section_palette.dart';
import '../../../widgets/motion_card.dart';

class FarmBriefing extends StatelessWidget {
  final int rabbits, housing, breeding, careItems;
  const FarmBriefing({
    super.key,
    required this.rabbits,
    required this.housing,
    required this.breeding,
    required this.careItems,
  });

  @override
  Widget build(BuildContext context) {
    final highlights = [
      (
        'assets/images/a7d3c0781d0dedc861d1255b9006ecd2.jpg',
        'Herd register',
        '$rabbits rabbit records',
        Icons.pets_rounded,
        '/rabbits',
        SectionPalette.herd,
      ),
      (
        'assets/images/ae6d73272db3326382586cf87b40572e.jpg',
        'Breeding',
        '$breeding active records',
        Icons.favorite_rounded,
        '/breeding',
        SectionPalette.breeding,
      ),
      (
        'assets/images/0f07b2f0c17f449d0549685cffbb921f.jpg',
        'Animal care',
        '$careItems care items',
        Icons.health_and_safety_rounded,
        '/health',
        SectionPalette.care,
      ),
      (
        'assets/images/cage_condo.jpg',
        'Housing',
        '$housing hutches',
        Icons.home_work_rounded,
        '/cages',
        SectionPalette.housing,
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: SectionPalette.operations
                    .forBrightness(Theme.of(context).brightness)
                    .tint,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.dashboard_customize_rounded,
                color: SectionPalette.operations
                    .forBrightness(Theme.of(context).brightness)
                    .accent,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Farm briefing', style: AppTextStyles.headlineMedium),
                  Text(
                    'A snapshot of your workspace',
                    style: AppTextStyles.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFDCEBE0), Color(0xFFEAF2D7)],
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.insights_rounded,
                color: Color(0xFF315C42),
                size: 27,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  careItems == 0
                      ? 'No care items are currently listed. Review your herd and upcoming records regularly.'
                      : '$careItems care ${careItems == 1 ? 'item needs' : 'items need'} review. Open the care list below for details.',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: const Color(0xFF31513A),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 174,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: highlights.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final h = highlights[index];
              return SizedBox(
                width: 156,
                child: MotionCard(
                  color: h.$6.tint,
                  onTap: () => context.go(h.$5),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Image.asset(
                        h.$1,
                        height: 98,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        cacheWidth: 400,
                        errorBuilder: (_, _, _) => ColoredBox(
                          color: h.$6.tint,
                          child: const SizedBox(height: 98),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(9, 8, 7, 6),
                        child: Row(
                          children: [
                            Icon(
                              h.$4,
                              size: 19,
                              color: h.$6
                                  .forBrightness(Theme.of(context).brightness)
                                  .accent,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    h.$2,
                                    style: AppTextStyles.titleLarge,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    h.$3,
                                    style: AppTextStyles.bodySmall,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        Text('Swipe to explore', style: AppTextStyles.bodySmall),
      ],
    );
  }
}
