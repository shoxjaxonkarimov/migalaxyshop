import 'dart:math';
import 'package:flutter/material.dart';
import '../models/prize_model.dart';
import '../services/sound_service.dart';
import '../utils/app_colors.dart';
import '../utils/wheel_math.dart';
import 'prize_image.dart';

class LuckyWheel3D extends StatefulWidget {
  final List<PrizeModel> prizes;
  final String storeName;
  final String logoUrl;
  final bool animationsEnabled;
  final bool isSpinning;
  final double wheelSize;
  final VoidCallback? onCenterTap;

  const LuckyWheel3D({
    super.key,
    required this.prizes,
    this.storeName = 'MIGALAXYSHOP',
    this.logoUrl = '',
    this.animationsEnabled = true,
    this.isSpinning = false,
    this.wheelSize = 330,
    this.onCenterTap,
  });

  @override
  State<LuckyWheel3D> createState() => LuckyWheel3DState();
}

class LuckyWheel3DState extends State<LuckyWheel3D>
    with TickerProviderStateMixin {
  late final AnimationController _spinController;
  late final AnimationController _bulbController;
  late Animation<double> _rotationAnimation;

  double _currentAngle = 0.0;
  int _lastTickSector = -1;
  double _pointerBounce = 0.0;

  @override
  void initState() {
    super.initState();
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5200),
    );
    _rotationAnimation = AlwaysStoppedAnimation(_currentAngle);

    _spinController.addListener(() {
      final angle = _rotationAnimation.value;
      final count = widget.prizes.length;
      if (count > 0) {
        final currentSector = WheelMath.sectorIndexAtPointer(
          rotationAngle: angle,
          sectorCount: count,
        );
        if (currentSector != _lastTickSector) {
          _lastTickSector = currentSector;
          _pointerBounce = -0.22;
          if (_spinController.isAnimating) {
            SoundService.playTick(enabled: widget.animationsEnabled);
          }
        } else {
          _pointerBounce *= 0.82;
        }
      }
      if (mounted) {
        setState(() {
          _currentAngle = angle;
        });
      }
    });

    _bulbController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    if (widget.animationsEnabled) {
      _bulbController.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant LuckyWheel3D oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animationsEnabled != oldWidget.animationsEnabled) {
      if (widget.animationsEnabled) {
        _bulbController.repeat();
      } else {
        _bulbController.stop();
      }
    }
  }

  @override
  void dispose() {
    _spinController.dispose();
    _bulbController.dispose();
    super.dispose();
  }

  /// Spins the wheel smoothly to the exact [targetPrizeId] sector returned by the server.
  Future<void> spinToPrize(String targetPrizeId) async {
    final prizes = widget.prizes;
    if (prizes.isEmpty) return;

    final targetIndex = prizes.indexWhere((p) => p.prizeId == targetPrizeId);
    final resolvedIndex = targetIndex >= 0 ? targetIndex : 0;

    final jitter = (Random().nextDouble() * 2 - 1) * 0.2;
    final targetAngle = WheelMath.computeTargetAngle(
      currentAngle: _currentAngle,
      targetSectorIndex: resolvedIndex,
      sectorCount: prizes.length,
      extraFullTurns: 6,
      jitterRatio: jitter,
    );

    _rotationAnimation = Tween<double>(
      begin: _currentAngle,
      end: targetAngle,
    ).animate(
      CurvedAnimation(
        parent: _spinController,
        curve: Curves.easeOutQuart,
      ),
    );

    _spinController.reset();
    await _spinController.forward();
    SoundService.playWinFanfare(enabled: widget.animationsEnabled);

    if (mounted) {
      setState(() {
        _currentAngle = targetAngle;
        _pointerBounce = 0.0;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.wheelSize;
    final scale = (size / 330.0).clamp(0.82, 1.85);
    final prizes = widget.prizes;
    final innerSize = size * 0.84;

    return SizedBox(
      width: size,
      height: size + (24 * scale),
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          // 1. Golden 3D Outer Aura + Bezel + Rotating Wheel
          Positioned(
            top: 18 * scale,
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accentGold.withValues(
                      alpha: widget.isSpinning ? 0.55 : 0.35,
                    ),
                    blurRadius: widget.isSpinning ? 36 : 26,
                    spreadRadius: widget.isSpinning ? 6 : 2,
                  ),
                  BoxShadow(
                    color: AppColors.primaryOrange.withValues(alpha: 0.32),
                    blurRadius: 42,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // 3D Metallic Gold & Dark Bezel with Twinkling LED Bulbs
                  AnimatedBuilder(
                    animation: _bulbController,
                    builder: (context, _) {
                      return CustomPaint(
                        size: Size(size, size),
                        painter: _WheelBezelPainter(
                          bulbPhase: widget.animationsEnabled
                              ? _bulbController.value
                              : 0.0,
                          isSpinning: widget.isSpinning,
                        ),
                      );
                    },
                  ),

                  // Rotating Sectors + Crisp Icons & Labels
                  SizedBox(
                    width: innerSize,
                    height: innerSize,
                    child: Transform.rotate(
                      angle: _currentAngle,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CustomPaint(
                            size: Size(innerSize, innerSize),
                            painter: _WheelSectorsPainter(prizes: prizes),
                          ),
                          if (prizes.isNotEmpty)
                            ..._buildSectorItems(prizes, innerSize),
                        ],
                      ),
                    ),
                  ),

                  // 3D Specular Glass Overlay for Depth (non-rotating)
                  IgnorePointer(
                    child: Container(
                      width: innerSize,
                      height: innerSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          center: const Alignment(-0.35, -0.4),
                          radius: 0.95,
                          colors: [
                            Colors.white.withValues(alpha: 0.14),
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.25),
                          ],
                          stops: const [0.0, 0.52, 1.0],
                        ),
                      ),
                    ),
                  ),

                  // 3D Center MIGALAXYSHOP Medallion
                  _CenterBrandHub(
                    size: size * 0.25,
                    storeName: widget.storeName,
                    logoUrl: widget.logoUrl,
                    isSpinning: widget.isSpinning,
                    onTap: widget.onCenterTap,
                  ),
                ],
              ),
            ),
          ),

                  // 2. Top 3D Pointer with Bounce on Sector Tick
          Positioned(
            top: 0,
            child: Transform.rotate(
              angle: _pointerBounce,
              alignment: Alignment.topCenter,
              child: _TopPointer3D(scale: scale),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildSectorItems(List<PrizeModel> prizes, double innerSize) {
    final count = prizes.length;
    final sectorSweep = (2 * pi) / count;
    final radius = innerSize / 2;
    final scale = (widget.wheelSize / 330.0).clamp(0.82, 1.85);
    final iconSize = (count <= 6 ? 30.0 : 24.0) * scale;
    final labelFontSize = (count <= 6 ? 9.5 : 8.2) * scale;
    final itemDistance = radius * 0.68;

    return List.generate(count, (i) {
      final prize = prizes[i];
      // Sector i is centered at (-pi/2 + i * sectorSweep)
      final angle = -pi / 2 + i * sectorSweep;
      final dx = cos(angle) * itemDistance;
      final dy = sin(angle) * itemDistance;

      return Transform.translate(
        offset: Offset(dx, dy),
        child: Transform.rotate(
          angle: angle + pi / 2,
          child: SizedBox(
            width: radius * 0.48,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: iconSize + 8 * scale,
                  height: iconSize + 8 * scale,
                  padding: EdgeInsets.all(3.5 * scale),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.35),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.accentGold.withValues(alpha: 0.75),
                      width: 1.3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.4),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: PrizeImage(
                      prize: prize,
                      size: iconSize * 0.72,
                      fallbackColor: AppColors.textWhite,
                    ),
                  ),
                ),
                SizedBox(height: 3 * scale),
                Text(
                  prize.name,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.textWhite,
                    fontSize: labelFontSize,
                    fontWeight: FontWeight.w800,
                    height: 1.08,
                    shadows: const [
                      Shadow(
                        color: Colors.black,
                        blurRadius: 4,
                        offset: Offset(0, 1),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}

class _WheelBezelPainter extends CustomPainter {
  final double bulbPhase;
  final bool isSpinning;

  _WheelBezelPainter({
    required this.bulbPhase,
    required this.isSpinning,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = size.width / 2;

    // 3D metallic outer rim
    final rimPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFFFFE5A3),
          Color(0xFFFF9D00),
          Color(0xFF8C4A00),
          Color(0xFFFFD166),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: outerRadius));
    canvas.drawCircle(center, outerRadius, rimPaint);

    // Dark recessed track for LEDs
    final trackRadius = outerRadius * 0.94;
    canvas.drawCircle(
      center,
      trackRadius,
      Paint()..color = const Color(0xFF14100E),
    );

    // Inner golden ring
    canvas.drawCircle(
      center,
      outerRadius * 0.855,
      Paint()
        ..color = AppColors.accentGold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );

    // 24 New Year LED bulbs
    const bulbCount = 24;
    final bulbRadius = outerRadius * 0.90;
    final speedMul = isSpinning ? 4 : 2;
    final activeStep = (bulbPhase * bulbCount * speedMul).floor();

    for (int i = 0; i < bulbCount; i++) {
      final angle = (2 * pi / bulbCount) * i - pi / 2;
      final bx = center.dx + cos(angle) * bulbRadius;
      final by = center.dy + sin(angle) * bulbRadius;
      final isLit = (i + activeStep) % 2 == 0;

      if (isLit) {
        canvas.drawCircle(
          Offset(bx, by),
          6.0,
          Paint()..color = AppColors.accentGold.withValues(alpha: 0.35),
        );
      }

      canvas.drawCircle(
        Offset(bx, by),
        3.2,
        Paint()
          ..color = isLit
              ? (i % 3 == 0 ? AppColors.textWhite : AppColors.accentGold)
              : AppColors.primaryOrange.withValues(alpha: 0.45),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WheelBezelPainter oldDelegate) =>
      oldDelegate.bulbPhase != bulbPhase ||
      oldDelegate.isSpinning != isSpinning;
}

class _WheelSectorsPainter extends CustomPainter {
  final List<PrizeModel> prizes;

  _WheelSectorsPainter({required this.prizes});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    if (prizes.isEmpty) {
      canvas.drawCircle(
        center,
        radius,
        Paint()..color = AppColors.bgCard,
      );
      return;
    }

    final count = prizes.length;
    final sectorSweep = (2 * pi) / count;

    for (int i = 0; i < count; i++) {
      final startAngle = -pi / 2 + i * sectorSweep - sectorSweep / 2;
      final baseColor = AppColors.wheelSectorColors[
          (prizes[i].colorIndex >= 0 ? prizes[i].colorIndex : i) %
              AppColors.wheelSectorColors.length];

      final sectorPaint = Paint()
        ..shader = RadialGradient(
          colors: [
            Color.lerp(baseColor, Colors.white, 0.14) ?? baseColor,
            baseColor,
            Color.lerp(baseColor, Colors.black, 0.32) ?? baseColor,
          ],
          stops: const [0.18, 0.65, 1.0],
        ).createShader(rect);

      canvas.drawArc(rect, startAngle, sectorSweep, true, sectorPaint);
    }

    // Crisp gold-dark double separators between sectors
    final darkBorder = Paint()
      ..color = const Color(0xFF0B0B0B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2;

    final goldBorder = Paint()
      ..color = AppColors.accentGold.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    for (int i = 0; i < count; i++) {
      final edgeAngle = -pi / 2 + i * sectorSweep - sectorSweep / 2;
      final edgePoint = Offset(
        center.dx + cos(edgeAngle) * radius,
        center.dy + sin(edgeAngle) * radius,
      );
      canvas.drawLine(center, edgePoint, darkBorder);
      canvas.drawLine(center, edgePoint, goldBorder);
    }
  }

  @override
  bool shouldRepaint(covariant _WheelSectorsPainter oldDelegate) =>
      oldDelegate.prizes != prizes;
}

class _CenterBrandHub extends StatelessWidget {
  final double size;
  final String storeName;
  final String logoUrl;
  final bool isSpinning;
  final VoidCallback? onTap;

  const _CenterBrandHub({
    required this.size,
    required this.storeName,
    required this.logoUrl,
    required this.isSpinning,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isSpinning ? null : onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: AppColors.goldGradient,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.7),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
            BoxShadow(
              color: AppColors.accentGold.withValues(alpha: 0.45),
              blurRadius: 16,
            ),
          ],
        ),
        padding: const EdgeInsets.all(4),
        child: Container(
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF28221E), Color(0xFF101010)],
            ),
          ),
          child: ClipOval(
            child: logoUrl.trim().isNotEmpty
                ? Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(
                        logoUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => _defaultBrandContent(),
                      ),
                      Container(
                        color: Colors.black.withValues(alpha: 0.25),
                      ),
                    ],
                  )
                : _defaultBrandContent(),
          ),
        ),
      ),
    );
  }

  Widget _defaultBrandContent() {
    final scale = (size / 82.5).clamp(0.82, 1.85);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ShaderMask(
          shaderCallback: (bounds) => AppColors.goldGradient.createShader(bounds),
          child: Icon(
            Icons.bolt_rounded,
            size: 22 * scale,
            color: Colors.white,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              storeName.toUpperCase(),
              style: TextStyle(
                color: AppColors.accentGold,
                fontSize: 10 * scale,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.8,
              ),
            ),
          ),
        ),
        Text(
          isSpinning ? 'OMAD!' : 'AYLANTIR',
          style: TextStyle(
            color: isSpinning ? AppColors.primaryOrange : AppColors.textWhite,
            fontSize: 8.5 * scale,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}

class _TopPointer3D extends StatelessWidget {
  final double scale;
  const _TopPointer3D({this.scale = 1.0});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 40 * scale,
      height: 46 * scale,
      child: CustomPaint(
        painter: _Pointer3DPainter(),
      ),
    );
  }
}

class _Pointer3DPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final path = Path()
      ..moveTo(w * 0.5, h)
      ..lineTo(w * 0.14, h * 0.26)
      ..quadraticBezierTo(w * 0.5, 0, w * 0.86, h * 0.26)
      ..close();

    // Drop shadow
    canvas.drawShadow(path, Colors.black, 8.0, true);

    // Metallic gradient fill
    final fillPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.accentGold,
          AppColors.primaryOrange,
          Color(0xFFC94B00),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(path, fillPaint);

    // Gold border
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFFFFE5A3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    // Center rivet pin
    canvas.drawCircle(
      Offset(w * 0.5, h * 0.28),
      4.5,
      Paint()..color = const Color(0xFF191919),
    );
    canvas.drawCircle(
      Offset(w * 0.5, h * 0.28),
      2.5,
      Paint()..color = AppColors.accentGold,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
