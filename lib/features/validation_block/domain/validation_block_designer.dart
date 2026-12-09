import 'dart:math' as math;

import 'package:ndt_suite/features/flaw_acceptance/domain/flaw_acceptance_evaluator.dart';

enum ValidationBlockGeometry { flatPlate, pipe }

enum ValidationBlockAccess { oneSide, twoSide }

enum ValidationBlockFlawType { od, subsurface, id }

enum ValidationBlockGrooveSide { near, centerline, far }

enum ValidationBlockGrooveSymmetry { symmetric, asymmetric }

class ValidationBlockFlawInput {
  const ValidationBlockFlawInput({
    required this.id,
    required this.active,
    required this.type,
    required this.side,
    required this.subsurfaceDepthMm,
    required this.spacingAfterMm,
  });

  final String id;
  final bool active;
  final ValidationBlockFlawType type;
  final ValidationBlockGrooveSide side;
  final double subsurfaceDepthMm;
  final double spacingAfterMm;
}

class ValidationBlockGrooveInput {
  const ValidationBlockGrooveInput({
    required this.symmetry,
    required this.rootGapMm,
    required this.rootFaceHeightMm,
    required this.hotPassHeightMm,
    required this.symmetricHotPassAngleDegrees,
    required this.symmetricFillAngleDegrees,
    required this.leftHotPassAngleDegrees,
    required this.rightHotPassAngleDegrees,
    required this.leftFillAngleDegrees,
    required this.rightFillAngleDegrees,
    required this.capHeightMm,
    required this.idPenetrationMm,
  });

  final ValidationBlockGrooveSymmetry symmetry;
  final double rootGapMm;
  final double rootFaceHeightMm;
  final double hotPassHeightMm;
  final double symmetricHotPassAngleDegrees;
  final double symmetricFillAngleDegrees;
  final double leftHotPassAngleDegrees;
  final double rightHotPassAngleDegrees;
  final double leftFillAngleDegrees;
  final double rightFillAngleDegrees;
  final double capHeightMm;
  final double idPenetrationMm;
}

class ValidationBlockInput {
  const ValidationBlockInput({
    required this.code,
    required this.geometry,
    required this.access,
    required this.thicknessMm,
    required this.lengthMm,
    required this.widthMm,
    required this.pipeOutsideDiameterMm,
    required this.flawScalePercent,
    required this.leftMarginMm,
    required this.rightMarginMm,
    required this.groove,
    required this.flaws,
  });

  final FlawEvaluationMode code;
  final ValidationBlockGeometry geometry;
  final ValidationBlockAccess access;
  final double thicknessMm;
  final double lengthMm;
  final double widthMm;
  final double pipeOutsideDiameterMm;
  final int flawScalePercent;
  final double leftMarginMm;
  final double rightMarginMm;
  final ValidationBlockGrooveInput groove;
  final List<ValidationBlockFlawInput> flaws;
}

class ValidationBlockFlawSizes {
  const ValidationBlockFlawSizes({
    required this.surfaceHeightMm,
    required this.surfaceLengthMm,
    required this.subsurfaceHeightMm,
    required this.subsurfaceLengthMm,
    required this.aspectNote,
  });

  final double surfaceHeightMm;
  final double surfaceLengthMm;
  final double subsurfaceHeightMm;
  final double subsurfaceLengthMm;
  final String aspectNote;
}

class ValidationBlockGroove {
  const ValidationBlockGroove({
    required this.rootGapMm,
    required this.rootFaceHeightMm,
    required this.hotPassHeightMm,
    required this.fillHeightMm,
    required this.capHeightMm,
    required this.idPenetrationMm,
    required this.leftHotPassAngleDegrees,
    required this.rightHotPassAngleDegrees,
    required this.leftFillAngleDegrees,
    required this.rightFillAngleDegrees,
    required this.leftRootHalfWidthMm,
    required this.rightRootHalfWidthMm,
    required this.leftHotPassHalfWidthMm,
    required this.rightHotPassHalfWidthMm,
    required this.leftOdHalfWidthMm,
    required this.rightOdHalfWidthMm,
    required this.odWidthMm,
    required this.warning,
  });

  final double rootGapMm;
  final double rootFaceHeightMm;
  final double hotPassHeightMm;
  final double fillHeightMm;
  final double capHeightMm;
  final double idPenetrationMm;
  final double leftHotPassAngleDegrees;
  final double rightHotPassAngleDegrees;
  final double leftFillAngleDegrees;
  final double rightFillAngleDegrees;
  final double leftRootHalfWidthMm;
  final double rightRootHalfWidthMm;
  final double leftHotPassHalfWidthMm;
  final double rightHotPassHalfWidthMm;
  final double leftOdHalfWidthMm;
  final double rightOdHalfWidthMm;
  final double odWidthMm;
  final String? warning;
}

class ValidationBlockPlacedFlaw {
  const ValidationBlockPlacedFlaw({
    required this.id,
    required this.type,
    required this.side,
    required this.heightMm,
    required this.lengthMm,
    required this.startXMm,
    required this.centerXMm,
    required this.endXMm,
    required this.depthFromOdMm,
    required this.odLigamentMm,
    required this.idLigamentMm,
    required this.minimumLigamentMm,
    required this.ligamentIsValid,
    required this.spacingAfterMm,
  });

  final String id;
  final ValidationBlockFlawType type;
  final ValidationBlockGrooveSide side;
  final double heightMm;
  final double lengthMm;
  final double startXMm;
  final double centerXMm;
  final double endXMm;
  final double depthFromOdMm;
  final double odLigamentMm;
  final double idLigamentMm;
  final double minimumLigamentMm;
  final bool ligamentIsValid;
  final double spacingAfterMm;
}

class ValidationBlockDesign {
  const ValidationBlockDesign({
    required this.flawSizes,
    required this.groove,
    required this.placedFlaws,
    required this.minimumRequiredLengthMm,
    required this.lengthFits,
    required this.autoFitLengthMm,
    required this.autoFitWidthMm,
  });

  final ValidationBlockFlawSizes flawSizes;
  final ValidationBlockGroove groove;
  final List<ValidationBlockPlacedFlaw> placedFlaws;
  final double minimumRequiredLengthMm;
  final bool lengthFits;
  final double autoFitLengthMm;
  final double autoFitWidthMm;
}

class ValidationBlockCalculation {
  const ValidationBlockCalculation._({this.design, this.error});

  const ValidationBlockCalculation.valid(ValidationBlockDesign design)
    : this._(design: design);

  const ValidationBlockCalculation.invalid(String error) : this._(error: error);

  final ValidationBlockDesign? design;
  final String? error;

  bool get isValid => design != null;
}

class ValidationBlockDesigner {
  const ValidationBlockDesigner();

  static const _flawEvaluator = FlawAcceptanceEvaluator();
  static const _degreesToRadians = math.pi / 180;

  ValidationBlockCalculation evaluate(ValidationBlockInput input) {
    final error = _validate(input);
    if (error != null) return ValidationBlockCalculation.invalid(error);

    final flawSizes = _calculateFlawSizes(input);
    final groove = _calculateGroove(input);
    final placedFlaws = _placeFlaws(input, flawSizes);
    final requiredLength =
        input.leftMarginMm +
        input.rightMarginMm +
        placedFlaws.fold<double>(0, (sum, flaw) => sum + flaw.lengthMm) +
        _spacingBetween(placedFlaws);
    final autoFitLength = math.max(
      150.0,
      (requiredLength / 10).ceilToDouble() * 10,
    );
    final skipWidth =
        2 * input.thicknessMm * math.tan(65 * _degreesToRadians) + 100;
    final minimumWidth = math.max(220.0, (skipWidth / 10).roundToDouble() * 10);
    final autoFitWidth = input.geometry == ValidationBlockGeometry.pipe
        ? math
              .min(math.pi * input.pipeOutsideDiameterMm, minimumWidth)
              .toDouble()
        : minimumWidth;

    if (!requiredLength.isFinite ||
        !autoFitLength.isFinite ||
        !autoFitWidth.isFinite) {
      return const ValidationBlockCalculation.invalid(
        'The entered dimensions produce an unrepresentable block layout.',
      );
    }

    return ValidationBlockCalculation.valid(
      ValidationBlockDesign(
        flawSizes: flawSizes,
        groove: groove,
        placedFlaws: placedFlaws,
        minimumRequiredLengthMm: requiredLength,
        lengthFits: input.lengthMm >= requiredLength,
        autoFitLengthMm: autoFitLength,
        autoFitWidthMm: autoFitWidth,
      ),
    );
  }

  String? _validate(ValidationBlockInput input) {
    if (input.code != FlawEvaluationMode.b31 &&
        input.code != FlawEvaluationMode.div2) {
      return 'Validation Block sizing supports the B31 and Division 2 prototype modes only.';
    }
    if (!_isInRange(input.thicknessMm, 6, 450) ||
        !_isInRange(input.lengthMm, 100, double.infinity) ||
        !_isInRange(input.widthMm, 100, double.infinity)) {
      return 'Thickness must be 6–450 mm; block length and width must be at least 100 mm.';
    }
    if (input.geometry == ValidationBlockGeometry.pipe &&
        !_isInRange(input.pipeOutsideDiameterMm, 50, double.infinity)) {
      return 'Pipe outside diameter must be at least 50 mm.';
    }
    if (input.flawScalePercent < 40 ||
        input.flawScalePercent > 100 ||
        input.flawScalePercent % 5 != 0) {
      return 'Flaw scaling must be between 40% and 100% in 5% steps.';
    }
    if (!_isInRange(input.leftMarginMm, 0, double.infinity) ||
        !_isInRange(input.rightMarginMm, 0, double.infinity)) {
      return 'Left and right edge margins cannot be negative.';
    }

    final expectedFlawCount = input.access == ValidationBlockAccess.oneSide
        ? 6
        : 3;
    if (input.flaws.length != expectedFlawCount) {
      return 'The selected access mode requires $expectedFlawCount flaw positions.';
    }
    for (final flaw in input.flaws) {
      if (flaw.id.isEmpty ||
          !_isInRange(flaw.subsurfaceDepthMm, 0.5, double.infinity) ||
          !_isInRange(flaw.spacingAfterMm, 0, double.infinity)) {
        return 'Each flaw needs an ID, a depth of at least 0.5 mm, and non-negative spacing.';
      }
    }

    final groove = input.groove;
    if (!_isInRange(groove.rootGapMm, 0, 20) ||
        !_isInRange(groove.rootFaceHeightMm, 0, double.infinity) ||
        !_isInRange(groove.hotPassHeightMm, 0, double.infinity) ||
        !_isInRange(groove.capHeightMm, 0, 10) ||
        !_isInRange(groove.idPenetrationMm, 0, 8)) {
      return 'Groove dimensions must be non-negative and within their prototype ranges.';
    }
    final angles = groove.symmetry == ValidationBlockGrooveSymmetry.symmetric
        ? [
            groove.symmetricHotPassAngleDegrees,
            groove.symmetricFillAngleDegrees,
          ]
        : [
            groove.leftHotPassAngleDegrees,
            groove.rightHotPassAngleDegrees,
            groove.leftFillAngleDegrees,
            groove.rightFillAngleDegrees,
          ];
    if (angles.any((angle) => !_isInRange(angle, 0, 75))) {
      return 'Groove bevel angles must be between 0° and 75°.';
    }
    return null;
  }

  ValidationBlockFlawSizes _calculateFlawSizes(ValidationBlockInput input) {
    final thickness = input.thicknessMm;
    final evaluationThickness = math.min(thickness, 300.0);
    final isDiv2 = input.code == FlawEvaluationMode.div2;
    final surfaceLengthRatio = isDiv2 && evaluationThickness < 25 ? null : 0.25;
    const subSampleHeightToLengthRatio = 0.5;
    final subFlawAspectRatio = isDiv2 ? 0.25 : 0.5;

    final surface = _evaluateSizingSample(
      mode: input.code,
      thickness: evaluationThickness,
      height: 0.1,
      bottomDepth: 0.1,
      aspectRatio: surfaceLengthRatio ?? 0.25,
    );
    final subsurface = _evaluateSizingSample(
      mode: input.code,
      thickness: evaluationThickness,
      height: 0.2,
      bottomDepth: evaluationThickness / 2,
      aspectRatio: subSampleHeightToLengthRatio,
    );

    var surfaceHeight = surface.maximumHeight;
    var subsurfaceEffectiveHeight = subsurface.maximumHeight;
    if (isDiv2 && thickness > 300) {
      if (thickness >= 400) {
        surfaceHeight = 10.1;
        subsurfaceEffectiveHeight = 11.6;
      } else {
        final fraction = (thickness - 300) / 100;
        surfaceHeight = 9.9 + (10.1 - 9.9) * fraction;
        subsurfaceEffectiveHeight = 12.0 + (11.6 - 12.0) * fraction;
      }
    }

    final surfaceLength = surfaceLengthRatio == null
        ? 6.4
        : surfaceHeight / surfaceLengthRatio;
    final subsurfaceHeight = input.code == FlawEvaluationMode.div2
        ? 2 * subsurfaceEffectiveHeight
        : subsurfaceEffectiveHeight;
    final subsurfaceLength = input.code == FlawEvaluationMode.div2
        ? subsurfaceEffectiveHeight / subFlawAspectRatio
        : subsurfaceHeight / subFlawAspectRatio;
    final scale = input.flawScalePercent / 100;

    return ValidationBlockFlawSizes(
      surfaceHeightMm: surfaceHeight * scale,
      surfaceLengthMm: surfaceLength * scale,
      subsurfaceHeightMm: subsurfaceHeight * scale,
      subsurfaceLengthMm: subsurfaceLength * scale,
      aspectNote: input.code == FlawEvaluationMode.b31
          ? 'ASME B31 prototype table; surface h/l=0.25, subsurface h/l=0.50'
          : 'ASME Section VIII Division 2 prototype table; a/l=0.25',
    );
  }

  FlawAcceptanceResult _evaluateSizingSample({
    required FlawEvaluationMode mode,
    required double thickness,
    required double height,
    required double bottomDepth,
    required double aspectRatio,
  }) {
    final length = height / aspectRatio;
    final result = _flawEvaluator.evaluate(
      FlawAcceptanceInput(
        mode: mode,
        thickness: thickness,
        length: length,
        height: height,
        bottomDepth: bottomDepth,
      ),
    );
    if (result.result == null) {
      throw StateError(
        'The reference flaw-size sample was rejected: ${result.error}',
      );
    }
    return result.result!;
  }

  ValidationBlockGroove _calculateGroove(ValidationBlockInput input) {
    final value = input.groove;
    final symmetric = value.symmetry == ValidationBlockGrooveSymmetry.symmetric;
    final hpLeft = symmetric
        ? value.symmetricHotPassAngleDegrees
        : value.leftHotPassAngleDegrees;
    final hpRight = symmetric
        ? value.symmetricHotPassAngleDegrees
        : value.rightHotPassAngleDegrees;
    final fillLeft = symmetric
        ? value.symmetricFillAngleDegrees
        : value.leftFillAngleDegrees;
    final fillRight = symmetric
        ? value.symmetricFillAngleDegrees
        : value.rightFillAngleDegrees;
    var rootFaceHeight = value.rootFaceHeightMm;
    var hotPassHeight = value.hotPassHeightMm;
    String? warning;

    if (rootFaceHeight + hotPassHeight >= input.thicknessMm) {
      warning = 'Root face plus hot-pass height reaches or exceeds wall thickness; fill height is clamped to zero.';
      if (rootFaceHeight >= input.thicknessMm) {
        rootFaceHeight = input.thicknessMm;
        hotPassHeight = 0;
      } else {
        hotPassHeight = input.thicknessMm - rootFaceHeight;
      }
    }

    final fillHeight = math.max(
      0.0,
      input.thicknessMm - rootFaceHeight - hotPassHeight,
    );
    final leftRoot = value.rootGapMm / 2;
    final rightRoot = value.rootGapMm / 2;
    final leftHp =
        leftRoot + hotPassHeight * math.tan(hpLeft * _degreesToRadians);
    final rightHp =
        rightRoot + hotPassHeight * math.tan(hpRight * _degreesToRadians);
    final leftOd = leftHp + fillHeight * math.tan(fillLeft * _degreesToRadians);
    final rightOd =
        rightHp + fillHeight * math.tan(fillRight * _degreesToRadians);

    return ValidationBlockGroove(
      rootGapMm: value.rootGapMm,
      rootFaceHeightMm: rootFaceHeight,
      hotPassHeightMm: hotPassHeight,
      fillHeightMm: fillHeight,
      capHeightMm: value.capHeightMm,
      idPenetrationMm: value.idPenetrationMm,
      leftHotPassAngleDegrees: hpLeft,
      rightHotPassAngleDegrees: hpRight,
      leftFillAngleDegrees: fillLeft,
      rightFillAngleDegrees: fillRight,
      leftRootHalfWidthMm: leftRoot,
      rightRootHalfWidthMm: rightRoot,
      leftHotPassHalfWidthMm: leftHp,
      rightHotPassHalfWidthMm: rightHp,
      leftOdHalfWidthMm: leftOd,
      rightOdHalfWidthMm: rightOd,
      odWidthMm: leftOd + rightOd,
      warning: warning,
    );
  }

  List<ValidationBlockPlacedFlaw> _placeFlaws(
    ValidationBlockInput input,
    ValidationBlockFlawSizes sizes,
  ) {
    final activeFlaws = input.flaws.where((flaw) => flaw.active).toList();
    var cursor = input.leftMarginMm;
    final placed = <ValidationBlockPlacedFlaw>[];

    for (var index = 0; index < activeFlaws.length; index++) {
      final flaw = activeFlaws[index];
      final isSubsurface = flaw.type == ValidationBlockFlawType.subsurface;
      final height = isSubsurface
          ? sizes.subsurfaceHeightMm
          : sizes.surfaceHeightMm;
      final length = isSubsurface
          ? sizes.subsurfaceLengthMm
          : sizes.surfaceLengthMm;
      final depth = flaw.type == ValidationBlockFlawType.subsurface
          ? flaw.subsurfaceDepthMm
                .clamp(0.5, input.thicknessMm - height - 0.5)
                .toDouble()
          : flaw.type == ValidationBlockFlawType.od
          ? 0.0
          : input.thicknessMm - height;
      final odLigament = depth;
      final idLigament = math
          .max(0.0, input.thicknessMm - (depth + height))
          .toDouble();
      final minimumLigament = math.min(odLigament, idLigament);
      final spacingAfter = index < activeFlaws.length - 1
          ? flaw.spacingAfterMm
          : 0.0;
      placed.add(
        ValidationBlockPlacedFlaw(
          id: flaw.id,
          type: flaw.type,
          side: flaw.side,
          heightMm: height,
          lengthMm: length,
          startXMm: cursor,
          centerXMm: cursor + length / 2,
          endXMm: cursor + length,
          depthFromOdMm: depth,
          odLigamentMm: odLigament,
          idLigamentMm: idLigament,
          minimumLigamentMm: minimumLigament,
          ligamentIsValid: !isSubsurface || minimumLigament > 0.5 * height,
          spacingAfterMm: spacingAfter,
        ),
      );
      cursor += length + spacingAfter;
    }

    return placed;
  }

  double _spacingBetween(List<ValidationBlockPlacedFlaw> flaws) =>
      flaws.fold<double>(0, (sum, flaw) => sum + flaw.spacingAfterMm);

  bool _isInRange(double value, double minimum, double maximum) =>
      value.isFinite && value >= minimum && value <= maximum;
}
