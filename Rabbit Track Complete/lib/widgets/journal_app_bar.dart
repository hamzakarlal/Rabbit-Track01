import 'farm_menu.dart';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/app_theme.dart';
import '../core/theme/section_palette.dart';

PreferredSizeWidget journalAppBar({
  required String section,
  required Widget title,
  String? subtitle,
  List<Widget>? actions,
  bool showBack = false,
}) {
  final palette = switch (section) {
    'FINANCES' => SectionPalette.finance,
    'ANIMAL CARE' => SectionPalette.care,
    'BREEDING REGISTER' => SectionPalette.breeding,
    'FARM OPERATIONS' => SectionPalette.operations,
    'FARM INSIGHTS' => SectionPalette.reports,
    'INBOX' => SectionPalette.inbox,
    'FARM ASSISTANTS' => SectionPalette.assistant,
    _ => SectionPalette.home,
  };
  return AppBar(
    backgroundColor: Colors.transparent,
    surfaceTintColor: Colors.transparent,
    flexibleSpace: Builder(
      builder: (context) {
        final current = SectionPalette.forPath(
          GoRouterState.of(context).uri.path,
        ).forBrightness(Theme.of(context).brightness);
        return ColoredBox(
          color: current.background,
          child: IgnorePointer(
            child: Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(right: 18),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: .8, end: 1),
                  duration: MediaQuery.of(context).disableAnimations
                      ? Duration.zero
                      : const Duration(milliseconds: 380),
                  curve: Curves.easeOutBack,
                  builder: (context, scale, child) =>
                      Transform.scale(scale: scale, child: child),
                  child: Icon(
                    current.icon,
                    size: 66,
                    color: current.accent.withValues(alpha: .12),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    ),
    automaticallyImplyLeading: showBack,
    leading: showBack
        ? null
        : Builder(
            builder: (context) => IconButton(
              tooltip: 'Open menu',
              onPressed: () => openFarmMenu(context),
              icon: const Icon(Icons.menu),
            ),
          ),
    toolbarHeight: subtitle == null ? 78 : 100,
    titleSpacing: 20,
    title: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Builder(
          builder: (context) => Text(
            section,
            style: AppTextStyles.labelSmall.copyWith(
              color: palette.forBrightness(Theme.of(context).brightness).accent,
              letterSpacing: 1.4,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 3),
        Builder(
          builder: (context) => DefaultTextStyle(
            style: AppTextStyles.displayMedium.copyWith(
              fontSize: 27,
              color: Theme.of(context).colorScheme.onSurface,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            child: title,
          ),
        ),
        if (subtitle != null)
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.bodySmall,
          ),
      ],
    ),
    actions: actions,
  );
}
