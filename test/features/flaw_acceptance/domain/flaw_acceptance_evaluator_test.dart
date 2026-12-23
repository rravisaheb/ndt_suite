import 'package:flutter_test/flutter_test.dart';
import 'package:ndt_suite/features/flaw_acceptance/domain/flaw_acceptance_evaluator.dart';

void main() {
  const evaluator = FlawAcceptanceEvaluator();

  test('rejects missing and non-positive dimensions', () {
    final missingThickness = evaluator.evaluate(
      const FlawAcceptanceInput(
        mode: FlawEvaluationMode.b31_1,
        thickness: null,
        length: 8,
        height: 2,
        nearestSurfaceLigament: 1,
      ),
    );
    final zeroLength = evaluator.evaluate(
      const FlawAcceptanceInput(
        mode: FlawEvaluationMode.b31_1,
        thickness: 25,
        length: 0,
        height: 2,
        nearestSurfaceLigament: 1,
      ),
    );

    expect(missingThickness.error, contains('must be positive'));
    expect(zeroLength.error, contains('must be positive'));
  });

  test('rejects flaw geometry outside the wall', () {
    final evaluation = evaluator.evaluate(
      const FlawAcceptanceInput(
        mode: FlawEvaluationMode.b31_1,
        thickness: 10,
        length: 4,
        height: 8,
        nearestSurfaceLigament: 3,
      ),
    );

    expect(evaluation.error, contains('cannot exceed'));
    expect(evaluation.result, isNull);
  });

  test('evaluates a B31.1 surface flaw using its separate table', () {
    final evaluation = evaluator.evaluate(
      const FlawAcceptanceInput(
        mode: FlawEvaluationMode.b31_1,
        thickness: 25.4,
        length: 8,
        height: 2,
        nearestSurfaceLigament: 0.4,
      ),
    );
    final result = evaluation.result!;

    expect(result.geometry.position, FlawPosition.surface);
    expect(result.geometry.minimumLigament, closeTo(0.4, 1e-10));
    expect(result.evaluatedHeight, closeTo(2.4, 1e-10));
    expect(result.accepted, isFalse);
    expect(result.maximumHeight, closeTo(1.6256, 1e-4));
  });

  test('uses B31.3 workmanship length limit below 25.4 mm', () {
    final evaluation = evaluator.evaluate(
      const FlawAcceptanceInput(
        mode: FlawEvaluationMode.b31_3,
        thickness: 20,
        length: 6.5,
        height: 4,
        nearestSurfaceLigament: 10,
      ),
    );
    final result = evaluation.result!;

    expect(result.clause, contains('344.6.2'));
    expect(result.maximumLength, closeTo(20 / 3, 1e-10));
    expect(result.status, FlawEvaluationStatus.accepted);
  });

  test('returns separate B31.1 and B31.3 table limits', () {
    const b311Input = FlawAcceptanceInput(
      mode: FlawEvaluationMode.b31_1,
      thickness: 50,
      length: 10,
      height: 5,
      nearestSurfaceLigament: 5,
    );
    const b313Input = FlawAcceptanceInput(
      mode: FlawEvaluationMode.b31_3,
      thickness: 50,
      length: 10,
      height: 5,
      nearestSurfaceLigament: 5,
    );

    final b311 = evaluator.evaluate(b311Input).result!;
    final b313 = evaluator.evaluate(b313Input).result!;

    expect(b311.maximumHeight, closeTo(6.6, 1e-10));
    expect(b313.maximumHeight, closeTo(7.8, 1e-10));
    expect(b311.standardTitle, isNot(b313.standardTitle));
  });

  test('supports conservative B31 step-down interpolation', () {
    final linear = evaluator
        .evaluate(
          const FlawAcceptanceInput(
            mode: FlawEvaluationMode.b31_3,
            thickness: 50,
            length: 2 / 0.075,
            height: 2,
            nearestSurfaceLigament: 0,
          ),
        )
        .result!;
    final stepDown = evaluator
        .evaluate(
          const FlawAcceptanceInput(
            mode: FlawEvaluationMode.b31_3,
            thickness: 50,
            length: 2 / 0.075,
            height: 2,
            nearestSurfaceLigament: 0,
            interpolationMode: FlawInterpolationMode.stepDown,
          ),
        )
        .result!;

    expect(linear.maximumHeight, closeTo(1.725, 1e-10));
    expect(stepDown.maximumHeight, closeTo(1.65, 1e-10));
  });

  test('uses the minimum dissimilar thickness and cladding datum shift', () {
    final evaluation = evaluator.evaluate(
      const FlawAcceptanceInput(
        mode: FlawEvaluationMode.div2,
        thickness: 40,
        oppositeThickness: 30,
        claddingThickness: 2,
        length: 10,
        height: 2,
        nearestSurfaceLigament: 3,
      ),
    );
    final result = evaluation.result!;

    expect(result.geometry.minimumLigament, 1);
    expect(result.geometry.position, FlawPosition.surface);
    expect(result.evaluatedHeight, 3);
    expect(result.clause, contains('25 ≤ t'));
  });

  test('uses the Division 2 300–400 mm interpolation and Table 7.11', () {
    final at350 = evaluator
        .evaluate(
          const FlawAcceptanceInput(
            mode: FlawEvaluationMode.div2,
            thickness: 350,
            length: 20,
            height: 10,
            nearestSurfaceLigament: 0,
          ),
        )
        .result!;
    final at400 = evaluator
        .evaluate(
          const FlawAcceptanceInput(
            mode: FlawEvaluationMode.div2,
            thickness: 400,
            length: 20,
            height: 10,
            nearestSurfaceLigament: 0,
          ),
        )
        .result!;

    expect(at350.clause, contains('300–400 mm'));
    expect(at350.maximumHeight, closeTo(15.7, 1e-10));
    expect(at400.clause, contains('Table 7.11'));
    expect(at400.maximumHeight, closeTo(15.8, 1e-10));
    expect(at400.accepted, isTrue);
  });

  test('uses the final blueprint API 650 40–44 mm subsurface row', () {
    final evaluation = evaluator.evaluate(
      const FlawAcceptanceInput(
        mode: FlawEvaluationMode.api650,
        thickness: 40,
        length: 38,
        height: 3,
        nearestSurfaceLigament: 10,
      ),
    );
    final result = evaluation.result!;

    expect(result.maximumLength, 38);
    expect(result.accepted, isTrue);
    expect(result.clause, contains('40 to < 44'));
  });

  test('returns out-of-scope status for code thickness limits', () {
    final b313 = evaluator.evaluate(
      const FlawAcceptanceInput(
        mode: FlawEvaluationMode.b31_3,
        thickness: 301,
        length: 8,
        height: 2,
        nearestSurfaceLigament: 10,
      ),
    );
    final api650 = evaluator.evaluate(
      const FlawAcceptanceInput(
        mode: FlawEvaluationMode.api650,
        thickness: 44,
        length: 8,
        height: 2,
        nearestSurfaceLigament: 10,
      ),
    );

    expect(b313.result!.status, FlawEvaluationStatus.outOfScope);
    expect(api650.result!.status, FlawEvaluationStatus.outOfScope);
  });

  test('combines flaws when the blueprint spacing rules require it', () {
    final evaluation = evaluator.evaluatePair(
      const FlawPairInput(
        mode: FlawEvaluationMode.b31_3,
        thickness: 50,
        first: FlawMeasurement(
          height: 3,
          length: 10,
          nearestSurfaceLigament: 0,
        ),
        second: FlawMeasurement(
          height: 3,
          length: 10,
          nearestSurfaceLigament: 0,
        ),
        axialGap: 2,
        throughWallGap: 1,
        parallelPlaneGap: 4,
      ),
    );
    final result = evaluation.result!;

    expect(result.disposition, FlawPairDisposition.combined);
    expect(result.combinedHeight, 7);
    expect(result.combinedLength, 22);
    expect(result.combined, isNotNull);
  });

  test('preserves the blueprint pair surface threshold', () {
    final evaluation = evaluator.evaluatePair(
      const FlawPairInput(
        mode: FlawEvaluationMode.div2,
        thickness: 40,
        first: FlawMeasurement(
          height: 2,
          length: 10,
          nearestSurfaceLigament: 0.1,
        ),
        second: FlawMeasurement(
          height: 2,
          length: 10,
          nearestSurfaceLigament: 10,
        ),
        axialGap: 100,
        throughWallGap: 100,
        parallelPlaneGap: 100,
      ),
    );
    final result = evaluation.result!;

    expect(result.disposition, FlawPairDisposition.separate);
    expect(result.first.geometry.position, FlawPosition.surface);
  });
}
