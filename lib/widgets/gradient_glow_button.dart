import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

class GradientGlowButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool isLoading;
  final double height;
  final double borderRadius;
  final Gradient? gradient;
  final Color? textColor;

  const GradientGlowButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.isLoading = false,
    this.height = 54,
    this.borderRadius = 16,
    this.gradient,
    this.textColor,
  });

  @override
  State<GradientGlowButton> createState() => _GradientGlowButtonState();
}

class _GradientGlowButtonState extends State<GradientGlowButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null && !widget.isLoading;

    return AnimatedScale(
      scale: _pressed && enabled ? 0.97 : 1.0,
      duration: const Duration(milliseconds: 110),
      child: Container(
        height: widget.height,
        decoration: BoxDecoration(
          gradient: enabled
              ? (widget.gradient ?? AppColors.buttonGradient)
              : const LinearGradient(
                  colors: [Color(0xFF2D2D2D), Color(0xFF242424)],
                ),
          borderRadius: BorderRadius.circular(widget.borderRadius),
          border: Border.all(
            color: enabled
                ? AppColors.accentGold.withValues(alpha: 0.55)
                : AppColors.borderSubtle,
            width: 1.2,
          ),
          boxShadow: enabled ? AppColors.primaryGlow(opacity: 0.42) : null,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: enabled ? widget.onPressed : null,
            onHighlightChanged: (v) => setState(() => _pressed = v),
            borderRadius: BorderRadius.circular(widget.borderRadius),
            child: Center(
              child: widget.isLoading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: AppColors.bgDark,
                      ),
                    )
                  : Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (widget.icon != null) ...[
                            Icon(
                              widget.icon,
                              size: 20,
                              color: enabled
                                  ? (widget.textColor ?? AppColors.bgDark)
                                  : AppColors.textMuted,
                            ),
                            const SizedBox(width: 8),
                          ],
                          Flexible(
                            child: Text(
                              widget.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: enabled
                                    ? (widget.textColor ?? AppColors.bgDark)
                                    : AppColors.textMuted,
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.4,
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
