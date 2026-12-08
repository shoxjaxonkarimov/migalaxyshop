import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

class SpinButton extends StatelessWidget {
  final bool isSpinning;
  final bool canSpin;
  final int remainingSpins;
  final VoidCallback onTap;

  const SpinButton({
    super.key,
    required this.isSpinning,
    required this.canSpin,
    required this.remainingSpins,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = !isSpinning && canSpin;

    return Container(
      width: double.infinity,
      height: 58,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: enabled ? AppColors.buttonGradient : null,
        color: enabled ? null : AppColors.bgSurface,
        boxShadow: enabled
            ? [
                BoxShadow(
                  color: AppColors.primaryOrange.withValues(alpha: 0.5),
                  blurRadius: 20,
                  spreadRadius: 2,
                  offset: const Offset(0, 4),
                ),
                BoxShadow(
                  color: AppColors.accentGold.withValues(alpha: 0.3),
                  blurRadius: 10,
                  spreadRadius: 1,
                ),
              ]
            : [],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(20),
          child: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isSpinning) ...[
                  const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(AppColors.bgDark),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'AYLANMOQDA...',
                    style: TextStyle(
                      color: AppColors.bgDark,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.2,
                    ),
                  ),
                ] else ...[
                  const Text(
                    '🎁 BARABANNI AYLANTIRISH',
                    style: TextStyle(
                      color: AppColors.bgDark,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.1,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.bgDark,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '$remainingSpins imkoniyat',
                      style: TextStyle(
                        color: enabled ? AppColors.accentGold : AppColors.textMuted,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
