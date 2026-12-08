import 'dart:math';
import 'package:flutter/material.dart';
import '../models/prize_model.dart';
import '../utils/app_colors.dart';
import 'svg_icons.dart';

class LuckyWheel extends StatefulWidget {
  final List<PrizeModel> prizes;
  final bool isSpinning;
  final PrizeModel? selectedPrize;
  final VoidCallback onSpinComplete;

  const LuckyWheel({
    super.key,
    required this.prizes,
    required this.isSpinning,
    this.selectedPrize,
    required this.onSpinComplete,
  });

  @override
  State<LuckyWheel> createState() => _LuckyWheelState();
}

class _LuckyWheelState extends State<LuckyWheel>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  double _currentRotation = 0.0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    );

    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onSpinComplete();
      }
    });
  }

  @override
  void didUpdateWidget(covariant LuckyWheel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isSpinning && !oldWidget.isSpinning && widget.selectedPrize != null) {
      _startSpinAnimation();
    }
  }

  void _startSpinAnimation() {
    if (widget.prizes.isEmpty || widget.selectedPrize == null) return;

    final targetIndex = widget.prizes.indexWhere((p) => p.id == widget.selectedPrize!.id);
    final selectedIdx = targetIndex >= 0 ? targetIndex : 0;
    final totalSlices = widget.prizes.length;
    final sliceAngle = 2 * pi / totalSlices;

    final targetSliceCenter = (selectedIdx + 0.5) * sliceAngle;
    final targetAngle = (3 * pi / 2) - targetSliceCenter;

    final extraSpins = 6 * 2 * pi;
    final endRotation = _currentRotation + extraSpins + (targetAngle - (_currentRotation % (2 * pi)));

    _animation = Tween<double>(
      begin: _currentRotation,
      end: endRotation,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    ));

    _currentRotation = endRotation;
    _controller.forward(from: 0.0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activePrizes = widget.prizes.isEmpty
        ? [
            PrizeModel(
              prizeId: '0',
              name: 'MIGALAXY',
              description: '',
              iconName: 'gift',
              quantity: 1,
              remainingQuantity: 1,
              probability: 1.0,
            )
          ]
        : widget.prizes;

    return AspectRatio(
      aspectRatio: 1.0,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer Gold Glow Frame
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.accentGold.withValues(alpha: 0.35),
                  blurRadius: 30,
                  spreadRadius: 5,
                ),
                BoxShadow(
                  color: AppColors.primaryOrange.withValues(alpha: 0.25),
                  blurRadius: 50,
                  spreadRadius: 10,
                ),
              ],
            ),
          ),

          // Animated Wheel Canvas
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final rotationValue = widget.isSpinning ? _animation.value : _currentRotation;
              return Transform.rotate(
                angle: rotationValue,
                child: CustomPaint(
                  size: const Size(340, 340),
                  painter: _WheelPainter(prizes: activePrizes),
                ),
              );
            },
          ),

          // Center Brand Hub Logo
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.goldGradient,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.6),
                  blurRadius: 12,
                  spreadRadius: 2,
                ),
              ],
              border: Border.all(color: AppColors.bgDark, width: 3),
            ),
            child: Center(
              child: SvgIcons.getIconByName('gift', size: 36, color: AppColors.bgDark),
            ),
          ),

          // Top Golden Pointer Indicator
          Positioned(
            top: 0,
            child: Container(
              width: 32,
              height: 42,
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.46),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: CustomPaint(
                painter: _PointerPainter(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WheelPainter extends CustomPainter {
  final List<PrizeModel> prizes;

  _WheelPainter({required this.prizes});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) / 2;
    final sliceAngle = 2 * pi / prizes.length;

    final outerRingPaint = Paint()
      ..shader = AppColors.goldGradient.createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12;

    for (int i = 0; i < prizes.length; i++) {
      final startAngle = i * sliceAngle;
      final color = AppColors.wheelSectorColors[i % AppColors.wheelSectorColors.length];

      final slicePaint = Paint()
        ..color = color
        ..style = PaintingStyle.fill;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius - 6),
        startAngle,
        sliceAngle,
        true,
        slicePaint,
      );

      final dividerPaint = Paint()
        ..color = AppColors.accentGold.withValues(alpha: 0.6)
        ..strokeWidth = 1.8;

      final dx = center.dx + (radius - 6) * cos(startAngle);
      final dy = center.dy + (radius - 6) * sin(startAngle);
      canvas.drawLine(center, Offset(dx, dy), dividerPaint);

      final prize = prizes[i];
      final textAngle = startAngle + sliceAngle / 2;
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(textAngle);

      final textSpan = TextSpan(
        text: prize.name,
        style: const TextStyle(
          color: AppColors.textWhite,
          fontSize: 12,
          fontWeight: FontWeight.bold,
          shadows: [Shadow(color: Colors.black, blurRadius: 4)],
        ),
      );

      final textPainter = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
        maxLines: 1,
        ellipsis: '...',
      )..layout(maxWidth: radius * 0.45);

      textPainter.paint(canvas, Offset(radius * 0.4, -textPainter.height / 2));
      canvas.restore();
    }

    canvas.drawCircle(center, radius - 6, outerRingPaint);

    final bulbCount = prizes.length * 2;
    for (int j = 0; j < bulbCount; j++) {
      final bulbAngle = j * (2 * pi / bulbCount);
      final bx = center.dx + (radius - 6) * cos(bulbAngle);
      final by = center.dy + (radius - 6) * sin(bulbAngle);

      final bulbPaint = Paint()
        ..color = j % 2 == 0 ? AppColors.accentGold : AppColors.primaryOrange
        ..style = PaintingStyle.fill;

      canvas.drawCircle(Offset(bx, by), 3.5, bulbPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _WheelPainter oldDelegate) =>
      oldDelegate.prizes != prizes;
}

class _PointerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width / 2, size.height)
      ..lineTo(0, 0)
      ..lineTo(size.width, 0)
      ..close();

    final paint = Paint()
      ..shader = AppColors.goldGradient.createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = AppColors.bgDark
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    canvas.drawPath(path, paint);
    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
