import 'package:flutter_test/flutter_test.dart';
import 'package:migalaxyshop/utils/wheel_math.dart';

void main() {
  group('WheelMath exact sector landing', () {
    test('lands on exact target sector for various sector counts and jitter', () {
      for (final count in [4, 6, 8, 10]) {
        for (int target = 0; target < count; target++) {
          for (final jitter in [-0.25, 0.0, 0.25]) {
            final angle = WheelMath.computeTargetAngle(
              currentAngle: 1.23,
              targetSectorIndex: target,
              sectorCount: count,
              extraFullTurns: 6,
              jitterRatio: jitter,
            );
            expect(angle, greaterThan(1.23));
            final landed = WheelMath.sectorIndexAtPointer(
              rotationAngle: angle,
              sectorCount: count,
            );
            expect(
              landed,
              equals(target),
              reason:
                  'Failed for count=$count, target=$target, jitter=$jitter',
            );
          }
        }
      }
    });

    test('successive spins always move forward and land on new sector', () {
      double current = 0.0;
      const count = 6;
      for (final target in [3, 0, 5, 2, 1, 4]) {
        final next = WheelMath.computeTargetAngle(
          currentAngle: current,
          targetSectorIndex: target,
          sectorCount: count,
        );
        expect(next, greaterThan(current));
        expect(
          WheelMath.sectorIndexAtPointer(
            rotationAngle: next,
            sectorCount: count,
          ),
          equals(target),
        );
        current = next;
      }
    });
  });
}
