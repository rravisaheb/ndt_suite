import 'package:flutter_test/flutter_test.dart';
import 'package:ndt_suite/features/ut/domain/ut_calculator_service.dart';

void main() {
  const service = UtCalculatorService();

  test('calculates refraction and critical angles for the steel preset', () {
    final calculation = service.calculateRefraction(
      const UtRefractionInput(
        wedgeVelocity: 2337,
        incidentAngleDegrees: 38.7,
        longitudinalVelocity: 5920,
        shearVelocity: 3240,
      ),
    );
    final result = calculation.value!;

    expect(calculation.isValid, isTrue);
    expect(result.refractedAngleDegrees, closeTo(60.2, 0.2));
    expect(result.firstCriticalAngleDegrees, closeTo(23.27, 0.02));
    expect(result.secondCriticalAngleDegrees, closeTo(46.18, 0.02));
    expect(result.totalInternalReflection, isFalse);
  });

  test('reports total internal reflection and rejects missing velocities', () {
    final reflection = service.calculateRefraction(
      const UtRefractionInput(
        wedgeVelocity: 2337,
        incidentAngleDegrees: 90,
        longitudinalVelocity: 5920,
        shearVelocity: 3240,
      ),
    );
    final missing = service.calculateRefraction(
      const UtRefractionInput(
        wedgeVelocity: null,
        incidentAngleDegrees: 38.7,
        longitudinalVelocity: 5920,
        shearVelocity: 3240,
      ),
    );

    expect(reflection.value!.totalInternalReflection, isTrue);
    expect(reflection.value!.refractedAngleDegrees, isNull);
    expect(missing.value, isNull);
    expect(missing.error, isNotNull);
  });

  test('calculates wavelength, near field, spread, and beam diameter', () {
    final calculation = service.calculateBeam(
      const UtBeamInput(
        frequencyMHz: 4,
        velocityMetersPerSecond: 3240,
        elementDiameterMm: 10,
        soundPathMm: 50,
      ),
    );
    final result = calculation.value!;

    expect(result.wavelengthMm, closeTo(0.81, 1e-12));
    expect(result.nearFieldMm, closeTo(30.864197530864, 1e-9));
    expect(result.minus6DbSpreadDegrees, closeTo(2.37, 0.02));
    expect(result.minus20DbSpreadDegrees, closeTo(5.67, 0.02));
    expect(result.minus6DbBeamDiameterMm, closeTo(4.13, 0.03));

    final invalid = service.calculateBeam(
      const UtBeamInput(
        frequencyMHz: 0,
        velocityMetersPerSecond: 3240,
        elementDiameterMm: 10,
        soundPathMm: 50,
      ),
    );
    expect(invalid.value, isNull);
  });

  test('matches the workbook 32 mm, 5 MHz near-field example', () {
    final calculation = service.calculateBeam(
      const UtBeamInput(
        frequencyMHz: 5,
        velocityMetersPerSecond: 3250,
        elementDiameterMm: 32,
        soundPathMm: 0,
      ),
    );
    final result = calculation.value!;

    expect(result.wavelengthMm, closeTo(0.65, 1e-12));
    expect(result.nearFieldMm, closeTo(393.846153846, 1e-9));
  });

  test('calculates flat-plate skip distances, V-path, and depth', () {
    final calculation = service.calculateSkip(
      const UtSkipInput(
        wallThicknessMm: 20,
        pipeOutsideDiameterMm: 0,
        refractedAngleDegrees: 60,
        soundPathMm: 32,
      ),
    );
    final result = calculation.value!;

    expect(result.curvedPipeCorrectionUsed, isFalse);
    expect(result.halfSkipMm, closeTo(34.641, 0.001));
    expect(result.fullSkipMm, closeTo(69.282, 0.001));
    expect(result.vPathMm, closeTo(80, 1e-10));
    expect(result.legNumber, 1);
    expect(result.trueDepthMm, closeTo(16, 1e-10));
  });

  test(
    'applies curved-pipe depth correction for OD greater than twice wall',
    () {
      final calculation = service.calculateSkip(
        const UtSkipInput(
          wallThicknessMm: 20,
          pipeOutsideDiameterMm: 273.1,
          refractedAngleDegrees: 60,
          soundPathMm: 32,
        ),
      );
      final result = calculation.value!;

      expect(result.curvedPipeCorrectionUsed, isTrue);
      expect(result.trueDepthMm, greaterThan(0));
      expect(result.trueDepthMm, lessThan(20));
      expect(result.surfaceDistanceMm, closeTo(32 * 0.8660254038, 1e-6));

      final invalid = service.calculateSkip(
        const UtSkipInput(
          wallThicknessMm: 20,
          pipeOutsideDiameterMm: 273.1,
          refractedAngleDegrees: 90,
          soundPathMm: 32,
        ),
      );
      expect(invalid.value, isNull);
    },
  );

  test('calculates gain, saturation, and distance attenuation', () {
    final calculation = service.calculateGain(
      const UtGainInput(
        initialFshPercent: 80,
        gainChangeDb: -6,
        distance1Mm: 25,
        distance2Mm: 75,
        attenuationDbPerMm: 0.02,
      ),
    );
    final result = calculation.value!;

    expect(result.amplitudeRatio, closeTo(0.501187, 1e-6));
    expect(result.newFshPercent, closeTo(40.095, 0.001));
    expect(result.saturation, isFalse);
    expect(result.distanceAttenuationDb, closeTo(10.542, 0.002));

    final saturated = service.calculateGain(
      const UtGainInput(
        initialFshPercent: 80,
        gainChangeDb: 6,
        distance1Mm: null,
        distance2Mm: null,
        attenuationDbPerMm: 0,
      ),
    );
    expect(saturated.value!.saturation, isTrue);
    expect(saturated.value!.distanceAttenuationDb, isNull);
  });
}
