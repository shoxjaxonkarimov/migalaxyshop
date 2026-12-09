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
    final emoji = prize?.emoji.trim() ?? '';
    if (emoji.isNotEmpty) {
      return Center(
        child: Text(
          emoji,
          style: TextStyle(fontSize: size * 0.9, height: 1),
        ),
      );
    }

    // Nom ichida emoji bo‘lsa (masalan "📱 Telefon") — shuni ko‘rsat.
    final name = prize?.name.trim() ?? '';
    final leadingEmoji = _leadingEmoji(name);
    if (leadingEmoji != null) {
      return Center(
        child: Text(
          leadingEmoji,
          style: TextStyle(fontSize: size * 0.9, height: 1),
        ),
      );
    }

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

  String? _leadingEmoji(String text) {
    if (text.isEmpty) return null;
    final iter = text.runes.iterator;
    if (!iter.moveNext()) return null;
    final first = String.fromCharCode(iter.current);
    // Oddiy harf/raqam emas — emoji deb qabul qilamiz.
    if (RegExp(r'[A-Za-z0-9А-Яа-яЎўҚқҒғҲҳ]').hasMatch(first)) {
      return null;
    }
    return first;
  }
}
