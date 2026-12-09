import 'dart:math' as math;

class TofdPcsInput {
  const TofdPcsInput({
    required this.thicknessMm,
    required this.probeAngleDegrees,
    required this.focusFraction,
  });

  final double? thicknessMm;
  final double? probeAngleDegrees;
  final double? focusFraction;
}

class TofdPcsResult {
  const TofdPcsResult({
    required this.optimalPcsMm,
    required this.halfPcsMm,
    required this.focusDepthMm,
  });

  final double optimalPcsMm;
  final double halfPcsMm;
  final double focusDepthMm;
}

class TofdSizingInput {
  const TofdSizingInput({
    required this.pcsMm,
    required this.velocityMetersPerSecond,
    required this.thicknessMm,
    required this.twoWayWedgeDelayUs,
    required this.upperTipTimeUs,
    required this.lowerTipTimeUs,
  });

  final double? pcsMm;
  final double? velocityMetersPerSecond;
  final double? thicknessMm;
  final double? twoWayWedgeDelayUs;
  final double? upperTipTimeUs;
  final double? lowerTipTimeUs;
}

class TofdSizingResult {
  const TofdSizingResult({
    required this.expectedLateralWaveUs,
    required this.expectedBackwallUs,
    required this.upperTipDepthMm,
    required this.lowerTipDepthMm,
    required this.flawHeightMm,
  });

  final double expectedLateralWaveUs;
  final double expectedBackwallUs;
  final double upperTipDepthMm;
  final double lowerTipDepthMm;
  final double flawHeightMm;
}

class TofdDeadZoneInput {
  const TofdDeadZoneInput({
    required this.pcsMm,
    required this.velocityMetersPerSecond,
    required this.thicknessMm,
    required this.frequencyMHz,
    required this.ringCycles,
  });

  final double? pcsMm;
  final double? velocityMetersPerSecond;
  final double? thicknessMm;
  final double? frequencyMHz;
  final double? ringCycles;
}

class TofdDeadZoneResult {
  const TofdDeadZoneResult({
    required this.pulseDurationUs,
    required this.odDeadZoneMm,
    required this.idDeadZoneMm,
  });

  final double pulseDurationUs;
  final double odDeadZoneMm;
  final double idDeadZoneMm;
}

class TofdCalculation<T> {
  const TofdCalculation._({this.value, this.error});

  const TofdCalculation.valid(T value) : this._(value: value);

  const TofdCalculation.invalid(String error) : this._(error: error);

  final T? value;
  final String? error;

  bool get isValid => value != null;
}

class TofdCalculatorService {
  const TofdCalculatorService();

  static const _degreesToRadians = math.pi / 180;

  TofdCalculation<TofdPcsResult> calculatePcs(TofdPcsInput input) {
    final thickness = input.thicknessMm;
    final angle = input.probeAngleDegrees;
    final focusFraction = input.focusFraction;

    if (!_isAtLeast(thickness, 1) ||
        !_isInRange(angle, 30, 80) ||
        !_isInRange(focusFraction, 0.1, 1)) {
      return const TofdCalculation.invalid(
        'Enter thickness ≥1 mm, probe angle from 30°–80°, and focus fraction from 0.1–1.0.',
      );
    }

    final focusDepth = focusFraction! * thickness!;
    final optimalPcs = 2 * focusDepth * math.tan(angle! * _degreesToRadians);
    if (!focusDepth.isFinite || !optimalPcs.isFinite) {
      return const TofdCalculation.invalid(
        'Calculated PCS is outside the supported numeric range; check the inputs.',
      );
    }

    return TofdCalculation.valid(
      TofdPcsResult(
        optimalPcsMm: optimalPcs,
        halfPcsMm: optimalPcs / 2,
        focusDepthMm: focusDepth,
      ),
    );
  }

  TofdCalculation<TofdSizingResult> calculateSizing(TofdSizingInput input) {
    final pcs = input.pcsMm;
    final velocity = input.velocityMetersPerSecond;
    final thickness = input.thicknessMm;
    final wedgeDelay = input.twoWayWedgeDelayUs;
    final upperTime = input.upperTipTimeUs;
    final lowerTime = input.lowerTipTimeUs;

    if (!_isAtLeast(pcs, 1) ||
        !_isAtLeast(velocity, 1000) ||
        !_isAtLeast(thickness, 1) ||
        !_isFinite(wedgeDelay) ||
        wedgeDelay! < 0 ||
        !_isFinite(upperTime) ||
        upperTime! < 0 ||
        !_isFinite(lowerTime) ||
        lowerTime! < 0) {
      return const TofdCalculation.invalid(
        'Enter PCS and thickness ≥1 mm, velocity ≥1000 m/s, and non-negative wedge delay and tip times.',
      );
    }

    final halfPcs = pcs! / 2;
    final velocityMmPerUs = velocity! / 1000;
    final lateralWaveTime = wedgeDelay + pcs / velocityMmPerUs;
    final backwallTime =
        wedgeDelay +
        (2 * math.sqrt(halfPcs * halfPcs + thickness! * thickness)) /
            velocityMmPerUs;
    final upperDepth = _tipDepth(
      upperTime,
      wedgeDelay,
      velocityMmPerUs,
      halfPcs,
    );
    final lowerDepth = _tipDepth(
      lowerTime,
      wedgeDelay,
      velocityMmPerUs,
      halfPcs,
    );
    if (!lateralWaveTime.isFinite ||
        !backwallTime.isFinite ||
        !upperDepth.isFinite ||
        !lowerDepth.isFinite) {
      return const TofdCalculation.invalid(
        'Calculated transit paths exceed the supported numeric range; check the inputs.',
      );
    }

    return TofdCalculation.valid(
      TofdSizingResult(
        expectedLateralWaveUs: lateralWaveTime,
        expectedBackwallUs: backwallTime,
        upperTipDepthMm: upperDepth,
        lowerTipDepthMm: lowerDepth,
        flawHeightMm: math.max(0.0, lowerDepth - upperDepth).toDouble(),
      ),
    );
  }

  TofdCalculation<TofdDeadZoneResult> calculateDeadZones(
    TofdDeadZoneInput input,
  ) {
    final pcs = input.pcsMm;
    final velocity = input.velocityMetersPerSecond;
    final thickness = input.thicknessMm;
    final frequency = input.frequencyMHz;
    final ringCycles = input.ringCycles;

    if (!_isAtLeast(pcs, 1) ||
        !_isAtLeast(velocity, 1000) ||
        !_isAtLeast(thickness, 1) ||
        !_isAtLeast(frequency, 1) ||
        !_isInRange(ringCycles, 0.5, 5)) {
      return const TofdCalculation.invalid(
        'Enter PCS and thickness ≥1 mm, velocity and frequency ≥1000 m/s and 1 MHz, and ring cycles from 0.5–5.',
      );
    }

    final halfPcs = pcs! / 2;
    final velocityMmPerUs = velocity! / 1000;
    final pulseDuration = ringCycles! / frequency!;
    final odHalfPath = halfPcs + (velocityMmPerUs * pulseDuration) / 2;
    final odDeadZone = odHalfPath > halfPcs
        ? math.sqrt(odHalfPath * odHalfPath - halfPcs * halfPcs)
        : 0.0;

    final backwallHalfPath = math.sqrt(
      halfPcs * halfPcs + thickness! * thickness,
    );
    final idHalfPath = math.max(
      halfPcs,
      backwallHalfPath - (velocityMmPerUs * pulseDuration) / 2,
    );
    if (!pulseDuration.isFinite ||
        !odHalfPath.isFinite ||
        !odDeadZone.isFinite ||
        !backwallHalfPath.isFinite ||
        !idHalfPath.isFinite) {
      return const TofdCalculation.invalid(
        'Calculated dead zones exceed the supported numeric range; check the inputs.',
      );
    }
    final idDeadZone = math
        .max(
          0.0,
          thickness - math.sqrt(idHalfPath * idHalfPath - halfPcs * halfPcs),
        )
        .toDouble();

    return TofdCalculation.valid(
      TofdDeadZoneResult(
        pulseDurationUs: pulseDuration,
        odDeadZoneMm: odDeadZone,
        idDeadZoneMm: idDeadZone,
      ),
    );
  }

  double _tipDepth(
    double measuredTimeUs,
    double wedgeDelayUs,
    double velocityMmPerUs,
    double halfPcsMm,
  ) {
    final path =
        (velocityMmPerUs * math.max(0.0, measuredTimeUs - wedgeDelayUs)) / 2;
    return path > halfPcsMm
        ? math.sqrt(path * path - halfPcsMm * halfPcsMm)
        : 0;
  }

  bool _isFinite(double? value) => value != null && value.isFinite;

  bool _isAtLeast(double? value, double minimum) =>
      _isFinite(value) && value! >= minimum;

  bool _isInRange(double? value, double minimum, double maximum) =>
      _isFinite(value) && value! >= minimum && value <= maximum;
}
