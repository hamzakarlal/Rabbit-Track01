import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/section_palette.dart';

class HomeShell extends ConsumerWidget {
  final Widget child;
  const HomeShell({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = GoRouterState.of(context).matchedLocation;
    final theme = Theme.of(context);
    final palette = SectionPalette.forPath(location)
        .forBrightness(theme.brightness);
    final light = theme.brightness == Brightness.light;
    const items = [
      (
        label: 'Home',
        icon: Icons.home_outlined,
        selected: Icons.home,
        path: '/',
      ),
      (
        label: 'Rabbits',
        icon: Icons.pets_outlined,
        selected: Icons.pets,
        path: '/rabbits',
      ),
      (
        label: 'Care',
        icon: Icons.health_and_safety_outlined,
        selected: Icons.health_and_safety,
        path: '/health',
      ),
      (
        label: 'Reports',
        icon: Icons.bar_chart_outlined,
        selected: Icons.bar_chart,
        path: '/reports',
      ),
      (
        label: 'Farm',
        icon: Icons.grid_view_outlined,
        selected: Icons.grid_view,
        path: '/farm',
      ),
    ];
    final index = location == '/'
        ? 0
        : location.startsWith('/rabbits')
        ? 1
        : location.startsWith('/health') ||
              location.startsWith('/vaccination') ||
              location.startsWith('/feeding')
        ? 2
        : location.startsWith('/reports')
        ? 3
        : 4;
    return Scaffold(
      backgroundColor: palette.background,
      body: Theme(
        data: theme.copyWith(
          scaffoldBackgroundColor: palette.background,
          cardTheme: theme.cardTheme.copyWith(
            color: light
                ? Color.lerp(Colors.white, palette.background, .45)
                : Color.lerp(AppColors.darkSurface, palette.background, .35),
          ),
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: child,
          ),
        ),
      ),
      bottomNavigationBar: Material(
        color: light ? AppColors.surface : AppColors.darkSurface,
        child: SafeArea(
          top: false,
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: SizedBox(
                height: 60,
                child: Row(
                  children: [
                    for (var i = 0; i < items.length; i++)
                      Expanded(
                        child: InkWell(
                          onTap: () => context.go(items[i].path),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: i == index
                                      ? palette.tint
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Icon(
                                  i == index
                                      ? items[i].selected
                                      : items[i].icon,
                                  size: 21,
                                  color: i == index
                                      ? palette.accent
                                      : light
                                      ? AppColors.textSecondary
                                      : AppColors.darkTextSecondary,
                                ),
                              ),
                              Text(
                                items[i].label,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: i == index
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: i == index
                                      ? palette.accent
                                      : light
                                      ? AppColors.textSecondary
                                      : AppColors.darkTextSecondary,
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
          ),
        ),
      ),
    );
  }
}
