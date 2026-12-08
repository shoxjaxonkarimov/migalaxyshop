import 'package:flutter/material.dart';
import '../models/prize_model.dart';
import '../utils/app_colors.dart';
import 'svg_icons.dart';

class PrizeImage extends StatelessWidget {
  final PrizeModel? prize;
  final double size;
  final Color fallbackColor;

  const PrizeImage({
    super.key,
    required this.prize,
    required this.size,
    this.fallbackColor = AppColors.textWhite,
  });

  @override
  Widget build(BuildContext context) {
    final imageUrl = prize?.imageUrl.trim() ?? '';
    final assetPath = prize?.assetPath.trim() ?? '';
    final iconName = prize?.iconName ?? 'gift';

    Widget fallback() => SvgIcons.getIconByName(
          iconName,
          size: size,
          color: fallbackColor,
        );

    if (imageUrl.isNotEmpty) {
      return Image.network(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => assetPath.isNotEmpty
            ? Image.asset(
                assetPath,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => fallback(),
              )
            : fallback(),
      );
    }

    if (assetPath.isNotEmpty) {
      return Image.asset(
        assetPath,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback(),
      );
    }

    return fallback();
  }
}
