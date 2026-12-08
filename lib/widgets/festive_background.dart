import 'dart:math';
import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

class FestiveBackgroundController extends ChangeNotifier {
  int _burstNonce = 0;
  int _lastWaveCount = 3;
  int get burstNonce => _burstNonce;
  int get lastWaveCount => _lastWaveCount;

  void triggerFireworkBurst({int waves = 5}) {
    _lastWaveCount = waves;
    _burstNonce += 1;
    notifyListeners();
  }
}

class FestiveBackground extends StatefulWidget {
  final Widget child;
  final bool animationsEnabled;
  final FestiveBackgroundController? controller;

  const FestiveBackground({
    super.key,
    required this.child,
    this.animationsEnabled = true,
    this.controller,
  });

  @override
  State<FestiveBackground> createState() => _FestiveBackgroundState();
}

class _FestiveBackgroundState extends State<FestiveBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ticker;
  final Random _random = Random(2026);
  final List<_Snowflake> _snowflakes = [];
  final List<_TwinkleStar> _stars = [];
  final List<_FireworkBurst> _bursts = [];
  double _lastTickSeconds = 0;

  @override
  void initState() {
    super.initState();

    for (int i = 0; i < 30; i++) {
      _snowflakes.add(_Snowflake(
        x: _random.nextDouble(),
        y: _random.nextDouble(),
        radius: _random.nextDouble() * 2.4 + 1.0,
        speed: _random.nextDouble() * 0.08 + 0.03,
        driftPhase: _random.nextDouble() * pi * 2,
        opacity: _random.nextDouble() * 0.55 + 0.25,
        isGold: i % 4 == 0,
      ));
    }

    for (int i = 0; i < 18; i++) {
      _stars.add(_TwinkleStar(
        x: _random.nextDouble(),
        y: _random.nextDouble() * 0.72,
        size: _random.nextDouble() * 3.0 + 2.0,
        phase: _random.nextDouble() * pi * 2,
        speed: _random.nextDouble() * 2.2 + 1.2,
      ));
    }

    _ticker = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    );

    if (widget.animationsEnabled) {
      _ticker.repeat();
    }
    widget.controller?.addListener(_onBurstTriggered);
  }

  void _onBurstTriggered() {
    if (!widget.animationsEnabled || !mounted) return;
    _spawnFireworks(count: widget.controller?.lastWaveCount ?? 5);
  }

  void _spawnFireworks({int count = 1}) {
    final palette = [
      AppColors.primaryOrange,
      AppColors.primaryOrangeGradient,
      AppColors.accentGold,
      AppColors.textWhite,
    ];
    for (int i = 0; i < count; i++) {
      _bursts.add(_FireworkBurst(
        cx: 0.15 + _random.nextDouble() * 0.70,
        cy: 0.10 + _random.nextDouble() * 0.35,
        color: palette[_random.nextInt(palette.length)],
        age: 0.0,
        maxAge: 1.4 + _random.nextDouble() * 0.6,
        sparks: List.generate(14, (idx) {
          final angle = (2 * pi / 14) * idx + _random.nextDouble() * 0.2;
          final speed = 0.06 + _random.nextDouble() * 0.09;
          return Offset(cos(angle) * speed, sin(angle) * speed);
        }),
      ));
    }
  }

  @override
  void didUpdateWidget(covariant FestiveBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_onBurstTriggered);
      widget.controller?.addListener(_onBurstTriggered);
    }
    if (widget.animationsEnabled != oldWidget.animationsEnabled) {
      if (widget.animationsEnabled) {
        _ticker.repeat();
      } else {
        _ticker.stop();
        _bursts.clear();
      }
    }
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_onBurstTriggered);
    _ticker.dispose();
    super.dispose();
  }

  void _advanceParticles() {
    final currentSeconds = _ticker.value * 12.0;
    double dt = currentSeconds - _lastTickSeconds;
    if (dt < 0) dt += 12.0;
    if (dt > 0.1) dt = 0.016;
    _lastTickSeconds = currentSeconds;

    if (!widget.animationsEnabled) return;

    // Gentle occasional firework burst
    if (_bursts.length < 2 && _random.nextDouble() < 0.012) {
      _spawnFireworks(count: 1);
    }

    for (final burst in _bursts) {
      burst.age += dt;
    }
    _bursts.removeWhere((b) => b.age >= b.maxAge);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.bgDark,
        gradient: RadialGradient(
          center: Alignment(0, -0.65),
          radius: 1.15,
          colors: [
            Color(0xFF2A180B),
            Color(0xFF161210),
            AppColors.bgDark,
          ],
          stops: [0.0, 0.45, 1.0],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: widget.animationsEnabled
                ? AnimatedBuilder(
                    animation: _ticker,
                    builder: (context, _) {
                      _advanceParticles();
                      return CustomPaint(
                        painter: _FestivePainter(
                          snowflakes: _snowflakes,
                          stars: _stars,
                          bursts: _bursts,
                          progress: _ticker.value,
                          animate: true,
                        ),
                      );
                    },
                  )
                : CustomPaint(
                    painter: _FestivePainter(
                      snowflakes: _snowflakes,
                      stars: _stars,
                      bursts: const [],
                      progress: 0.0,
                      animate: false,
                    ),
                  ),
          ),
          widget.child,
        ],
      ),
    );
  }
}

class _Snowflake {
  final double x;
  final double y;
  final double radius;
  final double speed;
  final double driftPhase;
  final double opacity;
  final bool isGold;

  _Snowflake({
    required this.x,
    required this.y,
    required this.radius,
    required this.speed,
    required this.driftPhase,
    required this.opacity,
    required this.isGold,
  });
}

class _TwinkleStar {
  final double x;
  final double y;
  final double size;
  final double phase;
  final double speed;

  _TwinkleStar({
    required this.x,
    required this.y,
    required this.size,
    required this.phase,
    required this.speed,
  });
}

class _FireworkBurst {
  final double cx;
  final double cy;
  final Color color;
  double age;
  final double maxAge;
  final List<Offset> sparks;

  _FireworkBurst({
    required this.cx,
    required this.cy,
    required this.color,
    required this.age,
    required this.maxAge,
    required this.sparks,
  });
}

class _FestivePainter extends CustomPainter {
  final List<_Snowflake> snowflakes;
  final List<_TwinkleStar> stars;
  final List<_FireworkBurst> bursts;
  final double progress;
  final bool animate;

  _FestivePainter({
    required this.snowflakes,
    required this.stars,
    required this.bursts,
    required this.progress,
    required this.animate,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress * 2 * pi;

    // 1. Twinkling 4-point stars
    for (final star in stars) {
      final twinkle =
          animate ? (0.35 + 0.65 * (0.5 + 0.5 * sin(t * star.speed + star.phase))) : 0.45;
      final cx = star.x * size.width;
      final cy = star.y * size.height;
      final s = star.size * (animate ? (0.85 + 0.3 * twinkle) : 0.9);
      final paint = Paint()
        ..color = AppColors.accentGold.withValues(alpha: 0.45 * twinkle)
        ..style = PaintingStyle.fill;

      final path = Path()
        ..moveTo(cx, cy - s)
        ..quadraticBezierTo(cx, cy, cx + s, cy)
        ..quadraticBezierTo(cx, cy, cx, cy + s)
        ..quadraticBezierTo(cx, cy, cx - s, cy)
        ..quadraticBezierTo(cx, cy, cx, cy - s)
        ..close();
      canvas.drawPath(path, paint);
    }

    if (!animate) return;

    // 2. Fireworks (Salyut)
    for (final burst in bursts) {
      final life = (burst.age / burst.maxAge).clamp(0.0, 1.0);
      final alpha = (1.0 - life).clamp(0.0, 1.0);
      final originX = burst.cx * size.width;
      final originY = burst.cy * size.height;

      final sparkPaint = Paint()
        ..color = burst.color.withValues(alpha: alpha * 0.85)
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 2.0;

      for (final vel in burst.sparks) {
        final px = originX + vel.dx * size.width * life;
        final py = originY +
            vel.dy * size.height * life +
            (life * life * 24.0);
        final tailX = originX + vel.dx * size.width * (life * 0.72);
        final tailY = originY +
            vel.dy * size.height * (life * 0.72) +
            (life * life * 14.0);
        canvas.drawLine(Offset(tailX, tailY), Offset(px, py), sparkPaint);
        canvas.drawCircle(
          Offset(px, py),
          1.8 * alpha + 0.6,
          Paint()..color = AppColors.textWhite.withValues(alpha: alpha * 0.9),
        );
      }
    }

    // 3. Soft falling snowflakes (no expensive MaskFilter blur per flake)
    for (final flake in snowflakes) {
      final currentY = (flake.y + progress * flake.speed * 10) % 1.0;
      final currentX =
          (flake.x + sin(t + flake.driftPhase) * 0.015).clamp(0.0, 1.0);
      final paint = Paint()
        ..color = flake.isGold
            ? AppColors.accentGold.withValues(alpha: flake.opacity * 0.75)
            : AppColors.textWhite.withValues(alpha: flake.opacity * 0.55);

      canvas.drawCircle(
        Offset(currentX * size.width, currentY * size.height),
        flake.radius,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _FestivePainter oldDelegate) =>
      animate || oldDelegate.animate != animate;
}
