import 'package:flutter_test/flutter_test.dart';
import 'package:ndt_suite/features/flaw_acceptance/domain/flaw_acceptance_evaluator.dart';
import 'package:ndt_suite/features/validation_block/domain/validation_block_designer.dart';

void main() {
  const designer = ValidationBlockDesigner();

  test('matches the B31 one-side sample sizes and block fit', () {
    final calculation = designer.evaluate(_defaultInput());
    final design = calculation.design!;

    expect(design.flawSizes.surfaceHeightMm, closeTo(1.397, 1e-9));
    expect(design.flawSizes.surfaceLengthMm, closeTo(5.588, 1e-9));
    expect(design.flawSizes.subsurfaceHeightMm, closeTo(3.9624, 1e-9));
    expect(design.flawSizes.subsurfaceLengthMm, closeTo(7.9248, 1e-9));
    expect(design.groove.fillHeightMm, closeTo(19.4, 1e-12));
    expect(design.groove.odWidthMm, greaterThan(23));
    expect(design.placedFlaws, hasLength(6));
    expect(design.placedFlaws.first.startXMm, 50);
    expect(design.placedFlaws.last.endXMm, lessThan(400));
    expect(design.minimumRequiredLengthMm, closeTo(363.2016, 1e-8));
    expect(design.lengthFits, isTrue);
    expect(design.autoFitLengthMm, 370);
    expect(design.autoFitWidthMm, 220);
  });

  test('preserves flaw aspect ratio when scaling dimensions', () {
    final fullSize = designer.evaluate(_defaultInput()).design!.flawSizes;
    final halfSize = designer
        .evaluate(_defaultInput(flawScalePercent: 50))
        .design!
        .flawSizes;

    expect(
      halfSize.surfaceHeightMm,
      closeTo(fullSize.surfaceHeightMm / 2, 1e-12),
    );
    expect(
      halfSize.surfaceLengthMm,
      closeTo(fullSize.surfaceLengthMm / 2, 1e-12),
    );
    expect(
      halfSize.subsurfaceHeightMm,
      closeTo(fullSize.subsurfaceHeightMm / 2, 1e-12),
    );
    expect(
      halfSize.subsurfaceLengthMm,
      closeTo(fullSize.subsurfaceLengthMm / 2, 1e-12),
    );
  });

  test('uses Division 2 sample sizes and thickness interpolation behavior', () {
    final at350 = designer
        .evaluate(
          _defaultInput(code: FlawEvaluationMode.div2, thicknessMm: 350),
        )
        .design!
        .flawSizes;
    final at450 = designer
        .evaluate(
          _defaultInput(code: FlawEvaluationMode.div2, thicknessMm: 450),
        )
        .design!
        .flawSizes;

    expect(at350.surfaceHeightMm, closeTo(10.0, 1e-9));
    expect(at350.subsurfaceHeightMm, closeTo(23.6, 1e-9));
    expect(at450.surfaceHeightMm, closeTo(10.1, 1e-9));
    expect(at450.subsurfaceHeightMm, closeTo(23.2, 1e-9));
  });

  test(
    'reports fit, subsurface ligament, groove, and pipe geometry states',
    () {
      final input = _defaultInput(
        geometry: ValidationBlockGeometry.pipe,
        pipeOutsideDiameterMm: 50,
        lengthMm: 200,
        groove: const ValidationBlockGrooveInput(
          symmetry: ValidationBlockGrooveSymmetry.symmetric,
          rootGapMm: 3,
          rootFaceHeightMm: 25.4,
          hotPassHeightMm: 4,
          symmetricHotPassAngleDegrees: 37.5,
          symmetricFillAngleDegrees: 20,
          leftHotPassAngleDegrees: 35,
          rightHotPassAngleDegrees: 25,
          leftFillAngleDegrees: 20,
          rightFillAngleDegrees: 10,
          capHeightMm: 2,
          idPenetrationMm: 1,
        ),
        flaws: [
          const ValidationBlockFlawInput(
            id: 'D1',
            active: true,
            type: ValidationBlockFlawType.subsurface,
            side: ValidationBlockGrooveSide.centerline,
            subsurfaceDepthMm: 0.5,
            spacingAfterMm: 0,
          ),
          ..._oneSideFlaws().skip(1),
        ],
      );
      final design = designer.evaluate(input).design!;

      expect(design.lengthFits, isFalse);
      expect(design.autoFitWidthMm, closeTo(157.0796, 1e-3));
      expect(design.groove.warning, isNotNull);
      expect(design.groove.fillHeightMm, 0);
      expect(design.placedFlaws.first.ligamentIsValid, isFalse);
    },
  );

  test('rejects invalid dimensions and unsupported acceptance modes', () {
    final invalidThickness = designer.evaluate(_defaultInput(thicknessMm: 5));
    final unsupportedCode = designer.evaluate(
      _defaultInput(code: FlawEvaluationMode.api650),
    );

    expect(invalidThickness.design, isNull);
    expect(invalidThickness.error, contains('Thickness'));
    expect(unsupportedCode.design, isNull);
    expect(unsupportedCode.error, contains('B31 and Division 2'));
  });
}

ValidationBlockInput _defaultInput({
  FlawEvaluationMode code = FlawEvaluationMode.b31,
  ValidationBlockGeometry geometry = ValidationBlockGeometry.flatPlate,
  ValidationBlockAccess access = ValidationBlockAccess.oneSide,
  double thicknessMm = 25.4,
  double lengthMm = 450,
  double widthMm = 250,
  double pipeOutsideDiameterMm = 273.1,
  int flawScalePercent = 100,
  ValidationBlockGrooveInput? groove,
  List<ValidationBlockFlawInput>? flaws,
}) {
  return ValidationBlockInput(
    code: code,
    geometry: geometry,
    access: access,
    thicknessMm: thicknessMm,
    lengthMm: lengthMm,
    widthMm: widthMm,
    pipeOutsideDiameterMm: pipeOutsideDiameterMm,
    flawScalePercent: flawScalePercent,
    leftMarginMm: 50,
    rightMarginMm: 50,
    groove: groove ?? _defaultGroove,
    flaws: flaws ?? _oneSideFlaws(),
  );
}

const _defaultGroove = ValidationBlockGrooveInput(
  symmetry: ValidationBlockGrooveSymmetry.symmetric,
  rootGapMm: 3,
  rootFaceHeightMm: 2,
  hotPassHeightMm: 4,
  symmetricHotPassAngleDegrees: 37.5,
  symmetricFillAngleDegrees: 20,
  leftHotPassAngleDegrees: 35,
  rightHotPassAngleDegrees: 25,
  leftFillAngleDegrees: 20,
  rightFillAngleDegrees: 10,
  capHeightMm: 2,
  idPenetrationMm: 1,
);

List<ValidationBlockFlawInput> _oneSideFlaws() => const [
  ValidationBlockFlawInput(
    id: 'D1',
    active: true,
    type: ValidationBlockFlawType.od,
    side: ValidationBlockGrooveSide.near,
    subsurfaceDepthMm: 8,
    spacingAfterMm: 45,
  ),
  ValidationBlockFlawInput(
    id: 'D2',
    active: true,
    type: ValidationBlockFlawType.od,
    side: ValidationBlockGrooveSide.far,
    subsurfaceDepthMm: 8,
    spacingAfterMm: 45,
  ),
  ValidationBlockFlawInput(
    id: 'D3',
    active: true,
    type: ValidationBlockFlawType.subsurface,
    side: ValidationBlockGrooveSide.near,
    subsurfaceDepthMm: 8,
    spacingAfterMm: 45,
  ),
  ValidationBlockFlawInput(
    id: 'D4',
    active: true,
    type: ValidationBlockFlawType.subsurface,
    side: ValidationBlockGrooveSide.far,
    subsurfaceDepthMm: 13,
    spacingAfterMm: 45,
  ),
  ValidationBlockFlawInput(
    id: 'D5',
    active: true,
    type: ValidationBlockFlawType.id,
    side: ValidationBlockGrooveSide.near,
    subsurfaceDepthMm: 8,
    spacingAfterMm: 45,
  ),
  ValidationBlockFlawInput(
    id: 'D6',
    active: true,
    type: ValidationBlockFlawType.id,
    side: ValidationBlockGrooveSide.far,
    subsurfaceDepthMm: 8,
    spacingAfterMm: 0,
  ),
];
