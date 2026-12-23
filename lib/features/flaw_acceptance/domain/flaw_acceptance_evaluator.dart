import 'dart:math' as math;

enum FlawEvaluationMode { b31_1, b31_3, div2, api650 }

enum FlawPosition { surface, subsurface }

enum FlawEvaluationStatus { accepted, rejected, outOfScope }

enum FlawInterpolationMode { linear, stepDown }

enum FlawPairDisposition { separate, combined, aligned }

class FlawAcceptanceInput {
  const FlawAcceptanceInput({
    required this.mode,
    required this.thickness,
    required this.length,
    required this.height,
    this.bottomDepth,
    this.nearestSurfaceLigament,
    this.oppositeThickness,
    this.claddingThickness = 0,
    this.interpolationMode = FlawInterpolationMode.linear,
  });

  final FlawEvaluationMode mode;
  final double? thickness;
  final double? length;
  final double? height;
  final double? bottomDepth;
  final double? nearestSurfaceLigament;
  final double? oppositeThickness;
  final double claddingThickness;
  final FlawInterpolationMode interpolationMode;
}

class FlawGeometry {
  const FlawGeometry({
    required this.topLigament,
    required this.bottomLigament,
    required this.minimumLigament,
    required this.position,
    required this.surfaceSide,
  });

  final double topLigament;
  final double bottomLigament;
  final double minimumLigament;
  final FlawPosition position;
  final String surfaceSide;
}

class FlawAcceptanceResult {
  const FlawAcceptanceResult({
    required this.mode,
    required this.standardTitle,
    required this.thicknessTier,
    required this.geometry,
    required this.status,
    required this.clause,
    required this.reason,
    required this.evaluatedHeightLabel,
    required this.evaluatedHeight,
    required this.maximumHeight,
    required this.aspectRatioLabel,
    required this.aspectRatio,
    required this.aspectRatioDisplay,
    required this.length,
    required this.maximumLength,
    required this.maximumRatio,
    required this.recordAlert,
    required this.reclassified,
  });

  final FlawEvaluationMode mode;
  final String standardTitle;
  final String thicknessTier;
  final FlawGeometry geometry;
  final FlawEvaluationStatus status;
  final String clause;
  final String reason;
  final String evaluatedHeightLabel;
  final double evaluatedHeight;
  final double maximumHeight;
  final String aspectRatioLabel;
  final double aspectRatio;
  final String aspectRatioDisplay;
  final double length;
  final double maximumLength;
  final String maximumRatio;
  final bool recordAlert;
  final bool reclassified;

  bool get accepted => status == FlawEvaluationStatus.accepted;
}

class FlawEvaluation {
  const FlawEvaluation._({this.error, this.geometry, this.result});

  const FlawEvaluation.invalid(String message, {FlawGeometry? geometry})
    : this._(error: message, geometry: geometry);

  FlawEvaluation.valid(FlawAcceptanceResult result)
    : this._(geometry: result.geometry, result: result);

  final String? error;
  final FlawGeometry? geometry;
  final FlawAcceptanceResult? result;

  bool get isValid => result != null;
}

class FlawMeasurement {
  const FlawMeasurement({
    required this.height,
    required this.length,
    required this.nearestSurfaceLigament,
  });

  final double height;
  final double length;
  final double nearestSurfaceLigament;
}

class FlawPairInput {
  const FlawPairInput({
    required this.mode,
    required this.thickness,
    required this.first,
    required this.second,
    required this.axialGap,
    required this.throughWallGap,
    required this.parallelPlaneGap,
    this.oppositeThickness,
    this.claddingThickness = 0,
    this.interpolationMode = FlawInterpolationMode.linear,
  });

  final FlawEvaluationMode mode;
  final double thickness;
  final double? oppositeThickness;
  final double claddingThickness;
  final FlawInterpolationMode interpolationMode;
  final FlawMeasurement first;
  final FlawMeasurement second;
  final double axialGap;
  final double throughWallGap;
  final double parallelPlaneGap;
}

class FlawPairResult {
  const FlawPairResult({
    required this.disposition,
    required this.accepted,
    required this.ruleDetails,
    required this.first,
    required this.second,
    this.combined,
    this.combinedHeight,
    this.combinedLength,
    this.combinedLigament,
    this.alignedDepthCheckPassed,
  });

  final FlawPairDisposition disposition;
  final bool accepted;
  final String ruleDetails;
  final FlawAcceptanceResult first;
  final FlawAcceptanceResult second;
  final FlawAcceptanceResult? combined;
  final double? combinedHeight;
  final double? combinedLength;
  final double? combinedLigament;
  final bool? alignedDepthCheckPassed;
}

class FlawPairEvaluation {
  const FlawPairEvaluation._({this.error, this.result});

  const FlawPairEvaluation.invalid(String message) : this._(error: message);

  FlawPairEvaluation.valid(FlawPairResult result) : this._(result: result);

  final String? error;
  final FlawPairResult? result;

  bool get isValid => result != null;
}

class _Api650Row {
  const _Api650Row(this.minimumThickness, this.maximumThickness, this.values);

  final double minimumThickness;
  final double maximumThickness;
  final List<double?> values;
}

class FlawAcceptanceEvaluator {
  const FlawAcceptanceEvaluator();

  static const _sec8Table78Surface = [
    [6.0, 0.95],
    [10.0, 1.04],
    [13.0, 1.13],
  ];
  static const _sec8Table78Subsurface = [
    [6.0, 0.48],
    [10.0, 0.52],
    [13.0, 0.57],
  ];
  static const _sec8Table710Surface2564 = [
    [0.00, 0.031],
    [0.05, 0.033],
    [0.10, 0.036],
    [0.15, 0.041],
    [0.20, 0.047],
    [0.25, 0.055],
    [0.30, 0.064],
    [0.35, 0.074],
    [0.40, 0.083],
    [0.45, 0.085],
    [0.50, 0.087],
  ];
  static const _sec8Table710Subsurface2564 = [
    [0.00, 0.034],
    [0.05, 0.038],
    [0.10, 0.043],
    [0.15, 0.054],
    [0.20, 0.066],
    [0.25, 0.078],
    [0.30, 0.090],
    [0.35, 0.103],
    [0.40, 0.116],
    [0.45, 0.129],
    [0.50, 0.143],
  ];
  static const _sec8Table710Surface100300 = [
    [0.00, 0.019],
    [0.05, 0.020],
    [0.10, 0.022],
    [0.15, 0.025],
    [0.20, 0.028],
    [0.25, 0.033],
    [0.30, 0.038],
    [0.35, 0.044],
    [0.40, 0.050],
    [0.45, 0.051],
    [0.50, 0.052],
  ];
  static const _sec8Table710Subsurface100300 = [
    [0.00, 0.020],
    [0.05, 0.022],
    [0.10, 0.025],
    [0.15, 0.029],
    [0.20, 0.034],
    [0.25, 0.040],
    [0.30, 0.047],
    [0.35, 0.054],
    [0.40, 0.061],
    [0.45, 0.069],
    [0.50, 0.076],
  ];
  static const _sec8Table711Surface400 = [
    [0.00, 5.8],
    [0.05, 6.1],
    [0.10, 6.7],
    [0.15, 7.6],
    [0.20, 8.5],
    [0.25, 10.1],
    [0.30, 11.6],
    [0.35, 13.4],
    [0.40, 15.2],
    [0.45, 15.5],
    [0.50, 15.8],
  ];
  static const _sec8Table711Subsurface400 = [
    [0.00, 6.1],
    [0.05, 6.7],
    [0.10, 7.6],
    [0.15, 8.8],
    [0.20, 10.1],
    [0.25, 11.6],
    [0.30, 13.4],
    [0.35, 15.5],
    [0.40, 17.7],
    [0.45, 20.4],
    [0.50, 23.2],
  ];
  static const _b313Surface2565 = [
    [0.00, 0.031],
    [0.05, 0.033],
    [0.10, 0.036],
    [0.15, 0.041],
    [0.20, 0.047],
    [0.25, 0.055],
    [0.30, 0.064],
    [0.35, 0.074],
    [0.40, 0.083],
    [0.45, 0.085],
    [0.50, 0.087],
  ];
  static const _b313Surface100300 = [
    [0.00, 0.019],
    [0.05, 0.020],
    [0.10, 0.022],
    [0.15, 0.025],
    [0.20, 0.028],
    [0.25, 0.033],
    [0.30, 0.038],
    [0.35, 0.044],
    [0.40, 0.050],
    [0.45, 0.051],
    [0.50, 0.052],
  ];
  static const _b313Subsurface2565 = [
    [0.00, 0.068],
    [0.10, 0.076],
    [0.20, 0.086],
    [0.30, 0.108],
    [0.40, 0.132],
    [0.50, 0.156],
    [0.60, 0.180],
    [0.70, 0.206],
    [0.80, 0.232],
    [0.90, 0.258],
    [1.00, 0.286],
  ];
  static const _b313Subsurface100300 = [
    [0.00, 0.040],
    [0.10, 0.044],
    [0.20, 0.050],
    [0.30, 0.058],
    [0.40, 0.066],
    [0.50, 0.080],
    [0.60, 0.094],
    [0.70, 0.108],
    [0.80, 0.122],
    [0.90, 0.138],
    [1.00, 0.152],
  ];
  static const _b311Surface2564 = [
    [0.00, 0.031],
    [0.05, 0.033],
    [0.10, 0.036],
    [0.15, 0.041],
    [0.20, 0.047],
    [0.25, 0.055],
    [0.30, 0.064],
    [0.35, 0.074],
    [0.40, 0.083],
    [0.45, 0.085],
    [0.50, 0.087],
  ];
  static const _b311Surface100300 = [
    [0.00, 0.019],
    [0.05, 0.020],
    [0.10, 0.022],
    [0.15, 0.025],
    [0.20, 0.028],
    [0.25, 0.033],
    [0.30, 0.038],
    [0.35, 0.044],
    [0.40, 0.050],
    [0.45, 0.051],
    [0.50, 0.052],
  ];
  static const _b311Subsurface2564 = [
    [0.00, 0.068],
    [0.10, 0.076],
    [0.20, 0.086],
    [0.30, 0.098],
    [0.40, 0.114],
    [0.50, 0.132],
    [0.60, 0.156],
    [0.70, 0.180],
    [0.80, 0.210],
    [0.90, 0.246],
    [1.00, 0.286],
  ];
  static const _b311Subsurface100300 = [
    [0.00, 0.040],
    [0.10, 0.044],
    [0.20, 0.050],
    [0.30, 0.058],
    [0.40, 0.066],
    [0.50, 0.076],
    [0.60, 0.088],
    [0.70, 0.102],
    [0.80, 0.116],
    [0.90, 0.134],
    [1.00, 0.152],
  ];
  static const _api650Rows = <_Api650Row>[
    _Api650Row(6, 10, [8, 4, 3, 5, 3, null, null, null]),
    _Api650Row(10, 13, [8, 8, 4, 14, 5, 4, null, null]),
    _Api650Row(13, 19, [8, 8, 4, 38, 8, 5, 4, 3]),
    _Api650Row(19, 25, [8, 8, 4, 75, 13, 8, 6, 5]),
    _Api650Row(25, 32, [9, 8, 4, 100, 20, 9, 8, 6]),
    _Api650Row(32, 40, [9, 8, 4, 125, 30, 10, 8, 8]),
    _Api650Row(40, 44, [9, 8, 4, 150, 38, 10, 9, 8]),
  ];

  FlawEvaluation evaluate(FlawAcceptanceInput input) {
    final geometryResult = _geometryFor(input);
    if (geometryResult.error != null) {
      return FlawEvaluation.invalid(geometryResult.error!);
    }

    return FlawEvaluation.valid(
      _evaluateValidated(
        mode: input.mode,
        thickness: geometryResult.thickness!,
        length: input.length!,
        height: input.height!,
        geometry: geometryResult.geometry!,
        interpolationMode: input.interpolationMode,
      ),
    );
  }

  FlawPairEvaluation evaluatePair(FlawPairInput input) {
    final t2 = input.oppositeThickness;
    if (!_positive(input.thickness) ||
        (t2 != null && !_positive(t2)) ||
        !_nonNegative(input.claddingThickness) ||
        !_nonNegative(input.axialGap) ||
        !_nonNegative(input.throughWallGap) ||
        !_nonNegative(input.parallelPlaneGap)) {
      return const FlawPairEvaluation.invalid(
        'Thicknesses must be positive; cladding and flaw gaps cannot be negative.',
      );
    }

    final thickness = t2 == null
        ? input.thickness
        : math.min(input.thickness, t2);
    final firstInput = _measurementInput(input, input.first);
    final secondInput = _measurementInput(input, input.second);
    final firstEvaluation = evaluate(firstInput);
    final secondEvaluation = evaluate(secondInput);
    if (!firstEvaluation.isValid || !secondEvaluation.isValid) {
      return FlawPairEvaluation.invalid(
        firstEvaluation.error ?? secondEvaluation.error!,
      );
    }
    final first = firstEvaluation.result!;
    final second = secondEvaluation.result!;
    final h1 = input.first.height;
    final l1 = input.first.length;
    final s1 = _adjustedLigament(
      input.first.nearestSurfaceLigament,
      input.claddingThickness,
    );
    final h2 = input.second.height;
    final l2 = input.second.length;
    final s2 = _adjustedLigament(
      input.second.nearestSurfaceLigament,
      input.claddingThickness,
    );
    final pair = _pairDisposition(
      input.mode,
      thickness,
      h1,
      l1,
      s1,
      h2,
      l2,
      s2,
      input.axialGap,
      input.throughWallGap,
      input.parallelPlaneGap,
    );

    if (pair.disposition == FlawPairDisposition.combined) {
      final combinedEvaluation = evaluate(
        FlawAcceptanceInput(
          mode: input.mode,
          thickness: input.thickness,
          oppositeThickness: input.oppositeThickness,
          claddingThickness: input.claddingThickness,
          length: pair.combinedLength,
          height: pair.combinedHeight,
          nearestSurfaceLigament: pair.combinedLigament,
          interpolationMode: input.interpolationMode,
        ),
      );
      if (!combinedEvaluation.isValid) {
        return FlawPairEvaluation.invalid(combinedEvaluation.error!);
      }
      final combined = combinedEvaluation.result!;
      return FlawPairEvaluation.valid(
        FlawPairResult(
          disposition: pair.disposition,
          accepted: combined.accepted,
          ruleDetails: pair.ruleDetails,
          first: first,
          second: second,
          combined: combined,
          combinedHeight: pair.combinedHeight,
          combinedLength: pair.combinedLength,
          combinedLigament: pair.combinedLigament,
        ),
      );
    }

    var accepted = first.accepted && second.accepted;
    bool? alignedDepthCheckPassed;
    if (pair.disposition == FlawPairDisposition.aligned) {
      final a1 = first.geometry.position == FlawPosition.surface
          ? first.evaluatedHeight
          : first.evaluatedHeight / 2;
      final a2 = second.geometry.position == FlawPosition.surface
          ? second.evaluatedHeight
          : second.evaluatedHeight / 2;
      final allow1 = first.geometry.position == FlawPosition.surface
          ? first.maximumHeight
          : first.maximumHeight / 2;
      final allow2 = second.geometry.position == FlawPosition.surface
          ? second.maximumHeight
          : second.maximumHeight / 2;
      alignedDepthCheckPassed = a1 + a2 <= (allow1 + allow2) / 2 + 0.001;
      accepted = accepted && alignedDepthCheckPassed;
    }

    return FlawPairEvaluation.valid(
      FlawPairResult(
        disposition: pair.disposition,
        accepted: accepted,
        ruleDetails: pair.ruleDetails,
        first: first,
        second: second,
        alignedDepthCheckPassed: alignedDepthCheckPassed,
      ),
    );
  }

  FlawAcceptanceInput _measurementInput(
    FlawPairInput pair,
    FlawMeasurement measurement,
  ) => FlawAcceptanceInput(
    mode: pair.mode,
    thickness: pair.thickness,
    oppositeThickness: pair.oppositeThickness,
    claddingThickness: pair.claddingThickness,
    length: measurement.length,
    height: measurement.height,
    nearestSurfaceLigament: measurement.nearestSurfaceLigament,
    interpolationMode: pair.interpolationMode,
  );

  ({String? error, double? thickness, FlawGeometry? geometry}) _geometryFor(
    FlawAcceptanceInput input,
  ) {
    final t1 = input.thickness;
    final l = input.length;
    final h = input.height;
    final t2 = input.oppositeThickness;
    if (t1 == null ||
        l == null ||
        h == null ||
        !_positive(t1) ||
        !_positive(l) ||
        !_positive(h) ||
        (t2 != null && !_positive(t2)) ||
        !_nonNegative(input.claddingThickness)) {
      return (
        error: 'Thickness, length, and height must be positive; optional thickness must be positive and cladding cannot be negative.',
        thickness: null,
        geometry: null,
      );
    }
    final thickness = t2 == null ? t1 : math.min(t1, t2);
    double ligament;
    double topLigament;
    double bottomLigament;
    if (input.nearestSurfaceLigament != null) {
      if (!_nonNegative(input.nearestSurfaceLigament!)) {
        return (
          error: 'Nearest surface ligament must be zero or greater.',
          thickness: null,
          geometry: null,
        );
      }
      ligament = _adjustedLigament(
        input.nearestSurfaceLigament!,
        input.claddingThickness,
      );
      topLigament = ligament;
      bottomLigament = math.max(0, thickness - h - ligament);
    } else if (input.bottomDepth != null && _positive(input.bottomDepth!)) {
      if (input.bottomDepth! < h || input.bottomDepth! > thickness) {
        return (
          error: 'Bottom depth must be at least flaw height and cannot exceed the governing wall thickness.',
          thickness: null,
          geometry: null,
        );
      }
      topLigament = input.bottomDepth! - h;
      bottomLigament = thickness - input.bottomDepth!;
      ligament = math.max(
        0,
        math.min(topLigament, bottomLigament) - input.claddingThickness,
      );
    } else {
      return (
        error: 'Enter the nearest surface ligament or bottom depth.',
        thickness: null,
        geometry: null,
      );
    }
    if (h + ligament > thickness + 1e-9) {
      return (
        error: 'Flaw height and nearest surface ligament cannot exceed the governing wall thickness.',
        thickness: null,
        geometry: null,
      );
    }
    final surface = ligament <= 0.5 * h + 1e-9;
    final geometry = FlawGeometry(
      topLigament: topLigament,
      bottomLigament: bottomLigament,
      minimumLigament: ligament,
      position: surface ? FlawPosition.surface : FlawPosition.subsurface,
      surfaceSide: input.bottomDepth == null
          ? 'NEAREST'
          : topLigament <= bottomLigament
          ? 'TOP (OD)'
          : 'BOTTOM (ID)',
    );
    return (error: null, thickness: thickness, geometry: geometry);
  }

  FlawAcceptanceResult _evaluateValidated({
    required FlawEvaluationMode mode,
    required double thickness,
    required double length,
    required double height,
    required FlawGeometry geometry,
    required FlawInterpolationMode interpolationMode,
  }) {
    final ligament = geometry.minimumLigament;
    var isSurface = ligament <= 0.001;
    var reclassified = false;
    var effectiveHeight = height;
    if (!isSurface && ligament <= 0.5 * height + 1e-9) {
      isSurface = true;
      reclassified = true;
      effectiveHeight = height + ligament;
    }

    switch (mode) {
      case FlawEvaluationMode.div2:
        return _evaluateDiv2(
          thickness,
          length,
          geometry,
          isSurface,
          reclassified,
          effectiveHeight,
        );
      case FlawEvaluationMode.b31_3:
        return _evaluateB313(
          thickness,
          length,
          geometry,
          isSurface,
          reclassified,
          effectiveHeight,
          interpolationMode,
        );
      case FlawEvaluationMode.b31_1:
        return _evaluateB311(
          thickness,
          length,
          geometry,
          isSurface,
          reclassified,
          effectiveHeight,
          interpolationMode,
        );
      case FlawEvaluationMode.api650:
        return _evaluateApi650(
          thickness,
          length,
          geometry,
          isSurface,
          reclassified,
          effectiveHeight,
        );
    }
  }

  FlawAcceptanceResult _evaluateDiv2(
    double t,
    double l,
    FlawGeometry geometry,
    bool isSurface,
    bool reclassified,
    double effectiveHeight,
  ) {
    final aMeasured = isSurface ? effectiveHeight : effectiveHeight / 2;
    final ratio = math.min(0.5, aMeasured / l);
    late final double allowableA;
    late final String clause;
    late final String note;
    late final double maxLength;
    if (t < 6) {
      return _outOfScope(
        FlawEvaluationMode.div2,
        t,
        geometry,
        effectiveHeight,
        'ASME Sec. VIII Div. 2 (< 6 mm)',
        'Outside Table 7.8 thickness range (t < 6 mm) — Apply standard workmanship / RT criteria.',
        reclassified,
      );
    }
    if (t < 13) {
      final table = isSurface ? _sec8Table78Surface : _sec8Table78Subsurface;
      allowableA = _interpolate(t, table);
      clause = 'ASME Sec. VIII Div. 2 Table 7.8 (6 ≤ t < 13 mm)';
      maxLength = 6.4;
      final passes = aMeasured <= allowableA + 1e-9 && l <= maxLength + 1e-9;
      note =
          'Evaluated a = ${_fixed(aMeasured, 2)} mm vs. max a_allow = ${_fixed(allowableA, 2)} mm (ℓ ≤ 6.4 mm).${t < 12.7 ? ' GUARDRAIL: t < 12.7 mm (1/2 in.) — verify applicability before using heavy-wall fracture tables.' : ''}';
      return _result(
        mode: FlawEvaluationMode.div2,
        t: t,
        geometry: geometry,
        accepted: passes,
        clause: clause,
        reason: note,
        effectiveHeight: effectiveHeight,
        evaluatedHeight: aMeasured,
        evaluatedHeightLabel: isSurface
            ? 'Effective Height a (H + S)'
            : 'Effective Half-Height a (H/2)',
        maximumHeight: isSurface ? allowableA : 2 * allowableA,
        aspectRatioLabel: 'Aspect Ratio (a/ℓ)',
        aspectRatio: ratio,
        length: l,
        maximumLength: maxLength,
        maximumRatio: _fixed(allowableA / t, 3),
        reclassified: reclassified,
        surface: isSurface,
      );
    }
    if (t < 25) {
      allowableA = (isSurface ? 0.087 : 0.143) * t;
      clause = 'ASME Sec. VIII Div. 2 Table 7.9 (13 ≤ t < 25 mm)';
      maxLength = 6.4;
      final passes = aMeasured <= allowableA + 1e-9 && l <= maxLength + 1e-9;
      note =
          'Evaluated a/t = ${_fixed(aMeasured / t, 4)} vs. max ${(isSurface ? 0.087 : 0.143).toStringAsFixed(3)} (ℓ ≤ 6.4 mm).';
      return _result(
        mode: FlawEvaluationMode.div2,
        t: t,
        geometry: geometry,
        accepted: passes,
        clause: clause,
        reason: note,
        effectiveHeight: effectiveHeight,
        evaluatedHeight: aMeasured,
        evaluatedHeightLabel: isSurface
            ? 'Effective Height a (H + S)'
            : 'Effective Half-Height a (H/2)',
        maximumHeight: isSurface ? allowableA : 2 * allowableA,
        aspectRatioLabel: 'Aspect Ratio (a/ℓ)',
        aspectRatio: ratio,
        length: l,
        maximumLength: maxLength,
        maximumRatio: _fixed(allowableA / t, 3),
        reclassified: reclassified,
        surface: isSurface,
      );
    }

    final table2564 = isSurface
        ? _sec8Table710Surface2564
        : _sec8Table710Subsurface2564;
    final table100300 = isSurface
        ? _sec8Table710Surface100300
        : _sec8Table710Subsurface100300;
    final table400 = isSurface
        ? _sec8Table711Surface400
        : _sec8Table711Subsurface400;
    if (t <= 64) {
      allowableA = t * _interpolate(ratio, table2564);
      clause = 'ASME Sec. VIII Div. 2 Table 7.10 (25 ≤ t ≤ 64 mm)';
    } else if (t < 100) {
      final low = _interpolate(ratio, table2564);
      final high = _interpolate(ratio, table100300);
      allowableA = t * (low + (t - 64) / 36 * (high - low));
      clause = 'ASME Sec. VIII Div. 2 Table 7.10 (64–100 mm interpolation)';
    } else if (t <= 300) {
      allowableA = t * _interpolate(ratio, table100300);
      clause = 'ASME Sec. VIII Div. 2 Table 7.10 (100 ≤ t ≤ 300 mm)';
    } else if (t < 400) {
      final a300 = 300 * _interpolate(ratio, table100300);
      final a400 = _interpolate(ratio, table400);
      allowableA = a300 + (t - 300) / 100 * (a400 - a300);
      clause =
          'ASME Sec. VIII Div. 2 Tables 7.10 & 7.11 (300–400 mm interpolation)';
    } else {
      allowableA = _interpolate(ratio, table400);
      clause = 'ASME Sec. VIII Div. 2 Table 7.11 (t ≥ 400 mm)';
    }
    maxLength = 6.4;
    final passes = aMeasured <= allowableA + 1e-9;
    note =
        'Aspect ratio a/ℓ = ${_fixed(aMeasured / math.max(0.1, l), 3)} → evaluated a = ${_fixed(aMeasured, 2)} mm vs. max a_allow = ${_fixed(allowableA, 2)} mm (ℓ governed by a/ℓ; Note (e) floor = 6.4 mm).${t > 200 ? ' Table 7.10 Notes (f)/(g): t > 200 mm — verify S_u ≤ 655 MPa, PWHT status & K_Ic ≥ 132 MPa√m.' : ''}';
    return _result(
      mode: FlawEvaluationMode.div2,
      t: t,
      geometry: geometry,
      accepted: passes,
      clause: clause,
      reason: note,
      effectiveHeight: effectiveHeight,
      evaluatedHeight: aMeasured,
      evaluatedHeightLabel: isSurface
          ? 'Effective Height a (H + S)'
          : 'Effective Half-Height a (H/2)',
      maximumHeight: isSurface ? allowableA : 2 * allowableA,
      aspectRatioLabel: 'Aspect Ratio (a/ℓ)',
      aspectRatio: ratio,
      length: l,
      maximumLength: maxLength,
      maximumRatio: _fixed(allowableA / t, 4),
      reclassified: reclassified,
      surface: isSurface,
    );
  }

  FlawAcceptanceResult _evaluateB313(
    double t,
    double l,
    FlawGeometry geometry,
    bool isSurface,
    bool reclassified,
    double effectiveHeight,
    FlawInterpolationMode interpolationMode,
  ) {
    if (t > 0 && t < 25.4) {
      final maxLength = t <= 19 ? 6.0 : t / 3;
      return _result(
        mode: FlawEvaluationMode.b31_3,
        t: t,
        geometry: geometry,
        accepted: l <= maxLength + 1e-9,
        clause: 'ASME B31.3 Para. 344.6.2 Workmanship (T < 25.4 mm)',
        reason:
            'Workmanship evaluation: Max ℓ = ${_fixed(maxLength, 1)} mm (${t <= 19 ? 'T ≤ 19 mm' : 'T/3'}). Verify amplitude against Notch/SDH (>80% FSH).',
        effectiveHeight: effectiveHeight,
        evaluatedHeight: effectiveHeight,
        evaluatedHeightLabel: 'Effective Height H_eff',
        maximumHeight: effectiveHeight,
        aspectRatioLabel: 'Aspect Ratio (H_eff/ℓ)',
        aspectRatio: effectiveHeight / l,
        length: l,
        maximumLength: maxLength,
        maximumRatio: 'Workmanship',
        reclassified: reclassified,
        surface: isSurface,
      );
    }
    if (t <= 0 || t > 300) {
      return _outOfScope(
        FlawEvaluationMode.b31_3,
        t,
        geometry,
        effectiveHeight,
        'ASME B31.3 App. R (25.4 ≤ Tw ≤ 300 mm)',
        'Outside Table R308-1/R308-2 thickness range (≤ 300 mm) — Apply standard workmanship / RT criteria.',
        reclassified,
      );
    }
    final maximumRatio = isSurface ? 0.5 : 1.0;
    final aspect = math.min(maximumRatio, effectiveHeight / l);
    final lowTable = isSurface ? _b313Surface2565 : _b313Subsurface2565;
    final highTable = isSurface ? _b313Surface100300 : _b313Subsurface100300;
    final low = _lookupCurve(aspect, lowTable, interpolationMode);
    final high = _lookupCurve(aspect, highTable, interpolationMode);
    final ratio = t <= 65
        ? low
        : t >= 100
        ? high
        : low + (t - 65) / 35 * (high - low);
    final maxHeight = ratio * t;
    return _result(
      mode: FlawEvaluationMode.b31_3,
      t: t,
      geometry: geometry,
      accepted: effectiveHeight <= maxHeight + 1e-9,
      clause: isSurface
          ? 'ASME B31.3 App. R Table R308-1 (Surface)'
          : 'ASME B31.3 App. R Table R308-2 (Subsurface)',
      reason:
          'h_F/ℓ_F = ${_fixed(effectiveHeight / math.max(0.1, l), 3)} (${interpolationMode.name}) → Max h_F/Tw = ${_fixed(ratio, 4)} (Max H = ${_fixed(maxHeight, 2)} mm).',
      effectiveHeight: effectiveHeight,
      evaluatedHeight: effectiveHeight,
      evaluatedHeightLabel: 'Effective Height H_eff',
      maximumHeight: maxHeight,
      aspectRatioLabel: 'Aspect Ratio (H_eff/ℓ)',
      aspectRatio: aspect,
      length: l,
      maximumLength: l,
      maximumRatio: _fixed(ratio, 4),
      reclassified: reclassified,
      surface: isSurface,
    );
  }

  FlawAcceptanceResult _evaluateB311(
    double t,
    double l,
    FlawGeometry geometry,
    bool isSurface,
    bool reclassified,
    double effectiveHeight,
    FlawInterpolationMode interpolationMode,
  ) {
    if (t > 300) {
      return _outOfScope(
        FlawEvaluationMode.b31_1,
        t,
        geometry,
        effectiveHeight,
        'ASME B31.1 App. O (t ≤ 300 mm)',
        'Outside Table O-9-2/O-9-3 thickness range (t > 300 mm) — Apply standard workmanship / RT criteria.',
        reclassified,
      );
    }
    if (t < 25) {
      final maximumRatio = isSurface ? 0.100 : 0.286;
      final maxHeight = maximumRatio * t;
      return _result(
        mode: FlawEvaluationMode.b31_1,
        t: t,
        geometry: geometry,
        accepted: effectiveHeight <= maxHeight + 1e-9 && l <= 6.4 + 1e-9,
        clause: 'ASME B31.1 App. O Table O-9-1 (t < 25 mm)',
        reason:
            'Table O-9-1: h/t = ${_fixed(effectiveHeight / t, 4)} vs. max ${_fixed(maximumRatio, 3)} and ℓ ≤ 6.4 mm.',
        effectiveHeight: effectiveHeight,
        evaluatedHeight: effectiveHeight,
        evaluatedHeightLabel: 'Effective Height H_eff',
        maximumHeight: maxHeight,
        aspectRatioLabel: 'Aspect Ratio (H_eff/ℓ)',
        aspectRatio: effectiveHeight / l,
        length: l,
        maximumLength: 6.4,
        maximumRatio: _fixed(maximumRatio, 3),
        reclassified: reclassified,
        surface: isSurface,
      );
    }
    final maxAspect = isSurface ? 0.5 : 1.0;
    final aspect = math.min(maxAspect, effectiveHeight / l);
    final lowTable = isSurface ? _b311Surface2564 : _b311Subsurface2564;
    final highTable = isSurface ? _b311Surface100300 : _b311Subsurface100300;
    final low = _lookupCurve(aspect, lowTable, interpolationMode);
    final high = _lookupCurve(aspect, highTable, interpolationMode);
    final ratio = t <= 64
        ? low
        : t >= 100
        ? high
        : low + (t - 64) / 36 * (high - low);
    final maxHeight = ratio * t;
    final maxLength = 4 * t;
    return _result(
      mode: FlawEvaluationMode.b31_1,
      t: t,
      geometry: geometry,
      accepted: effectiveHeight <= maxHeight + 1e-9 && l <= maxLength + 1e-9,
      clause: isSurface
          ? 'ASME B31.1 App. O Table O-9-2 (Surface)'
          : 'ASME B31.1 App. O Table O-9-3 (Subsurface)',
      reason:
          'h/ℓ = ${_fixed(effectiveHeight / math.max(0.1, l), 3)} → Max h/t = ${_fixed(ratio, 4)}; Note (c) max ℓ ≤ 4t (${_fixed(maxLength, 1)} mm).',
      effectiveHeight: effectiveHeight,
      evaluatedHeight: effectiveHeight,
      evaluatedHeightLabel: 'Effective Height H_eff',
      maximumHeight: maxHeight,
      aspectRatioLabel: 'Aspect Ratio (H_eff/ℓ)',
      aspectRatio: aspect,
      length: l,
      maximumLength: maxLength,
      maximumRatio: _fixed(ratio, 4),
      reclassified: reclassified,
      surface: isSurface,
    );
  }

  FlawAcceptanceResult _evaluateApi650(
    double t,
    double l,
    FlawGeometry geometry,
    bool isSurface,
    bool reclassified,
    double effectiveHeight,
  ) {
    _Api650Row? row;
    for (final candidate in _api650Rows) {
      if (t >= candidate.minimumThickness && t < candidate.maximumThickness) {
        row = candidate;
        break;
      }
    }
    if (row == null) {
      return _outOfScope(
        FlawEvaluationMode.api650,
        t,
        geometry,
        effectiveHeight,
        'API 650 Annex U Table U.1a (6 ≤ t < 44 mm)',
        'Outside Table U.1a thickness range (6 to < 44 mm) — Apply standard workmanship / RT criteria.',
        reclassified,
      );
    }
    final offset = isSurface ? 0 : 3;
    final thresholds = isSurface
        ? const [2.0, 2.5, 3.0]
        : const [2.0, 3.0, 4.0, 5.0, 6.0];
    int? selected;
    for (var index = 0; index < thresholds.length; index++) {
      if (effectiveHeight <= thresholds[index] + 1e-9) {
        selected = index;
        break;
      }
    }
    final maximumHeight = thresholds.last;
    if (selected == null || row.values[offset + selected] == null) {
      return _result(
        mode: FlawEvaluationMode.api650,
        t: t,
        geometry: geometry,
        accepted: false,
        clause:
            'API 650 Annex U Table U.1a (${_fixed(row.minimumThickness, 0)} to < ${_fixed(row.maximumThickness, 0)} mm)',
        reason:
            'Height h = ${_fixed(effectiveHeight, 2)} mm is NOT ALLOWED in Table U.1a for this thickness bracket.',
        effectiveHeight: effectiveHeight,
        evaluatedHeight: effectiveHeight,
        evaluatedHeightLabel: 'Effective Height H_eff',
        maximumHeight: maximumHeight,
        aspectRatioLabel: 'Thickness Bracket',
        aspectRatio: row.minimumThickness,
        length: l,
        maximumLength: 0,
        maximumRatio: 't ≥ ${_fixed(row.minimumThickness, 0)} mm',
        reclassified: reclassified,
        surface: isSurface,
      );
    }
    final maximumLength = row.values[offset + selected]!;
    return _result(
      mode: FlawEvaluationMode.api650,
      t: t,
      geometry: geometry,
      accepted: l <= maximumLength + 1e-9,
      clause:
          'API 650 Annex U Table U.1a (${_fixed(row.minimumThickness, 0)} to < ${_fixed(row.maximumThickness, 0)} mm)',
      reason: isSurface
          ? 'Table U.1a Footnote (b): Surface flaw must also satisfy MT/PT characterization limitations of U.6.6.2.'
          : 'Matched Table U.1a column h ≤ ${_fixed(thresholds[selected], 1)} mm → Max acceptable length ℓ = ${_fixed(maximumLength, 1)} mm.',
      effectiveHeight: effectiveHeight,
      evaluatedHeight: effectiveHeight,
      evaluatedHeightLabel: 'Effective Height H_eff',
      maximumHeight: maximumHeight,
      aspectRatioLabel: 'Thickness Bracket',
      aspectRatio: row.minimumThickness,
      length: l,
      maximumLength: maximumLength,
      maximumRatio: 't ≥ ${_fixed(row.minimumThickness, 0)} mm',
      recordAlert: l >= 0.75 * maximumLength,
      reclassified: reclassified,
      surface: isSurface,
    );
  }

  FlawAcceptanceResult _result({
    required FlawEvaluationMode mode,
    required double t,
    required FlawGeometry geometry,
    required bool accepted,
    required String clause,
    required String reason,
    required double effectiveHeight,
    required double evaluatedHeight,
    required String evaluatedHeightLabel,
    required double maximumHeight,
    required String aspectRatioLabel,
    required double aspectRatio,
    required double length,
    required double maximumLength,
    required String maximumRatio,
    required bool reclassified,
    required bool surface,
    bool recordAlert = false,
  }) => FlawAcceptanceResult(
    mode: mode,
    standardTitle: _standardTitle(mode),
    thicknessTier: clause,
    geometry: FlawGeometry(
      topLigament: geometry.topLigament,
      bottomLigament: geometry.bottomLigament,
      minimumLigament: geometry.minimumLigament,
      position: surface ? FlawPosition.surface : FlawPosition.subsurface,
      surfaceSide: geometry.surfaceSide,
    ),
    status: accepted
        ? FlawEvaluationStatus.accepted
        : FlawEvaluationStatus.rejected,
    clause: clause,
    reason: reason,
    evaluatedHeightLabel: evaluatedHeightLabel,
    evaluatedHeight: evaluatedHeight,
    maximumHeight: maximumHeight,
    aspectRatioLabel: aspectRatioLabel,
    aspectRatio: aspectRatio,
    aspectRatioDisplay: _fixed(aspectRatio, 3),
    length: length,
    maximumLength: maximumLength,
    maximumRatio: maximumRatio,
    recordAlert: recordAlert,
    reclassified: reclassified,
  );

  FlawAcceptanceResult _outOfScope(
    FlawEvaluationMode mode,
    double t,
    FlawGeometry geometry,
    double effectiveHeight,
    String clause,
    String note,
    bool reclassified,
  ) => FlawAcceptanceResult(
    mode: mode,
    standardTitle: _standardTitle(mode),
    thicknessTier: clause,
    geometry: geometry,
    status: FlawEvaluationStatus.outOfScope,
    clause: clause,
    reason: note,
    evaluatedHeightLabel: 'Effective Height H_eff',
    evaluatedHeight: effectiveHeight,
    maximumHeight: 0,
    aspectRatioLabel: 'Thickness',
    aspectRatio: t,
    aspectRatioDisplay: '${_fixed(t, 2)} mm',
    length: 0,
    maximumLength: 0,
    maximumRatio: 'Out of scope',
    recordAlert: false,
    reclassified: reclassified,
  );

  ({
    FlawPairDisposition disposition,
    String ruleDetails,
    double combinedHeight,
    double combinedLength,
    double combinedLigament,
  })
  _pairDisposition(
    FlawEvaluationMode mode,
    double t,
    double h1,
    double l1,
    double s1,
    double h2,
    double l2,
    double s2,
    double gapX,
    double gapZ,
    double gapY,
  ) {
    final surface1 = s1 <= 0.01;
    final surface2 = s2 <= 0.01;
    var disposition = FlawPairDisposition.separate;
    var combinedHeight = math.max(h1, h2);
    final combinedLength = l1 + l2 + gapX;
    var combinedLigament = math.min(s1, s2);
    var details = '';

    if (mode == FlawEvaluationMode.div2) {
      final coplanar = gapY <= 13;
      final d1 = surface1 ? h1 : h1 / 2;
      final d2 = surface2 ? h2 : h2 / 2;
      final limX = surface1 || surface2
          ? math.max(surface1 ? 0.5 * d1 : d1, surface2 ? 0.5 * d2 : d2)
          : math.max(d1, d2);
      final limZ = math.max(d1, d2);
      if (coplanar && gapX <= limX && gapZ <= limZ) {
        disposition = FlawPairDisposition.combined;
        combinedHeight = h1 + h2 + gapZ;
        if (surface1 || surface2) {
          combinedLigament = 0;
          details = 'Figs. 7.14–7.16: Combined flaw locked as Surface (one flaw is surface-connected).';
        } else if (combinedLigament > 0 &&
            combinedLigament < 0.2 * combinedHeight) {
          combinedHeight += combinedLigament;
          combinedLigament = 0;
          details =
              'Figs. 7.14–7.16: ΔY=${_fixed(gapY, 1)}≤13 mm, ΔX=${_fixed(gapX, 1)}≤${_fixed(limX, 1)} mm, ΔZ=${_fixed(gapZ, 1)}≤${_fixed(limZ, 1)} mm (and S < 0.2·H_comb → Reclassified as Surface).';
        } else {
          details =
              'Figs. 7.14–7.16: ΔY=${_fixed(gapY, 1)}≤13 mm, ΔX=${_fixed(gapX, 1)}≤${_fixed(limX, 1)} mm, ΔZ=${_fixed(gapZ, 1)}≤${_fixed(limZ, 1)} mm.';
        }
      } else if (coplanar && gapX <= 0.001 && gapZ > limZ) {
        disposition = FlawPairDisposition.aligned;
        details =
            'Fig. 7.17 Multiple Aligned Planar Flaws (ΔY=${_fixed(gapY, 1)}≤13 mm, overlapping axially): Evaluated separately for length, and average depth checked against (a_allow1 + a_allow2)/2.';
      } else {
        details =
            'Figs. 7.14–7.16 Limits: ΔY ≤ 13 mm (actual ${_fixed(gapY, 1)}), ΔX ≤ ${_fixed(limX, 1)} mm (actual ${_fixed(gapX, 1)}), ΔZ ≤ ${_fixed(limZ, 1)} mm (actual ${_fixed(gapZ, 1)}).';
      }
    } else if (mode == FlawEvaluationMode.b31_3) {
      final limY = math.min(12.7, 0.5 * t);
      final limH = math.max(h1, h2);
      if (gapY <= limY && gapX < limH && gapZ < limH) {
        disposition = FlawPairDisposition.combined;
        combinedHeight = h1 + h2 + gapZ;
      }
      details =
          'B31.3 App. R Rules (1)–(3): ΔY ≤ min(12.7, 0.5Tw)=${_fixed(limY, 1)} mm, ΔX < ${_fixed(limH, 1)} mm, ΔZ < ${_fixed(limH, 1)} mm.';
    } else if (mode == FlawEvaluationMode.b31_1) {
      final limY = math.min(13.0, 0.5 * t);
      final limH = math.max(h1, h2);
      if (gapY <= limY && gapX < limH && gapZ < limH) {
        disposition = FlawPairDisposition.combined;
        combinedHeight = h1 + h2 + gapZ;
      }
      details =
          'B31.1 App. O(b) Rules (1)–(3): ΔY ≤ min(13, 0.5t)=${_fixed(limY, 1)} mm, ΔX < ${_fixed(limH, 1)} mm, ΔZ < ${_fixed(limH, 1)} mm.';
    } else {
      final limL = math.max(l1, l2);
      final limH = math.max(h1, h2);
      if (gapY <= 13 && gapX < limL && gapZ < limH) {
        disposition = FlawPairDisposition.combined;
        combinedHeight = h1 + h2 + gapZ;
      }
      details =
          'API 650 U.6.5.1–U.6.5.3: ΔY ≤ 13 mm, ΔX < ${_fixed(limL, 1)} mm, ΔZ < ${_fixed(limH, 1)} mm.';
    }
    return (
      disposition: disposition,
      ruleDetails: details,
      combinedHeight: combinedHeight,
      combinedLength: combinedLength,
      combinedLigament: combinedLigament,
    );
  }

  double _lookupCurve(
    double ratio,
    List<List<double>> points,
    FlawInterpolationMode mode,
  ) => mode == FlawInterpolationMode.stepDown
      ? _stepDown(ratio, points)
      : _interpolate(ratio, points);

  double _stepDown(double x, List<List<double>> points) {
    var value = points.first[1];
    for (final point in points) {
      if (x >= point[0] - 1e-9) value = point[1];
    }
    return value;
  }

  double _interpolate(double x, List<List<double>> points) {
    if (x <= points.first[0]) return points.first[1];
    if (x >= points.last[0]) return points.last[1];
    for (var index = 0; index < points.length - 1; index++) {
      final low = points[index];
      final high = points[index + 1];
      if (x >= low[0] && x <= high[0]) {
        final fraction = (x - low[0]) / (high[0] - low[0]);
        return low[1] + fraction * (high[1] - low[1]);
      }
    }
    return points.last[1];
  }

  String _standardTitle(FlawEvaluationMode mode) => switch (mode) {
    FlawEvaluationMode.b31_1 => 'ASME B31.1 Appendix O',
    FlawEvaluationMode.b31_3 => 'ASME B31.3 Appendix R',
    FlawEvaluationMode.div2 => 'ASME Section VIII, Division 2 (Part 7)',
    FlawEvaluationMode.api650 => 'API 650 Annex U (Table U.1a)',
  };

  bool _positive(double value) => value.isFinite && value > 0;
  bool _nonNegative(double value) => value.isFinite && value >= 0;
  double _adjustedLigament(double value, double cladding) =>
      math.max(0, value - cladding);
  String _fixed(double value, int digits) => value.toStringAsFixed(digits);
}
