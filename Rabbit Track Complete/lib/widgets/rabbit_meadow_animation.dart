import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Photo layers move in short, grounded hops toward the viewer.
class RabbitMeadowAnimation extends StatefulWidget {
  const RabbitMeadowAnimation({super.key});

  @override
  State<RabbitMeadowAnimation> createState() => _RabbitMeadowAnimationState();
}

class _RabbitMeadowAnimationState extends State<RabbitMeadowAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _motion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 7000),
  );
  bool _reducedMotion = false;
  bool _loading = false;
  bool _assetsReady = false;

  // Bounds and ear pivots use coordinates in the original photograph.
  static const _rabbits = [
    _RabbitSprite(
      'meadow_grey',
      Rect.fromLTWH(100, 664, 119, 74),
      [.756, .351],
      Offset(.22, 1),
      .14,
      2.5,
      -1,
    ),
    _RabbitSprite(
      'meadow_black',
      Rect.fromLTWH(563, 756, 64, 77),
      [.391, .273],
      Offset(.82, 1),
      .32,
      2.7,
      1,
    ),
    _RabbitSprite(
      'meadow_front',
      Rect.fromLTWH(383, 847, 80, 121),
      [.45, .364, .65, .38],
      Offset(.48, 1),
      0,
      3.2,
      -1,
    ),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reducedMotion = MediaQuery.of(context).disableAnimations;
    if (!_loading) {
      _loading = true;
      _prepareImages();
    }
    _syncMotion();
  }

  Future<void> _prepareImages() async {
    final names = <String>[
      'meadow_scene.jpg',
      for (final rabbit in _rabbits) ...[
        '${rabbit.name}.png',
        '${rabbit.name}_body.png',
        for (var i = 0; i < rabbit.pivots.length; i++)
          '${rabbit.name}_ear_${i + 1}.png',
      ],
    ];
    await Future.wait(
      names.map(
        (name) => precacheImage(AssetImage('assets/images/$name'), context),
      ),
    );
    if (!mounted) return;
    setState(() => _assetsReady = true);
    _syncMotion();
  }

  void _syncMotion() {
    if (_reducedMotion || !_assetsReady) {
      _motion.stop();
      _motion.value = 0;
    } else if (!_motion.isAnimating) {
      _motion.repeat();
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

  Widget _photo(String name) => Image.asset(
    'assets/images/$name.png',
    fit: BoxFit.fill,
    filterQuality: FilterQuality.medium,
    excludeFromSemantics: true,
  );

  Widget _pose(_RabbitSprite rabbit, double flight, double contact) {
    final arc = math.sin(math.pi * flight);
    final spring = math.sin(math.pi * contact);
    final earLag =
        arc * .12 + math.sin(2 * math.pi * flight) * .055 - spring * .04;
    return Stack(
      clipBehavior: Clip.none,
      fit: StackFit.expand,
      children: [
        _photo('${rabbit.name}_body'),
        for (var i = 0; i < rabbit.pivots.length; i++)
          Transform.rotate(
            alignment: Alignment(
              2 * rabbit.pivots[i].dx - 1,
              2 * rabbit.pivots[i].dy - 1,
            ),
            angle: rabbit.pivots.length == 2
                ? earLag * (i == 0 ? -.75 : .75)
                : earLag * -rabbit.direction,
            child: _photo('${rabbit.name}_ear_${i + 1}'),
          ),
      ],
    );
  }

  Widget _rabbit(
    _RabbitSprite rabbit,
    Rect frame,
    double stageHeight,
    double time,
  ) {
    const hops = 7;
    final still = _reducedMotion || !_assetsReady;
    final phase = (time + rabbit.delay) % 1;
    final travel = still
        ? 0.0
        : ((phase - .055) / .77).clamp(0.0, 1.0).toDouble();
    final hopPosition = travel * hops;
    final slot = math.min(hopPosition.floor(), hops - 1);
    final local = (hopPosition - slot).clamp(0.0, 1.0).toDouble();
    // Flight is ballistic. During the contact interval the feet stay planted.
    final flight = still
        ? 0.0
        : ((local - .13) / .72).clamp(0.0, 1.0).toDouble();
    final contact = still
        ? 0.0
        : phase <= .055
        ? (phase / .055) * (.15 / .28)
        : local > .85
        ? (local - .85) / .28
        : local < .13
        ? (local + .15) / .28
        : 0.0;
    final progress = still ? 0.0 : (slot + flight) / hops;
    final arc = 4 * flight * (1 - flight);
    final compression = math.sin(math.pi * contact.clamp(0.0, 1.0).toDouble());
    final stretch = math.sin(math.pi * flight);
    final scale = 1 + (rabbit.scale - 1) * progress;
    final width = rabbit.bounds.width / 736 * frame.width * scale;
    final height = rabbit.bounds.height / 1163 * frame.height * scale;
    final startX = frame.left + rabbit.bounds.center.dx / 736 * frame.width;
    final endX = frame.left + rabbit.destination.dx * frame.width;
    final startY =
        frame.top + (rabbit.bounds.bottom - 125) / 1163 * frame.height;
    final endHeight = rabbit.bounds.height / 1163 * frame.height * rabbit.scale;
    // The last landing is below the stage, so the loop resets out of view.
    final endY = stageHeight + endHeight * 1.35;
    final ground = Offset(
      startX + (endX - startX) * progress,
      startY + (endY - startY) * progress,
    );
    final lift = still ? 0.0 : frame.width * (.045 + .045 * progress) * arc;
    final opacity = still ? 1.0 : _smooth(phase / .025);
    final pitch = still
        ? 0.0
        : math.sin(2 * math.pi * flight) * .105 * rabbit.direction;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: ground.dx - width * .43,
          top: ground.dy - height * .055,
          width: width * .86,
          height: math.max(3.0, height * .15),
          child: Opacity(
            opacity: opacity * (.9 - .42 * arc),
            child: const DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [Color(0x66172714), Color(0x00172714)],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          left: ground.dx - width / 2,
          top: ground.dy - height - lift,
          width: width,
          height: height,
          child: Opacity(
            opacity: opacity,
            child: Transform.rotate(
              alignment: Alignment.bottomCenter,
              angle: pitch,
              child: Transform(
                alignment: Alignment.bottomCenter,
                transform: Matrix4.diagonal3Values(
                  1 + .045 * compression - .018 * stretch,
                  1 - .085 * compression + .025 * stretch,
                  1,
                ),
                child: still
                    ? _photo(rabbit.name)
                    : _pose(rabbit, flight, contact),
              ),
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
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = math.min(
            275.0,
            math.max(1.0, constraints.maxWidth - 36),
          );
          final height = width * 1163 / 736;
          final stageHeight = height + 65;
          final frame = Rect.fromLTWH(
            (constraints.maxWidth - width) / 2,
            10,
            width,
            height,
          );
          return SizedBox(
            width: double.infinity,
            height: stageHeight,
            child: ClipRect(
              child: Stack(
                children: [
                  Positioned.fromRect(
                    rect: frame,
                    child: RepaintBoundary(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Image.asset(
                          'assets/images/meadow_scene.jpg',
                          fit: BoxFit.fill,
                          filterQuality: FilterQuality.medium,
                        ),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: AnimatedBuilder(
                      animation: _motion,
                      builder: (context, _) => Stack(
                        clipBehavior: Clip.none,
                        children: [
                          ClipPath(
                            clipper: _PhotoFrameClipper(frame),
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                for (final rabbit in _rabbits.take(2))
                                  _rabbit(
                                    rabbit,
                                    frame,
                                    stageHeight,
                                    _motion.value,
                                  ),
                              ],
                            ),
                          ),
                          _rabbit(
                            _rabbits.last,
                            frame,
                            stageHeight,
                            _motion.value,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    ),
  );
}

class _PhotoFrameClipper extends CustomClipper<Path> {
  final Rect frame;
  const _PhotoFrameClipper(this.frame);

  @override
  Path getClip(Size size) =>
      Path()
        ..addRRect(RRect.fromRectAndRadius(frame, const Radius.circular(20)));

  @override
  bool shouldReclip(covariant _PhotoFrameClipper oldClipper) =>
      frame != oldClipper.frame;
}

class _RabbitSprite {
  final String name;
  final Rect bounds;
  final List<double> earPivots;
  final Offset destination;
  final double delay;
  final double scale;
  final int direction;
  const _RabbitSprite(
    this.name,
    this.bounds,
    this.earPivots,
    this.destination,
    this.delay,
    this.scale,
    this.direction,
  );

  List<Offset> get pivots => [
    for (var i = 0; i < earPivots.length; i += 2)
      Offset(earPivots[i], earPivots[i + 1]),
  ];
}
