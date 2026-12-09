import 'dart:math' as math;

enum FlawEvaluationMode { b31, div2, api650 }

enum FlawPosition { surface, subsurface }

class FlawAcceptanceInput {
  const FlawAcceptanceInput({
    required this.mode,
    required this.thickness,
    required this.length,
    required this.height,
    required this.bottomDepth,
  });

  final FlawEvaluationMode mode;
  final double? thickness;
  final double? length;
  final double? height;
  final double? bottomDepth;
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
    required this.accepted,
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
  });

  final FlawEvaluationMode mode;
  final String standardTitle;
  final String thicknessTier;
  final FlawGeometry geometry;
  final bool accepted;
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

class FlawAcceptanceEvaluator {
  const FlawAcceptanceEvaluator();

  static const _b31SurfaceTable = <List<double>>[
    [0.00, 0.031, 0.019],
    [0.05, 0.033, 0.020],
    [0.10, 0.036, 0.022],
    [0.15, 0.041, 0.025],
    [0.20, 0.047, 0.028],
    [0.25, 0.055, 0.033],
    [0.30, 0.064, 0.038],
    [0.35, 0.074, 0.044],
    [0.40, 0.083, 0.050],
    [0.45, 0.085, 0.051],
    [0.50, 0.087, 0.052],
  ];

  static const _b31SubsurfaceTable = <List<double>>[
    [0.00, 0.068, 0.040],
    [0.10, 0.076, 0.044],
    [0.20, 0.086, 0.050],
    [0.30, 0.108, 0.058],
    [0.40, 0.132, 0.066],
    [0.60, 0.180, 0.094],
    [0.80, 0.232, 0.122],
    [0.90, 0.258, 0.138],
    [1.00, 0.286, 0.152],
  ];

  static const _div2Table78 = <List<double>>[
    [6, 0.95, 0.48],
    [7, 0.97, 0.49],
    [8, 1.00, 0.50],
    [9, 1.02, 0.51],
    [10, 1.04, 0.52],
    [11, 1.07, 0.54],
    [12, 1.10, 0.55],
    [13, 1.13, 0.57],
  ];

  static const _div2Table710Surface = <List<double>>[
    [0.00, 0.031, 0.019],
    [0.05, 0.033, 0.020],
    [0.10, 0.036, 0.022],
    [0.15, 0.041, 0.025],
    [0.20, 0.047, 0.028],
    [0.25, 0.055, 0.033],
    [0.30, 0.064, 0.038],
    [0.35, 0.074, 0.044],
    [0.40, 0.083, 0.050],
    [0.50, 0.087, 0.052],
  ];

  static const _div2Table710Subsurface = <List<double>>[
    [0.00, 0.034, 0.020],
    [0.05, 0.038, 0.022],
    [0.10, 0.043, 0.025],
    [0.15, 0.054, 0.029],
    [0.20, 0.066, 0.034],
    [0.25, 0.078, 0.040],
    [0.30, 0.090, 0.047],
    [0.40, 0.116, 0.061],
    [0.45, 0.129, 0.069],
    [0.50, 0.143, 0.076],
  ];

  static const _api650Table = <List<double>>[
    [6, 8, 4, 3, 5, 3, 0, 0, 0],
    [10, 8, 8, 4, 5, 3, 0, 0, 0],
    [13, 8, 8, 4, 14, 5, 4, 0, 0],
    [19, 8, 8, 4, 38, 8, 5, 4, 3],
    [25, 9, 8, 4, 75, 13, 8, 6, 5],
    [32, 9, 8, 4, 100, 20, 9, 8, 6],
    [40, 9, 8, 4, 125, 30, 10, 8, 8],
  ];

  FlawEvaluation evaluate(FlawAcceptanceInput input) {
    final thickness = input.thickness;
    final length = input.length;
    final height = input.height;
    final bottomDepth = input.bottomDepth;

    final dimensions = [thickness, length, height, bottomDepth];
    if (dimensions.any(
      (value) => value == null || !value.isFinite || value <= 0,
    )) {
      return const FlawEvaluation.invalid(
        'All dimensions (t, l, h, Bottom Depth) must be positive numbers greater than zero.',
      );
    }

    final t = thickness!;
    final h = height!;
    final dBottom = bottomDepth!;

    if (dBottom < h) {
      return FlawEvaluation.invalid(
        'Bottom Depth (${_fixed(dBottom, 2)} mm) cannot be less than Flaw Height (${_fixed(h, 2)} mm).',
      );
    }
    if (h > t || dBottom > t) {
      return FlawEvaluation.invalid(
        'Flaw Height (${_fixed(h, 2)} mm) and Bottom Depth (${_fixed(dBottom, 2)} mm) cannot exceed Wall Thickness (${_fixed(t, 2)} mm).',
      );
    }

    final topLigament = dBottom - h;
    final bottomLigament = t - dBottom;
    final minimumLigament = math.min(topLigament, bottomLigament);
    final isSurface = minimumLigament <= 0.5 * h;
    final geometry = FlawGeometry(
      topLigament: topLigament,
      bottomLigament: bottomLigament,
      minimumLigament: minimumLigament,
      position: isSurface ? FlawPosition.surface : FlawPosition.subsurface,
      surfaceSide: topLigament <= 0.5 * h ? 'TOP (OD)' : 'BOTTOM (ID)',
    );

    switch (input.mode) {
      case FlawEvaluationMode.b31:
        if (t > 300) {
          return FlawEvaluation.invalid(
            'Wall thickness t = ${_fixed(t, 2)} mm exceeds 300.0 mm limit for ASME B31.1 / B31.3 Appendix R.',
            geometry: geometry,
          );
        }
        return FlawEvaluation.valid(_evaluateB31(input, geometry));
      case FlawEvaluationMode.div2:
        if (t < 6 || t > 300) {
          return FlawEvaluation.invalid(
            'Wall thickness t = ${_fixed(t, 2)} mm is outside ASME Sec. VIII Div. 2 range (6.0 to 300.0 mm).',
            geometry: geometry,
          );
        }
        return FlawEvaluation.valid(_evaluateDiv2(input, geometry));
      case FlawEvaluationMode.api650:
        if (t < 6 || t >= 44) {
          return FlawEvaluation.invalid(
            'Wall thickness t = ${_fixed(t, 2)} mm is outside API 650 Annex U range (6.0 mm to < 44.0 mm).',
            geometry: geometry,
          );
        }
        return FlawEvaluation.valid(_evaluateApi650(input, geometry));
    }
  }

  FlawAcceptanceResult _evaluateB31(
    FlawAcceptanceInput input,
    FlawGeometry geometry,
  ) {
    final t = input.thickness!;
    final l = input.length!;
    final h = input.height!;
    final aspect = h / l;
    final actualHeightRatio = h / t;
    final isSurface = geometry.position == FlawPosition.surface;

    if (t < 25) {
      const maxLength = 6.4;
      final maxHeightRatio = isSurface ? 0.100 : 0.286;
      final maxHeight = maxHeightRatio * t;
      final failLength = l > maxLength;
      final failHeight = actualHeightRatio > maxHeightRatio;
      final accepted = !failLength && !failHeight;
      final reason = accepted
          ? 'Accepted: Length (${_fixed(l, 2)} mm ≤ 6.40 mm) and height (${_fixed(h, 2)} mm ≤ ${_fixed(maxHeight, 2)} mm) comply.'
          : 'Rejected: ${_joinFailures([if (failLength) 'Length ${_fixed(l, 2)} mm > 6.40 mm', if (failHeight) 'Height ${_fixed(h, 2)} mm (h/t = ${_fixed(actualHeightRatio, 3)}) > ${_fixed(maxHeight, 2)} mm (h/t = ${_fixed(maxHeightRatio, 3)})'])}.';

      return FlawAcceptanceResult(
        mode: input.mode,
        standardTitle: 'ASME B31.1 & ASME B31.3 Appendix R',
        thicknessTier: 'Thickness Tier: t < 25 mm (ASME B31.1 Appendix O; B31.3 App. R applies ≥ 25 mm)',
        geometry: geometry,
        accepted: accepted,
        reason: reason,
        evaluatedHeightLabel: 'Through-Wall Height (h)',
        evaluatedHeight: h,
        maximumHeight: maxHeight,
        aspectRatioLabel: 'Aspect Ratio (h/l)',
        aspectRatio: aspect,
        aspectRatioDisplay: _fixed(aspect, 3),
        length: l,
        maximumLength: maxLength,
        maximumRatio: '${_fixed(maxHeightRatio, 3)} (h/t)',
        recordAlert: false,
      );
    }

    final table = isSurface ? _b31SurfaceTable : _b31SubsurfaceTable;
    final maxHeightRatio = _interpolateRatioTable(table, aspect, t, 65, 100);
    final maxHeight = maxHeightRatio * t;
    final maxLength = aspect > 0 ? math.min(4 * t, maxHeight / aspect) : 4 * t;
    final failLength = l > 4 * t;
    final failHeight = h > maxHeight;
    final accepted = !failLength && !failHeight;
    final reason = accepted
        ? 'Accepted: Height (${_fixed(h, 2)} mm ≤ ${_fixed(maxHeight, 2)} mm) and length (${_fixed(l, 2)} mm ≤ 4t = ${_fixed(4 * t, 1)} mm) comply.'
        : 'Rejected: ${_joinFailures([if (failLength) 'Length ${_fixed(l, 2)} mm > 4t (${_fixed(4 * t, 2)} mm)', if (failHeight) 'Height ${_fixed(h, 2)} mm > max ${_fixed(maxHeight, 2)} mm (h/t = ${_fixed(maxHeightRatio, 4)})'])}.';
    final thicknessTier = t <= 65
        ? '25–65 mm'
        : t >= 100
        ? '100–300 mm'
        : '2D interpolation 65–100 mm';

    return FlawAcceptanceResult(
      mode: input.mode,
      standardTitle: 'ASME B31.1 & ASME B31.3 Appendix R',
      thicknessTier:
          'Thickness Tier: 25 ≤ t ≤ 300 mm (Tables R308.1 / R308.2 — $thicknessTier)',
      geometry: geometry,
      accepted: accepted,
      reason: reason,
      evaluatedHeightLabel: 'Through-Wall Height (h)',
      evaluatedHeight: h,
      maximumHeight: maxHeight,
      aspectRatioLabel: 'Aspect Ratio (h/l)',
      aspectRatio: aspect,
      aspectRatioDisplay:
          '${_fixed(aspect, 3)}${aspect > (isSurface ? 0.5 : 1.0) ? ' (clamped)' : ''}',
      length: l,
      maximumLength: maxLength,
      maximumRatio: '${_fixed(maxHeightRatio, 4)} (h/t)',
      recordAlert: false,
    );
  }

  FlawAcceptanceResult _evaluateDiv2(
    FlawAcceptanceInput input,
    FlawGeometry geometry,
  ) {
    final t = input.thickness!;
    final l = input.length!;
    final h = input.height!;
    final isSurface = geometry.position == FlawPosition.surface;
    final effectiveHeight = isSurface ? h + geometry.minimumLigament : h / 2;
    final aspect = effectiveHeight / l;
    final evaluatedHeightLabel = isSurface
        ? 'Effective Height a (h+S)'
        : 'Effective Half-Ht a (h/2)';

    late String tier;
    late double maxHeight;
    late double maxHeightRatio;
    late double maxLength;
    late bool accepted;
    late String reason;

    if (t < 13) {
      tier = 'Thickness Tier: 6 ≤ t < 13 mm (Table 7.8 Linear Interpolation)';
      maxHeight = _interpolateDiv2Table78(t, isSurface);
      maxLength = 6.4;
      final failLength = l > maxLength;
      final failHeight = effectiveHeight > maxHeight;
      accepted = !failLength && !failHeight;
      reason = accepted
          ? 'Accepted: Effective height a = ${_fixed(effectiveHeight, 2)} mm (≤ ${_fixed(maxHeight, 2)} mm) and length l = ${_fixed(l, 2)} mm (≤ 6.40 mm) comply.'
          : 'Rejected: ${_joinFailures([if (failLength) 'Length ${_fixed(l, 2)} mm > 6.40 mm', if (failHeight) 'Effective height a = ${_fixed(effectiveHeight, 2)} mm > Table 7.8 limit ${_fixed(maxHeight, 2)} mm'])}.';
      maxHeightRatio = maxHeight / t;
    } else if (t < 25) {
      tier = 'Thickness Tier: 13 ≤ t < 25 mm (Table 7.9)';
      maxHeightRatio = isSurface ? 0.087 : 0.143;
      maxHeight = maxHeightRatio * t;
      maxLength = 6.4;
      final failLength = l > maxLength;
      final failHeight = effectiveHeight > maxHeight;
      accepted = !failLength && !failHeight;
      reason = accepted
          ? 'Accepted: Effective height a = ${_fixed(effectiveHeight, 2)} mm (≤ ${_fixed(maxHeight, 2)} mm) and length l = ${_fixed(l, 2)} mm (≤ 6.40 mm) comply.'
          : 'Rejected: ${_joinFailures([if (failLength) 'Length ${_fixed(l, 2)} mm > 6.40 mm', if (failHeight) 'Effective height a = ${_fixed(effectiveHeight, 2)} mm > Table 7.9 limit ${_fixed(maxHeight, 2)} mm'])}.';
    } else {
      final table = isSurface ? _div2Table710Surface : _div2Table710Subsurface;
      maxHeightRatio = _interpolateRatioTable(table, aspect, t, 64, 100);
      maxHeight = maxHeightRatio * t;
      maxLength = aspect > 0 ? math.min(4 * t, maxHeight / aspect) : 4 * t;
      final failLength = l > 4 * t;
      final failHeight = effectiveHeight > maxHeight;
      accepted = !failLength && !failHeight;
      reason = accepted
          ? 'Accepted: Effective height a = ${_fixed(effectiveHeight, 2)} mm (≤ ${_fixed(maxHeight, 2)} mm) and length l = ${_fixed(l, 2)} mm (≤ 4t = ${_fixed(4 * t, 1)} mm) comply.'
          : 'Rejected: ${_joinFailures([if (failLength) 'Length ${_fixed(l, 2)} mm > 4t (${_fixed(4 * t, 2)} mm)', if (failHeight) 'Effective height a = ${_fixed(effectiveHeight, 2)} mm > Table 7.10 limit ${_fixed(maxHeight, 2)} mm (a/t = ${_fixed(maxHeightRatio, 4)})'])}.';
      tier = t <= 64
          ? 'Thickness Tier: 25 ≤ t ≤ 300 mm (Table 7.10 — 25–64 mm)'
          : t >= 100
          ? 'Thickness Tier: 25 ≤ t ≤ 300 mm (Table 7.10 — 100–300 mm)'
          : 'Thickness Tier: 25 ≤ t ≤ 300 mm (Table 7.10 — 2D interpolation 64–100 mm)';
    }

    return FlawAcceptanceResult(
      mode: input.mode,
      standardTitle: 'ASME Section VIII, Division 2 (Part 7)',
      thicknessTier: tier,
      geometry: geometry,
      accepted: accepted,
      reason: reason,
      evaluatedHeightLabel: evaluatedHeightLabel,
      evaluatedHeight: effectiveHeight,
      maximumHeight: maxHeight,
      aspectRatioLabel: 'Effective Ratio (a/l)',
      aspectRatio: aspect,
      aspectRatioDisplay:
          '${_fixed(aspect, 3)}${t >= 25 && aspect > 0.5 ? ' (clamped)' : ''}',
      length: l,
      maximumLength: maxLength,
      maximumRatio: '${_fixed(maxHeightRatio, 4)} (a/t)',
      recordAlert: false,
    );
  }

  FlawAcceptanceResult _evaluateApi650(
    FlawAcceptanceInput input,
    FlawGeometry geometry,
  ) {
    final t = input.thickness!;
    final l = input.length!;
    final h = input.height!;
    final isSurface = geometry.position == FlawPosition.surface;
    final effectiveHeight = isSurface ? h + geometry.minimumLigament : h / 2;
    final row = _api650Row(t);
    final maxPermittedHeight = isSurface ? 3.0 : 6.0;
    var maxLength = 0.0;
    var heightExceedsCap = false;

    if (isSurface) {
      if (effectiveHeight <= 2.0) {
        maxLength = row[1];
      } else if (effectiveHeight <= 2.5) {
        maxLength = row[2];
      } else if (effectiveHeight <= 3.0) {
        maxLength = row[3];
      } else {
        heightExceedsCap = true;
      }
    } else {
      if (effectiveHeight <= 2.0) {
        maxLength = row[4];
      } else if (effectiveHeight <= 3.0) {
        maxLength = row[5];
      } else if (effectiveHeight <= 4.0) {
        maxLength = row[6];
      } else if (effectiveHeight <= 5.0) {
        maxLength = row[7];
      } else if (effectiveHeight <= 6.0) {
        maxLength = row[8];
      } else {
        heightExceedsCap = true;
      }
    }

    late bool accepted;
    late String reason;
    if (heightExceedsCap) {
      accepted = false;
      reason =
          'Rejected: Effective height a = ${_fixed(effectiveHeight, 2)} mm exceeds max permitted ${isSurface ? 'surface' : 'subsurface'} height (${_fixed(maxPermittedHeight, 1)} mm).';
    } else if (maxLength == 0) {
      accepted = false;
      reason =
          'Rejected: Effective height a = ${_fixed(effectiveHeight, 2)} mm is not permitted (Max Length = 0 mm) for t ≥ ${_fixed(row[0], 0)} mm bracket.';
    } else if (l > maxLength) {
      accepted = false;
      reason =
          'Rejected: Flaw length l = ${_fixed(l, 2)} mm exceeds Table U-1 limit of ${_fixed(maxLength, 1)} mm.';
    } else {
      accepted = true;
      reason =
          'Accepted: Effective height a = ${_fixed(effectiveHeight, 2)} mm and length l = ${_fixed(l, 2)} mm (≤ ${_fixed(maxLength, 1)} mm) comply with Table U-1.';
    }

    return FlawAcceptanceResult(
      mode: input.mode,
      standardTitle: 'API 650 Annex U (Table U-1)',
      thicknessTier:
          'Step-Bracket Lookup by Thickness & Effective Flaw Height (a)',
      geometry: geometry,
      accepted: accepted,
      reason: reason,
      evaluatedHeightLabel: isSurface
          ? 'Effective Height a (h+S)'
          : 'Effective Half-Ht a (h/2)',
      evaluatedHeight: effectiveHeight,
      maximumHeight: maxPermittedHeight,
      aspectRatioLabel: 'Thickness Bracket',
      aspectRatio: row[0],
      aspectRatioDisplay: 't ≥ ${_fixed(row[0], 0)} mm',
      length: l,
      maximumLength: maxLength,
      maximumRatio: '${_fixed(effectiveHeight / t, 4)} (a/t)',
      recordAlert: maxLength > 0 && l >= 0.75 * maxLength,
    );
  }

  double _interpolateRatioTable(
    List<List<double>> table,
    double ratio,
    double thickness,
    double lowThickness,
    double highThickness,
  ) {
    final clampedRatio = ratio.clamp(0, table.last[0]).toDouble();
    var lowValue = table.first[1];
    var highValue = table.first[2];

    for (var index = 0; index < table.length - 1; index++) {
      final lower = table[index];
      final upper = table[index + 1];
      if (clampedRatio >= lower[0] && clampedRatio <= upper[0]) {
        final fraction = (clampedRatio - lower[0]) / (upper[0] - lower[0]);
        lowValue = lower[1] + fraction * (upper[1] - lower[1]);
        highValue = lower[2] + fraction * (upper[2] - lower[2]);
        break;
      }
    }

    if (thickness <= lowThickness) return lowValue;
    if (thickness >= highThickness) return highValue;
    final thicknessFraction =
        (thickness - lowThickness) / (highThickness - lowThickness);
    return lowValue + thicknessFraction * (highValue - lowValue);
  }

  double _interpolateDiv2Table78(double thickness, bool isSurface) {
    final valueColumn = isSurface ? 1 : 2;
    if (thickness <= _div2Table78.first[0]) {
      return _div2Table78.first[valueColumn];
    }
    if (thickness >= _div2Table78.last[0]) {
      return _div2Table78.last[valueColumn];
    }
    for (var index = 0; index < _div2Table78.length - 1; index++) {
      final lower = _div2Table78[index];
      final upper = _div2Table78[index + 1];
      if (thickness >= lower[0] && thickness <= upper[0]) {
        final fraction = (thickness - lower[0]) / (upper[0] - lower[0]);
        return lower[valueColumn] +
            fraction * (upper[valueColumn] - lower[valueColumn]);
      }
    }
    return _div2Table78.first[valueColumn];
  }

  List<double> _api650Row(double thickness) {
    var row = _api650Table.first;
    for (final candidate in _api650Table) {
      if (thickness >= candidate[0]) row = candidate;
    }
    return row;
  }

  String _joinFailures(List<String> failures) => failures.join('; ');

  String _fixed(double value, int digits) => value.toStringAsFixed(digits);
}
