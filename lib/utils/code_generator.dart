import 'dart:math';

class CodeGenerator {
  static String generatePrizeCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final random = Random();
    final randomPart = List.generate(
      6,
      (index) => chars[random.nextInt(chars.length)],
    ).join();

    return 'MIGALAXY-2026-$randomPart';
  }
}
