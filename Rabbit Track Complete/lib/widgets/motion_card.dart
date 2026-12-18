import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

class MotionCard extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  final Color? color;
  const MotionCard({
    super.key,
    required this.child,
    required this.onTap,
    this.color,
  });
  @override
  State<MotionCard> createState() => _MotionCardState();
}

class _MotionCardState extends State<MotionCard> {
  bool _hovered = false;
  bool _pressed = false;
  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.of(context).disableAnimations;
    final active = _hovered || _pressed;
    final radius = BorderRadius.circular(14);
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() {
        _hovered = false;
        _pressed = false;
      }),
      child: AnimatedScale(
        scale: reduce || !active
            ? 1
            : _pressed
            ? .98
            : 1.015,
        duration: reduce ? Duration.zero : const Duration(milliseconds: 160),
        curve: Curves.easeOutCubic,
        child: Material(
          color: widget.color == null
              ? Theme.of(context).cardTheme.color ??
                    Theme.of(context).colorScheme.surface
              : AppColors.surfaceFor(
                  widget.color!,
                  Theme.of(context).brightness,
                ),
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: widget.onTap,
            onHighlightChanged: (v) => setState(() => _pressed = v),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
