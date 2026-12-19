import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A layered animation made from the welcome meadow photograph.
class RabbitMeadowAnimation extends StatefulWidget {
  const RabbitMeadowAnimation({super.key});

  @override
  State<RabbitMeadowAnimation> createState() => _RabbitMeadowAnimationState();
}

class _RabbitMeadowAnimationState extends State<RabbitMeadowAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _motion = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 9),
  );
  bool _reducedMotion = false;

  // Sprite bounds are in the original photograph's coordinates.
  static const _rabbits = [
    _RabbitSprite('meadow_grey.png', Rect.fromLTWH(100, 664, 119, 74),
        Offset(.22, .86), .14, 1.9),
    _RabbitSprite('meadow_black.png', Rect.fromLTWH(563, 756, 64, 77),
        Offset(.83, .91), .36, 2.2),
    _RabbitSprite('meadow_front.png', Rect.fromLTWH(383, 847, 80, 121),
        Offset(.48, 1.035), 0, 2.8),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = MediaQuery.of(context).disableAnimations;
    if (reduced != _reducedMotion || (!_motion.isAnimating && !reduced)) {
      _reducedMotion = reduced;
      if (reduced) {
        _motion.stop();
        _motion.value = 0;
      } else {
        _motion.repeat();
      }
    }
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  double _smooth(double value) {
    final x = value.clamp(0.0, 1.0).toDouble();
    return x * x * (3 - 2 * x);
  }

  Widget _rabbit(_RabbitSprite rabbit, Rect frame, double time) {
    final start = Offset(
      rabbit.bounds.center.dx / 736,
      (rabbit.bounds.center.dy - 125) / 1040,
    );
    final phase = (time + rabbit.delay) % 1;
    final progress = _reducedMotion ? 0.0 : _smooth((phase - .08) / .76);
    final opacity = _reducedMotion ? 1.0 :
        _smooth(phase / .08) * (1 - _smooth((phase - .84) / .16));
    final hopPhase = (progress * 3) % 1;
    final hop = _reducedMotion ? 0.0 : math.sin(hopPhase * math.pi);
    final position = Offset.lerp(start, rabbit.destination, progress)!;
    final scale = 1 + (rabbit.scale - 1) * progress;
    final width = rabbit.bounds.width / 736 * frame.width * scale;
    final height = rabbit.bounds.height / 1040 * frame.height * scale;
    final ground = Offset(frame.left + position.dx * frame.width,
        frame.top + position.dy * frame.height + height * .43);
    final center = Offset(ground.dx, ground.dy - height * .43 -
        hop * frame.width * (.085 + progress * .045));
    final tilt = _reducedMotion ? 0.0 : math.sin(hopPhase * math.pi * 2) * .085;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: ground.dx - width * .39,
          top: ground.dy - height * .035,
          width: width * .78,
          height: math.max(2.0, height * .09),
          child: Opacity(
            opacity: (opacity * (.24 - hop * .12)).clamp(0.0, 1.0).toDouble(),
            child: DecoratedBox(decoration: BoxDecoration(
              color: const Color(0xff20341c),
              borderRadius: BorderRadius.circular(100),
              boxShadow: const [BoxShadow(color: Color(0xff20341c), blurRadius: 5)],
            )),
          ),
        ),
        Positioned(
          left: center.dx - width / 2,
          top: center.dy - height / 2,
          width: width,
          height: height,
          child: Opacity(
            opacity: opacity,
            child: Transform.rotate(
              angle: tilt,
              child: Image.asset('assets/images/${rabbit.asset}', fit: BoxFit.fill,
                filterQuality: FilterQuality.medium, excludeFromSemantics: true),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: 'Rabbits hop toward you from the photographed meadow',
    child: ExcludeSemantics(
      child: LayoutBuilder(builder: (context, constraints) {
        final width = math.min(290.0, math.max(1.0, constraints.maxWidth - 36));
        final height = width * 1040 / 736;
        final frame = Rect.fromLTWH((constraints.maxWidth - width) / 2, 10, width, height);
        return SizedBox(
          width: double.infinity,
          height: height + 105,
          child: AnimatedBuilder(
            animation: _motion,
            builder: (context, _) => Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fromRect(
                  rect: frame,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.asset('assets/images/meadow_scene.jpg',
                      fit: BoxFit.fill, filterQuality: FilterQuality.medium),
                  ),
                ),
                for (final rabbit in _rabbits)
                  _rabbit(rabbit, frame, _motion.value),
              ],
            ),
          ),
        );
      }),
    ),
  );
}

class _RabbitSprite {
  final String asset;
  final Rect bounds;
  final Offset destination;
  final double delay;
  final double scale;
  const _RabbitSprite(this.asset, this.bounds, this.destination,
      this.delay, this.scale);
}
