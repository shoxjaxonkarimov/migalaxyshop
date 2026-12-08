import 'dart:math';

/// Pure wheel rotation math so server-determined prizeId always lands
/// squarely inside the corresponding sector under the 12 o'clock pointer.
class WheelMath {
  /// Computes the target clockwise rotation angle (in radians) from [currentAngle]
  /// so that [targetSectorIndex] out of [sectorCount] ends under the top pointer.
  static double computeTargetAngle({
    required double currentAngle,
    required int targetSectorIndex,
    required int sectorCount,
    int extraFullTurns = 6,
    double jitterRatio = 0.0,
  }) {
    if (sectorCount <= 0) return currentAngle;
    final clampedIndex = targetSectorIndex.clamp(0, sectorCount - 1);
    final sectorSweep = (2 * pi) / sectorCount;

    // Clamped visual jitter inside ±0.25 of sector width so pointer never touches borders.
    final safeJitter = jitterRatio.clamp(-0.25, 0.25) * sectorSweep;

    // Sector i's center starts at (-pi/2 + i * sectorSweep).
    // Rotating clockwise by R moves it to (-pi/2 + i * sectorSweep + R).
    // Setting R ≡ -i * sectorSweep + safeJitter aligns it with -pi/2.
    final rawTargetMod = (-clampedIndex * sectorSweep + safeJitter) % (2 * pi);
    final targetMod = rawTargetMod < 0 ? rawTargetMod + 2 * pi : rawTargetMod;

    final rawCurrentMod = currentAngle % (2 * pi);
    final currentMod =
        rawCurrentMod < 0 ? rawCurrentMod + 2 * pi : rawCurrentMod;

    double delta = targetMod - currentMod;
    if (delta < 0) delta += 2 * pi;

    return currentAngle + (extraFullTurns * 2 * pi) + delta;
  }

  /// Given a wheel clockwise [rotationAngle], returns which sector index
  /// is currently directly under the 12 o'clock top pointer.
  static int sectorIndexAtPointer({
    required double rotationAngle,
    required int sectorCount,
  }) {
    if (sectorCount <= 0) return 0;
    final sectorSweep = (2 * pi) / sectorCount;
    // Invert rotationAngle: sector i satisfies i * sectorSweep ≈ -rotationAngle
    final normalized = (-rotationAngle) % (2 * pi);
    final positive = normalized < 0 ? normalized + 2 * pi : normalized;
    final idx = (positive / sectorSweep).round() % sectorCount;
    return idx;
  }
}
