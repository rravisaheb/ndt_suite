import 'package:flutter_test/flutter_test.dart';
import 'package:ndt_suite/features/flaw_acceptance/domain/flaw_acceptance_evaluator.dart';
import 'package:ndt_suite/features/validation_block/domain/validation_block_designer.dart';

void main() {
  const designer = ValidationBlockDesigner();

  test('matches the blueprint sizing heuristics and block fit', () {
    final calculation = designer.evaluate(_defaultInput());
    final design = calculation.design!;

    expect(design.flawSizes.surfaceHeightMm, 2);
    expect(design.flawSizes.surfaceLengthMm, 12);
    expect(design.flawSizes.subsurfaceHeightMm, 2.5);
    expect(design.flawSizes.subsurfaceLengthMm, 15);
    expect(design.qualification.minimumThicknessMm, 12.4);
    expect(design.qualification.maximumThicknessMm, 38.4);
    expect(design.qualification.pautSdhDiameterMm, 3.2);
    expect(design.qualification.tofdSdhDiameterMm, 3);
    expect(design.groove.fillHeightMm, closeTo(19.4, 1e-12));
    expect(design.groove.odWidthMm, greaterThan(23));
    expect(design.placedFlaws, hasLength(6));
    expect(design.placedFlaws.first.startXMm, 50);
    expect(design.placedFlaws.last.endXMm, lessThan(400));
    expect(design.minimumRequiredLengthMm, 398);
    expect(design.lengthFits, isTrue);
    expect(design.autoFitLengthMm, 400);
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

  test('uses API 650 CAD sizing defaults for that selected code', () {
    final sizes = designer
        .evaluate(_defaultInput(code: FlawEvaluationMode.api650))
        .design!
        .flawSizes;

    expect(sizes.surfaceHeightMm, 2.5);
    expect(sizes.surfaceLengthMm, 12);
    expect(sizes.subsurfaceHeightMm, 4);
    expect(sizes.subsurfaceLengthMm, 16);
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

  test('rejects invalid dimensions', () {
    final invalidThickness = designer.evaluate(_defaultInput(thicknessMm: 5));

    expect(invalidThickness.design, isNull);
    expect(invalidThickness.error, contains('Thickness'));
  });
}

ValidationBlockInput _defaultInput({
  FlawEvaluationMode code = FlawEvaluationMode.b31_3,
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
    spacingAfterMm: 44,
  ),
  ValidationBlockFlawInput(
    id: 'D2',
    active: true,
    type: ValidationBlockFlawType.od,
    side: ValidationBlockGrooveSide.far,
    subsurfaceDepthMm: 8,
    spacingAfterMm: 44,
  ),
  ValidationBlockFlawInput(
    id: 'D3',
    active: true,
    type: ValidationBlockFlawType.subsurface,
    side: ValidationBlockGrooveSide.near,
    subsurfaceDepthMm: 8,
    spacingAfterMm: 44,
  ),
  ValidationBlockFlawInput(
    id: 'D4',
    active: true,
    type: ValidationBlockFlawType.subsurface,
    side: ValidationBlockGrooveSide.far,
    subsurfaceDepthMm: 13,
    spacingAfterMm: 44,
  ),
  ValidationBlockFlawInput(
    id: 'D5',
    active: true,
    type: ValidationBlockFlawType.id,
    side: ValidationBlockGrooveSide.near,
    subsurfaceDepthMm: 8,
    spacingAfterMm: 44,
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
