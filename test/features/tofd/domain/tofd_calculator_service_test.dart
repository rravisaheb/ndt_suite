import 'package:flutter_test/flutter_test.dart';
import 'package:ndt_suite/features/tofd/domain/tofd_calculator_service.dart';

void main() {
  const service = TofdCalculatorService();

  test('calculates focus depth and optimal PCS', () {
    final calculation = service.calculatePcs(
      const TofdPcsInput(
        thicknessMm: 25,
        probeAngleDegrees: 60,
        focusFraction: 0.67,
      ),
    );
    final result = calculation.value!;

    expect(result.focusDepthMm, closeTo(16.75, 1e-12));
    expect(result.optimalPcsMm, closeTo(58.0237, 0.001));
    expect(result.halfPcsMm, closeTo(29.0119, 0.001));

    final invalid = service.calculatePcs(
      const TofdPcsInput(
        thicknessMm: 25,
        probeAngleDegrees: 81,
        focusFraction: 0.67,
      ),
    );
    expect(invalid.value, isNull);
    expect(invalid.error, isNotNull);
  });

  test('matches workbook two-thirds and full-thickness focus examples', () {
    final twoThirds = service.calculatePcs(
      const TofdPcsInput(
        thicknessMm: 25.4,
        probeAngleDegrees: 60,
        focusFraction: 2 / 3,
      ),
    );
    final fullThickness = service.calculatePcs(
      const TofdPcsInput(
        thicknessMm: 25.4,
        probeAngleDegrees: 60,
        focusFraction: 1,
      ),
    );

    expect(twoThirds.value!.optimalPcsMm, closeTo(58.66, 0.01));
    expect(fullThickness.value!.optimalPcsMm, closeTo(87.99, 0.01));
  });

  test('calculates expected transit times and tip depths', () {
    final calculation = service.calculateSizing(
      const TofdSizingInput(
        pcsMm: 58,
        velocityMetersPerSecond: 5920,
        thicknessMm: 25,
        twoWayWedgeDelayUs: 6.4,
        upperTipTimeUs: 16.9,
        lowerTipTimeUs: 17.85,
      ),
    );
    final result = calculation.value!;

    expect(result.expectedLateralWaveUs, closeTo(16.1973, 0.001));
    expect(result.expectedBackwallUs, closeTo(19.3346, 0.001));
    expect(result.upperTipDepthMm, closeTo(11.18, 0.01));
    expect(result.lowerTipDepthMm, closeTo(17.54, 0.01));
    expect(result.flawHeightMm, closeTo(6.36, 0.01));
  });

  test('clamps tip paths below the PCS half-path to zero depth', () {
    final calculation = service.calculateSizing(
      const TofdSizingInput(
        pcsMm: 58,
        velocityMetersPerSecond: 5920,
        thicknessMm: 25,
        twoWayWedgeDelayUs: 6.4,
        upperTipTimeUs: 5,
        lowerTipTimeUs: 6.4,
      ),
    );
    final result = calculation.value!;

    expect(result.upperTipDepthMm, 0);
    expect(result.lowerTipDepthMm, 0);
    expect(result.flawHeightMm, 0);
  });

  test('calculates pulse duration and OD/ID dead zones', () {
    final calculation = service.calculateDeadZones(
      const TofdDeadZoneInput(
        pcsMm: 58,
        velocityMetersPerSecond: 5920,
        thicknessMm: 25,
        frequencyMHz: 10,
        ringCycles: 1.5,
      ),
    );
    final result = calculation.value!;

    expect(result.pulseDurationUs, closeTo(0.15, 1e-12));
    expect(result.odDeadZoneMm, closeTo(5.094, 0.002));
    expect(result.idDeadZoneMm, closeTo(0.685, 0.003));

    final invalid = service.calculateDeadZones(
      const TofdDeadZoneInput(
        pcsMm: 58,
        velocityMetersPerSecond: 5920,
        thicknessMm: 25,
        frequencyMHz: 0,
        ringCycles: 1.5,
      ),
    );
    expect(invalid.value, isNull);
    expect(invalid.error, isNotNull);
  });

  test('rejects inputs that overflow intermediate geometry calculations', () {
    final pcs = service.calculatePcs(
      const TofdPcsInput(
        thicknessMm: double.maxFinite,
        probeAngleDegrees: 80,
        focusFraction: 1,
      ),
    );
    final sizing = service.calculateSizing(
      const TofdSizingInput(
        pcsMm: double.maxFinite,
        velocityMetersPerSecond: 1000,
        thicknessMm: 25,
        twoWayWedgeDelayUs: 0,
        upperTipTimeUs: 1,
        lowerTipTimeUs: 2,
      ),
    );
    final deadZones = service.calculateDeadZones(
      const TofdDeadZoneInput(
        pcsMm: double.maxFinite,
        velocityMetersPerSecond: 5920,
        thicknessMm: 25,
        frequencyMHz: 10,
        ringCycles: 1.5,
      ),
    );

    expect(pcs.value, isNull);
    expect(sizing.value, isNull);
    expect(deadZones.value, isNull);
  });
}
