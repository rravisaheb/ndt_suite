import 'package:flutter_test/flutter_test.dart';
import 'package:ndt_suite/features/flaw_acceptance/domain/flaw_acceptance_evaluator.dart';

void main() {
  const evaluator = FlawAcceptanceEvaluator();

  test('rejects missing and non-positive dimensions', () {
    final missingThickness = evaluator.evaluate(
      const FlawAcceptanceInput(
        mode: FlawEvaluationMode.b31,
        thickness: null,
        length: 8,
        height: 2,
        bottomDepth: 20,
      ),
    );
    final zeroLength = evaluator.evaluate(
      const FlawAcceptanceInput(
        mode: FlawEvaluationMode.b31,
        thickness: 25,
        length: 0,
        height: 2,
        bottomDepth: 20,
      ),
    );

    expect(missingThickness.error, contains('positive numbers'));
    expect(zeroLength.error, contains('positive numbers'));
  });

  test('rejects flaw geometry outside the wall', () {
    final evaluation = evaluator.evaluate(
      const FlawAcceptanceInput(
        mode: FlawEvaluationMode.b31,
        thickness: 10,
        length: 4,
        height: 3,
        bottomDepth: 2,
      ),
    );

    expect(evaluation.error, contains('cannot be less than Flaw Height'));
    expect(evaluation.result, isNull);
  });

  test('matches the prototype B31 surface sample behavior', () {
    final evaluation = evaluator.evaluate(
      const FlawAcceptanceInput(
        mode: FlawEvaluationMode.b31,
        thickness: 25.4,
        length: 8,
        height: 2,
        bottomDepth: 25,
      ),
    );
    final result = evaluation.result!;

    expect(result.geometry.position, FlawPosition.surface);
    expect(result.geometry.topLigament, 23);
    expect(result.geometry.bottomLigament, closeTo(0.4, 1e-10));
    expect(result.accepted, isFalse);
    expect(result.maximumHeight, closeTo(1.397, 1e-10));
    expect(result.maximumLength, closeTo(5.588, 1e-10));
  });

  test('evaluates embedded B31 flaw using aspect-ratio interpolation', () {
    final evaluation = evaluator.evaluate(
      const FlawAcceptanceInput(
        mode: FlawEvaluationMode.b31,
        thickness: 25.4,
        length: 8,
        height: 2,
        bottomDepth: 15,
      ),
    );
    final result = evaluation.result!;

    expect(result.geometry.position, FlawPosition.subsurface);
    expect(result.accepted, isTrue);
    expect(result.maximumHeight, closeTo(2.4638, 1e-4));
  });

  test('reports mode-specific thickness range errors', () {
    final b31 = evaluator.evaluate(
      const FlawAcceptanceInput(
        mode: FlawEvaluationMode.b31,
        thickness: 301,
        length: 8,
        height: 2,
        bottomDepth: 150,
      ),
    );
    final api650 = evaluator.evaluate(
      const FlawAcceptanceInput(
        mode: FlawEvaluationMode.api650,
        thickness: 44,
        length: 8,
        height: 2,
        bottomDepth: 20,
      ),
    );

    expect(b31.error, contains('exceeds 300.0 mm limit'));
    expect(api650.error, contains('6.0 mm to < 44.0 mm'));
  });

  test('uses the Division 2 Table 7.8 thickness interpolation', () {
    final evaluation = evaluator.evaluate(
      const FlawAcceptanceInput(
        mode: FlawEvaluationMode.div2,
        thickness: 10,
        length: 3,
        height: 1,
        bottomDepth: 9.8,
      ),
    );
    final result = evaluation.result!;

    expect(result.thicknessTier, contains('Table 7.8'));
    expect(result.maximumHeight, closeTo(1.04, 1e-10));
    expect(result.accepted, isFalse);
  });

  test('uses API 650 thickness brackets and recording alert', () {
    final evaluation = evaluator.evaluate(
      const FlawAcceptanceInput(
        mode: FlawEvaluationMode.api650,
        thickness: 25,
        length: 60,
        height: 1,
        bottomDepth: 22,
      ),
    );
    final result = evaluation.result!;

    expect(result.maximumLength, 75);
    expect(result.accepted, isTrue);
    expect(result.recordAlert, isTrue);
  });
}
