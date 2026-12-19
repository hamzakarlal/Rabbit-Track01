import 'dart:math' as math;

import 'package:flutter/material.dart';

/// An illustrated meadow for the welcome screen.
class RabbitMeadowAnimation extends StatefulWidget {
  const RabbitMeadowAnimation({super.key});

  @override
  State<RabbitMeadowAnimation> createState() => _RabbitMeadowAnimationState();
}

class _RabbitMeadowAnimationState extends State<RabbitMeadowAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _motion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 8500),
  );
  bool _reducedMotion = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = MediaQuery.of(context).disableAnimations;
    if (reduced != _reducedMotion || (!_motion.isAnimating && !reduced)) {
      _reducedMotion = reduced;
      if (reduced) {
        _motion.stop();
        _motion.value = .78;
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

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: 'A rabbit hops through a meadow and peeks toward you',
    child: ExcludeSemantics(
      child: SizedBox(
        width: double.infinity,
        height: 260,
        child: CustomPaint(painter: _MeadowPainter(_motion)),
      ),
    ),
  );
}

class _MeadowPainter extends CustomPainter {
  final Animation<double> motion;
  _MeadowPainter(this.motion) : super(repaint: motion);

  static const _width = 600.0;
  static const _height = 325.0;
  double get t => motion.value;
  double _smooth(double v) {
    final x = v.clamp(0.0, 1.0).toDouble();
    return x * x * (3 - 2 * x);
  }

  double _range(double a, double b) => _smooth((t - a) / (b - a));

  void _oval(Canvas c, Rect r, Color color) =>
      c.drawOval(r, Paint()..color = color);

  void _shade(Canvas c, Path path, Rect bounds, List<Color> colors,
      {Alignment begin = Alignment.topLeft, Alignment end = Alignment.bottomRight}) {
    c.drawPath(path, Paint()
      ..shader = LinearGradient(begin: begin, end: end, colors: colors)
          .createShader(bounds));
  }

  Path _hill(double start, List<double> curves) {
    final p = Path()..moveTo(0, start);
    for (var i = 0; i < curves.length; i += 4) {
      p.quadraticBezierTo(curves[i], curves[i + 1], curves[i + 2], curves[i + 3]);
    }
    return p..lineTo(_width, _height)..lineTo(0, _height)..close();
  }

  void _cloud(Canvas c, double x, double y, double s) {
    c.save();
    c.translate(x, y);
    c.scale(s);
    final p = Path()..moveTo(-42, 8)
      ..cubicTo(-48, -3, -35, -11, -24, -9)
      ..cubicTo(-20, -26, 4, -29, 13, -12)
      ..cubicTo(28, -18, 40, -7, 39, 1)
      ..cubicTo(54, 2, 52, 12, 40, 13)
      ..lineTo(-35, 13)..quadraticBezierTo(-42, 13, -42, 8)..close();
    _shade(c, p, const Rect.fromLTWH(-45, -28, 100, 42),
        const [Color(0xfffff9e7), Color(0xffe5edda)]);
    c.restore();
  }

  void _grass(Canvas c, {required bool front}) {
    final random = math.Random(front ? 31 : 15);
    final count = front ? 175 : 105;
    for (var i = 0; i < count; i++) {
      final x = random.nextDouble() * _width;
      final base = front ? 291 + random.nextDouble() * 39 : 261 + random.nextDouble() * 28;
      final h = (front ? 10 : 5) + random.nextDouble() * (front ? 26 : 13);
      final sway = math.sin(t * math.pi * 2 + x * .035) * (front ? 3.5 : 2);
      final lean = (random.nextDouble() - .5) * 12 + sway;
      final p = Path()..moveTo(x - 1.4, base)
        ..quadraticBezierTo(x + lean * .2, base - h * .65, x + lean, base - h)
        ..quadraticBezierTo(x + lean * .5 + 1, base - h * .5, x + 1.8, base)..close();
      c.drawPath(p, Paint()..color = (front
          ? const [Color(0xff385f40), Color(0xff52764a), Color(0xff729354)]
          : const [Color(0xff789951), Color(0xff92ad63), Color(0xff668b4b)])[i % 3]);
    }
  }

  void _flower(Canvas c, double x, double y, double s, Color color) {
    final sway = math.sin(t * math.pi * 2 + x * .07) * 2;
    c.drawLine(Offset(x, y + 14 * s), Offset(x + sway, y),
        Paint()..color = const Color(0xff496e40)..strokeWidth = 1.6 * s);
    for (var i = 0; i < 5; i++) {
      final a = i * math.pi * 2 / 5;
      final center = Offset(x + sway + math.cos(a) * 3.3 * s,
          y + math.sin(a) * 3.3 * s);
      _oval(c, Rect.fromCircle(center: center, radius: 2.7 * s), color);
    }
    _oval(c, Rect.fromCircle(center: Offset(x + sway, y), radius: 2 * s),
        const Color(0xffd99b3e));
  }

  void _distantGrove(Canvas c, double x, double y, double scale) {
    c.save();
    c.translate(x, y);
    c.scale(scale);
    for (final tree in const [Offset(-12, 1), Offset(0, -3), Offset(12, 2)]) {
      c.drawLine(tree, tree + const Offset(0, -9),
          Paint()..color = const Color(0xff637c52)..strokeWidth = 1.8);
      _oval(c, Rect.fromCenter(center: tree + const Offset(0, -11), width: 12, height: 17),
          const Color(0xff698d59));
      _oval(c, Rect.fromCenter(center: tree + const Offset(-2, -13), width: 7, height: 11),
          const Color(0xff83a367));
    }
    c.restore();
  }

  void _fur(Canvas c, Path silhouette, Rect area, int seed, int count) {
    final random = math.Random(seed);
    c.save();
    c.clipPath(silhouette);
    final light = Paint()..color = const Color(0x55eee0be)
      ..style = PaintingStyle.stroke..strokeWidth = .75..strokeCap = StrokeCap.round;
    final dark = Paint()..color = const Color(0x22604f3e)
      ..style = PaintingStyle.stroke..strokeWidth = .65..strokeCap = StrokeCap.round;
    for (var i = 0; i < count; i++) {
      final x = area.left + random.nextDouble() * area.width;
      final y = area.top + random.nextDouble() * area.height;
      final stroke = Path()..moveTo(x, y)
        ..quadraticBezierTo(x + 1, y + 1.4, x + 3 + random.nextDouble() * 2, y + 2);
      c.drawPath(stroke, i.isEven ? light : dark);
    }
    c.restore();
  }

  void _ear(Canvas c, Offset at, double angle, double length, double width) {
    c.save();
    c.translate(at.dx, at.dy);
    c.rotate(angle);
    final outer = Path()..moveTo(-width * .38, 0)
      ..cubicTo(-width * .75, -length * .44, -width * .6, -length, 0, -length)
      ..cubicTo(width * .64, -length * .98, width * .7, -length * .43, width * .38, 0)
      ..quadraticBezierTo(0, width * .2, -width * .38, 0)..close();
    _shade(c, outer, Rect.fromLTWH(-width * .7, -length, width * 1.4, length),
        const [Color(0xffc1b9a7), Color(0xff867f70), Color(0xff625e51)]);
    final inner = Path()..moveTo(-width * .17, -length * .14)
      ..cubicTo(-width * .45, -length * .48, -width * .38, -length * .87, 0, -length * .9)
      ..cubicTo(width * .38, -length * .84, width * .35, -length * .42, width * .15, -length * .14)
      ..close();
    _shade(c, inner, Rect.fromLTWH(-width / 2, -length, width, length),
        const [Color(0xffd5a297), Color(0xffb98277)]);
    c.restore();
  }

  void _sideRabbit(Canvas c, double x, double y, double hop, double phase) {
    c.save();
    c.translate(x, y);
    c.scale(1.35);
    final squash = 1 - .11 * math.pow(math.cos(phase * math.pi), 12).toDouble();
    c.scale(1 + (1 - squash) * .55, squash);
    final lag = math.sin(phase * math.pi * 2) * .15;
    // Tail, far ear and rear feet sit behind the body.
    _oval(c, const Rect.fromLTWH(-46, -29, 20, 20), const Color(0xffd9d3bd));
    _ear(c, const Offset(17, -43), -.65 + lag, 39, 11);
    _oval(c, Rect.fromCenter(center: Offset(-17 - hop * 3, -5), width: 34, height: 10),
        const Color(0xff716b5b));
    final body = Path()..moveTo(-37, -18)
      ..cubicTo(-40, -38, -19, -48, 2, -39)
      ..cubicTo(18, -36, 22, -20, 14, -10)
      ..cubicTo(1, -1, -24, 1, -37, -18)..close();
    _shade(c, body, const Rect.fromLTWH(-40, -48, 62, 50),
        const [Color(0xffc9c1ad), Color(0xff9c9480), Color(0xff716a59)]);
    _fur(c, body, const Rect.fromLTWH(-39, -45, 60, 45), 4, 75);
    _oval(c, const Rect.fromLTWH(-2, -18, 22, 12), const Color(0xffc8bba0));
    _oval(c, Rect.fromCenter(center: Offset(-20 + hop * 3, -15), width: 27, height: 23),
        const Color(0xffa79d86));
    _oval(c, Rect.fromCenter(center: Offset(-13 - hop * 5, -3), width: 30, height: 8),
        const Color(0xffafa58d));
    _oval(c, Rect.fromCenter(center: Offset(13 + hop * 5, -5), width: 15, height: 9),
        const Color(0xffbdb39c));
    _ear(c, const Offset(13, -41), .12 + lag, 42, 12);
    final head = Path()..moveTo(5, -37)
      ..cubicTo(8, -51, 29, -54, 35, -42)
      ..cubicTo(40, -35, 48, -32, 44, -26)
      ..cubicTo(38, -18, 20, -17, 11, -25)..close();
    _shade(c, head, const Rect.fromLTWH(4, -53, 43, 37),
        const [Color(0xffd2c9b3), Color(0xffa59a83), Color(0xff817663)]);
    _fur(c, head, const Rect.fromLTWH(5, -52, 40, 32), 8, 28);
    _oval(c, const Rect.fromLTWH(31, -31, 13, 10), const Color(0xffd4c6aa));
    _oval(c, const Rect.fromLTWH(24, -40, 7, 8), const Color(0xff352f26));
    _oval(c, const Rect.fromLTWH(26, -39, 2.4, 2.4), const Color(0xfffff0d5));
    _oval(c, const Rect.fromLTWH(41, -30, 5, 4), const Color(0xff806257));
    c.restore();
  }

  void _peekRabbit(Canvas c, double x, double y, double rise) {
    c.save();
    c.translate(x, y + (1 - rise) * 75);
    c.scale(1.5);
    final wiggle = math.sin(t * math.pi * 8) * .035;
    _ear(c, const Offset(-14, -37), -.19 + wiggle, 49, 16);
    _ear(c, const Offset(14, -37), .18 - wiggle, 49, 16);
    _oval(c, const Rect.fromLTWH(-29, -33, 58, 58), const Color(0xffa39983));
    final head = Path()..moveTo(-32, -27)
      ..cubicTo(-33, -49, -14, -54, 0, -52)
      ..cubicTo(18, -54, 34, -43, 33, -23)
      ..cubicTo(31, -7, 14, 1, 0, 2)
      ..cubicTo(-17, 1, -31, -9, -32, -27)..close();
    _shade(c, head, const Rect.fromLTWH(-34, -54, 68, 58),
        const [Color(0xffd0c6ae), Color(0xffa99c83), Color(0xff827662)]);
    _fur(c, head, const Rect.fromLTWH(-34, -53, 68, 57), 12, 60);
    for (final side in [-1.0, 1.0]) {
      _oval(c, Rect.fromCenter(center: Offset(side * 20, -30), width: 8, height: 11),
          const Color(0xff342f27));
      _oval(c, Rect.fromCenter(center: Offset(side * 20 - 1.5, -33), width: 3, height: 3),
          const Color(0xfffff3d8));
      _oval(c, Rect.fromCenter(center: Offset(side * 9, -15), width: 18, height: 13),
          const Color(0xffd5c5a7));
      for (var i = 0; i < 3; i++) {
        c.drawLine(Offset(side * 13, -15 + i * 2),
          Offset(side * (38 + i * 2), -21 + i * 6),
          Paint()..color = const Color(0x88705f4d)..strokeWidth = .85);
      }
    }
    final nose = Path()..moveTo(-5, -20)..quadraticBezierTo(0, -23, 5, -20)
      ..quadraticBezierTo(3, -15, 0, -14)..quadraticBezierTo(-4, -16, -5, -20)..close();
    c.drawPath(nose, Paint()..color = const Color(0xff876355));
    c.drawPath(Path()..moveTo(0, -15)..quadraticBezierTo(-1, -10, -5, -9)
      ..moveTo(0, -15)..quadraticBezierTo(1, -10, 5, -9),
      Paint()..color = const Color(0xff806653)..style = PaintingStyle.stroke
        ..strokeWidth = 1..strokeCap = StrokeCap.round);
    c.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final c = canvas;
    c.save();
    c.scale(size.width / _width, size.height / _height);
    c.clipRect(const Rect.fromLTWH(0, 0, _width, _height));
    final sky = const Rect.fromLTWH(0, 0, _width, _height);
    c.drawRect(sky, Paint()..shader = const LinearGradient(
      begin: Alignment.topCenter, end: Alignment.bottomCenter,
      colors: [Color(0xffacd3ce), Color(0xffe9e9c9), Color(0xffd4dda5)],
    ).createShader(sky));
    _oval(c, const Rect.fromLTWH(449, 18, 63, 63), const Color(0x33fff1be));
    _oval(c, const Rect.fromLTWH(457, 26, 47, 47), const Color(0xffffedb2));
    final drift = math.sin(t * math.pi * 2) * 12;
    _cloud(c, 92 + drift, 47, .82);
    _cloud(c, 315 + drift * .6, 32, .58);
    _shade(c, _hill(151, [100, 91, 208, 133, 310, 164, 402, 116, 508, 94, 600, 139]),
        sky, const [Color(0xff9cba88), Color(0xff759961)],
        begin: Alignment.topCenter, end: Alignment.bottomCenter);
    _distantGrove(c, 81, 124, .63);
    _distantGrove(c, 109, 121, .48);
    _distantGrove(c, 533, 122, .65);
    _shade(c, _hill(181, [108, 135, 214, 177, 340, 195, 440, 151, 530, 136, 600, 163]),
        sky, const [Color(0xffa6bf74), Color(0xff77964e)],
        begin: Alignment.topCenter, end: Alignment.bottomCenter);
    _shade(c, _hill(219, [130, 188, 246, 218, 400, 229, 600, 194]),
        const Rect.fromLTWH(0, 190, 600, 135),
        const [Color(0xffa0b965), Color(0xff62854a)],
        begin: Alignment.topCenter, end: Alignment.bottomCenter);
    final trail = Path()..moveTo(0, 203)
      ..cubicTo(76, 199, 132, 200, 174, 211)
      ..cubicTo(116, 205, 65, 208, 0, 215)..close();
    c.drawPath(trail, Paint()..color = const Color(0x5595a55f));
    final flecks = math.Random(46);
    for (var i = 0; i < 220; i++) {
      final x = flecks.nextDouble() * _width;
      final y = 222 + flecks.nextDouble() * 58;
      c.drawLine(Offset(x, y), Offset(x + 1.5 + flecks.nextDouble() * 2, y - .7),
          Paint()..color = i.isEven ? const Color(0x448fa75a) : const Color(0x446e904e)
            ..strokeWidth = .8);
    }
    _grass(c, front: false);

    // Four eased bounds, then a turn and a rise from behind the grass.
    final run = ((t - .025) / .55).clamp(0.0, 1.0).toDouble();
    final step = run * 4;
    final index = math.min(step.floor(), 3);
    final phase = (step - index).clamp(0.0, 1.0).toDouble();
    final arc = math.sin(phase * math.pi);
    final x = 54 + (index + _smooth(phase)) * 104;
    final sideAlpha = _range(0, .035) * (1 - _range(.575, .64));
    if (sideAlpha > 0) {
      _oval(c, Rect.fromCenter(center: Offset(x, 258), width: 65 - arc * 18, height: 9),
          Color.fromARGB((65 * sideAlpha).round(), 45, 64, 35));
      c.saveLayer(null, Paint()..color = Color.fromRGBO(255, 255, 255, sideAlpha));
      _sideRabbit(c, x, 257 - arc * 43, arc, phase);
      c.restore();
    }
    final peek = _range(.59, .75) * (1 - _range(.89, 1));
    if (peek > 0) _peekRabbit(c, 470, 271, peek);

    // The foreground covers the rabbit's body as it peeks.
    _shade(c, _hill(280, [90, 269, 195, 280, 315, 286, 422, 271, 510, 266, 600, 279]),
        const Rect.fromLTWH(0, 266, 600, 59),
        const [Color(0xff799a50), Color(0xff466f42)],
        begin: Alignment.topCenter, end: Alignment.bottomCenter);
    _grass(c, front: true);
    const flowers = [Color(0xfff8e3ad), Color(0xffe8a17c), Color(0xfff0e6cc)];
    for (var i = 0; i < 19; i++) {
      final x = (i * 73.7 + 16) % _width;
      _flower(c, x, 286 + (i * 17 % 29).toDouble(), .65 + (i % 3) * .17, flowers[i % 3]);
    }
    c.restore();
  }

  @override
  bool shouldRepaint(covariant _MeadowPainter oldDelegate) => oldDelegate.motion != motion;
}
