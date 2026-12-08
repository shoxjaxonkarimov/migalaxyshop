import 'package:flutter/material.dart';
import 'festive_background.dart';

/// Backwards-compatible wrapper around [FestiveBackground].
class SnowflakesBackground extends StatelessWidget {
  final Widget child;
  final bool animationsEnabled;

  const SnowflakesBackground({
    super.key,
    required this.child,
    this.animationsEnabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return FestiveBackground(
      animationsEnabled: animationsEnabled,
      child: child,
    );
  }
}
