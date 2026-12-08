import 'package:flutter/material.dart';

class AppColors {
  // Core brand palette
  static const Color bgDark = Color(0xFF101010);
  static const Color bgCard = Color(0xFF191919);
  static const Color bgSurface = Color(0xFF222222);
  static const Color borderSubtle = Color(0xFF2D2D2D);

  static const Color primaryOrange = Color(0xFFFF7900);
  static const Color primaryOrangeGradient = Color(0xFFFF9D00);
  static const Color primaryOrangeLight = Color(0xFFFF9D00);

  static const Color accentGold = Color(0xFFFFD166);
  static const Color accentGoldDark = Color(0xFFD4A017);

  static const Color textWhite = Color(0xFFFFFFFF);
  static const Color textMuted = Color(0xFFBDBDBD);
  static const Color textSecondary = Color(0xFFBDBDBD);
  static const Color textGold = Color(0xFFFFE5A3);

  static const Color successGreen = Color(0xFF00E676);
  static const Color errorRed = Color(0xFFFF5252);
  static const Color warningAmber = Color(0xFFFFB300);

  // Crisp contrasting wheel sector colors for festive 3D appearance
  static const List<Color> wheelSectorColors = [
    Color(0xFFFF7900), // Bright Orange
    Color(0xFF1E1E24), // Deep Charcoal
    Color(0xFFFF9D00), // Warm Amber-Orange
    Color(0xFF2B1810), // Dark Espresso
    Color(0xFFD49B27), // Rich Gold
    Color(0xFF1A222E), // Midnight Slate
    Color(0xFFE65100), // Deep Tangerine
    Color(0xFF261C2C), // Royal Plum Dark
  ];

  static const LinearGradient buttonGradient = LinearGradient(
    colors: [Color(0xFFFF7900), Color(0xFFFF9D00), Color(0xFFFFD166)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient orangeGradient = LinearGradient(
    colors: [Color(0xFFFF7900), Color(0xFFFF9D00)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF212121), Color(0xFF191919)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient goldGradient = LinearGradient(
    colors: [Color(0xFFFFE5A3), Color(0xFFFFD166), Color(0xFFFF9D00)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static List<BoxShadow> primaryGlow({double opacity = 0.45}) => [
        BoxShadow(
          color: primaryOrange.withValues(alpha: opacity),
          blurRadius: 20,
          spreadRadius: 1,
          offset: const Offset(0, 6),
        ),
        BoxShadow(
          color: accentGold.withValues(alpha: opacity * 0.4),
          blurRadius: 12,
          spreadRadius: 0,
        ),
      ];
}
