import 'package:flutter_test/flutter_test.dart';
import 'package:ndt_suite/features/paut/domain/paut_calculator_service.dart';

void main() {
  const service = PautCalculatorService();

  test('calculates aperture and passes prototype dead-element sample', () {
    final calculation = service.calculateAperture(
      const PautApertureInput(
        activeElements: 16,
        pitchMm: 0.6,
        elementWidthMm: 0.5,
        totalElements: 64,
        deadElements: 2,
        maxConsecutiveDead: 1,
      ),
    );
    final result = calculation.value!;

    expect(result.apertureMm, closeTo(9.5, 1e-12));
    expect(result.deadPercent, closeTo(3.125, 1e-12));
    expect(result.adjacentStatus, 'OK (No Adj.)');
    expect(result.passesPrototypeCheck, isTrue);
  });

  test('fails prototype dead-element limits and rejects malformed counts', () {
    final failed = service.calculateAperture(
      const PautApertureInput(
        activeElements: 16,
        pitchMm: 0.6,
        elementWidthMm: 0.5,
        totalElements: 64,
        deadElements: 20,
        maxConsecutiveDead: 2,
      ),
    );
    final invalid = service.calculateAperture(
      const PautApertureInput(
        activeElements: 1.5,
        pitchMm: 0.6,
        elementWidthMm: 0.5,
        totalElements: 64,
        deadElements: 2,
        maxConsecutiveDead: 1,
      ),
    );

    expect(failed.value!.passesPrototypeCheck, isFalse);
    expect(failed.value!.adjacentStatus, 'FAIL (2 Adj.)');
    expect(invalid.value, isNull);
    expect(invalid.error, isNotNull);
  });

  test('calculates effective near-field and focal width', () {
    final calculation = service.calculateFocus(
      const PautFocusInput(
        apertureMm: 9.5,
        frequencyMHz: 5,
        componentVelocityMetersPerSecond: 3240,
        wedgePathMm: 14,
        wedgeVelocityMetersPerSecond: 2337,
        targetFocalPathMm: 22,
      ),
    );
    final result = calculation.value!;

    expect(result.wavelengthMm, closeTo(0.648, 1e-12));
    expect(result.nearFieldMm, closeTo(34.818, 0.002));
    expect(result.wedgeEquivalentMm, closeTo(10.097, 0.002));
    expect(result.effectiveNearFieldMm, closeTo(24.721, 0.003));
    expect(result.minus6DbFocalWidthMm, closeTo(1.532, 0.002));
    expect(result.focusValid, isTrue);
    expect(result.focusRatio, closeTo(0.89, 0.01));

    final invalid = service.calculateFocus(
      const PautFocusInput(
        apertureMm: 9.5,
        frequencyMHz: 0,
        componentVelocityMetersPerSecond: 3240,
        wedgePathMm: 14,
        wedgeVelocityMetersPerSecond: 2337,
        targetFocalPathMm: 22,
      ),
    );
    expect(invalid.value, isNull);
  });

  test('calculates grating-lobe status and suppressed branch', () {
    final lobe = service.calculateGrating(
      const PautGratingInput(
        pitchMm: 0.6,
        frequencyMHz: 5,
        componentVelocityMetersPerSecond: 3240,
        maxSteeredAngleDegrees: 65,
      ),
    );
    final result = lobe.value!;
    expect(result.wavelengthMm, closeTo(0.648, 1e-12));
    expect(result.criticalPitchMm, closeTo(0.3395, 0.001));
    expect(result.pitchWavelengthRatio, closeTo(0.925926, 1e-6));
    expect(result.status, 'Exceeds p_max');
    expect(result.gratingLobeAngleDegrees, isNotNull);
    expect(result.lobeFree, isFalse);

    final suppressed = service.calculateGrating(
      const PautGratingInput(
        pitchMm: 0.1,
        frequencyMHz: 5,
        componentVelocityMetersPerSecond: 3240,
        maxSteeredAngleDegrees: 65,
      ),
    );
    expect(suppressed.value!.status, 'Lobe-Free');
    expect(suppressed.value!.gratingLobeAngleDegrees, isNull);
  });

  test('calculates scan plan and both thickness branches', () {
    final thin = service.calculateScan(
      const PautScanInput(
        wallThicknessMm: 25.4,
        pulseRepetitionFrequencyHz: 150,
        signalAveraging: 1,
        bevelAngleDegrees: 30,
        indexOffsetMm: 12,
      ),
    );
    final thinResult = thin.value!;
    expect(thinResult.maxEncoderStepMm, 1);
    expect(thinResult.maxScanSpeedMmPerSecond, 150);
    expect(thinResult.weldHalfCapMm, closeTo(16.665, 0.002));
    expect(thinResult.firstLegAngleDegrees, closeTo(28.85, 0.02));
    expect(thinResult.secondLegAngleDegrees, closeTo(29.4, 0.1));

    final thick = service.calculateScan(
      const PautScanInput(
        wallThicknessMm: 75.1,
        pulseRepetitionFrequencyHz: 150,
        signalAveraging: 2,
        bevelAngleDegrees: 0,
        indexOffsetMm: 0,
      ),
    );
    expect(thick.value!.maxEncoderStepMm, 2);
    expect(thick.value!.maxScanSpeedMmPerSecond, 150);

    final invalid = service.calculateScan(
      const PautScanInput(
        wallThicknessMm: 25.4,
        pulseRepetitionFrequencyHz: 150,
        signalAveraging: 0,
        bevelAngleDegrees: 30,
        indexOffsetMm: 12,
      ),
    );
    expect(invalid.value, isNull);
  });
}
