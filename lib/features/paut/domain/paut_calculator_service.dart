import 'dart:math' as math;

class PautApertureInput {
  const PautApertureInput({
    required this.activeElements,
    required this.pitchMm,
    required this.elementWidthMm,
    required this.totalElements,
    required this.deadElements,
    required this.maxConsecutiveDead,
  });

  final double? activeElements;
  final double? pitchMm;
  final double? elementWidthMm;
  final double? totalElements;
  final double? deadElements;
  final double? maxConsecutiveDead;
}

class PautApertureResult {
  const PautApertureResult({
    required this.apertureMm,
    required this.deadPercent,
    required this.totalElements,
    required this.deadElements,
    required this.maxConsecutiveDead,
    required this.passesPrototypeCheck,
  });

  final double apertureMm;
  final double deadPercent;
  final double totalElements;
  final double deadElements;
  final double maxConsecutiveDead;
  final bool passesPrototypeCheck;

  String get adjacentStatus => maxConsecutiveDead <= 1
      ? 'OK (No Adj.)'
      : 'FAIL (${_formatCount(maxConsecutiveDead)} Adj.)';
}

class PautFocusInput {
  const PautFocusInput({
    required this.apertureMm,
    required this.frequencyMHz,
    required this.componentVelocityMetersPerSecond,
    required this.wedgePathMm,
    required this.wedgeVelocityMetersPerSecond,
    required this.targetFocalPathMm,
  });

  final double? apertureMm;
  final double? frequencyMHz;
  final double? componentVelocityMetersPerSecond;
  final double? wedgePathMm;
  final double? wedgeVelocityMetersPerSecond;
  final double? targetFocalPathMm;
}

class PautFocusResult {
  const PautFocusResult({
    required this.wavelengthMm,
    required this.nearFieldMm,
    required this.wedgeEquivalentMm,
    required this.effectiveNearFieldMm,
    required this.minus6DbFocalWidthMm,
    required this.focusRatio,
    required this.focusValid,
  });

  final double wavelengthMm;
  final double nearFieldMm;
  final double wedgeEquivalentMm;
  final double effectiveNearFieldMm;
  final double minus6DbFocalWidthMm;
  final double focusRatio;
  final bool focusValid;
}

class PautGratingInput {
  const PautGratingInput({
    required this.pitchMm,
    required this.frequencyMHz,
    required this.componentVelocityMetersPerSecond,
    required this.maxSteeredAngleDegrees,
  });

  final double? pitchMm;
  final double? frequencyMHz;
  final double? componentVelocityMetersPerSecond;
  final double? maxSteeredAngleDegrees;
}

class PautGratingResult {
  const PautGratingResult({
    required this.wavelengthMm,
    required this.criticalPitchMm,
    required this.pitchWavelengthRatio,
    required this.sineGratingLobe,
    required this.gratingLobeAngleDegrees,
    required this.status,
    required this.lobeFree,
  });

  final double wavelengthMm;
  final double criticalPitchMm;
  final double pitchWavelengthRatio;
  final double sineGratingLobe;
  final double? gratingLobeAngleDegrees;
  final String status;
  final bool lobeFree;
}

class PautScanInput {
  const PautScanInput({
    required this.wallThicknessMm,
    required this.pulseRepetitionFrequencyHz,
    required this.signalAveraging,
    required this.bevelAngleDegrees,
    required this.indexOffsetMm,
  });

  final double? wallThicknessMm;
  final double? pulseRepetitionFrequencyHz;
  final double? signalAveraging;
  final double? bevelAngleDegrees;
  final double? indexOffsetMm;
}

class PautScanResult {
  const PautScanResult({
    required this.maxEncoderStepMm,
    required this.maxScanSpeedMmPerSecond,
    required this.weldHalfCapMm,
    required this.firstLegAngleDegrees,
    required this.secondLegAngleDegrees,
  });

  final double maxEncoderStepMm;
  final double maxScanSpeedMmPerSecond;
  final double weldHalfCapMm;
  final double firstLegAngleDegrees;
  final double secondLegAngleDegrees;
}

class PautCalculation<T> {
  const PautCalculation._({this.value, this.error});

  const PautCalculation.valid(T value) : this._(value: value);

  const PautCalculation.invalid(String error) : this._(error: error);

  final T? value;
  final String? error;

  bool get isValid => value != null;
}

class PautCalculatorService {
  const PautCalculatorService();

  static const _degreesToRadians = math.pi / 180;
  static const _radiansToDegrees = 180 / math.pi;

  PautCalculation<PautApertureResult> calculateAperture(
    PautApertureInput input,
  ) {
    final activeElements = input.activeElements;
    final pitch = input.pitchMm;
    final elementWidth = input.elementWidthMm;
    final totalElements = input.totalElements;
    final deadElements = input.deadElements;
    final consecutiveDead = input.maxConsecutiveDead;

    if (!_isIntegerAtLeast(activeElements, 2) ||
        !_isPositive(pitch) ||
        !_isPositive(elementWidth) ||
        !_isIntegerAtLeast(totalElements, 4) ||
        !_isIntegerAtLeast(deadElements, 0) ||
        !_isIntegerAtLeast(consecutiveDead, 0)) {
      return const PautCalculation.invalid(
        'Use integer element counts in range, positive pitch and element width, and non-negative dead-element counts.',
      );
    }

    final activeElementCount = activeElements!;
    final pitchValue = pitch!;
    final elementWidthValue = elementWidth!;
    final totalElementCount = totalElements!;
    final deadElementCount = deadElements!;
    final consecutiveDeadCount = consecutiveDead!;
    final deadPercent = (deadElementCount / totalElementCount) * 100;
    final passes =
        deadPercent <= 25 &&
        consecutiveDeadCount <= 1 &&
        deadElementCount <= totalElementCount;

    return PautCalculation.valid(
      PautApertureResult(
        apertureMm: (activeElementCount - 1) * pitchValue + elementWidthValue,
        deadPercent: deadPercent,
        totalElements: totalElementCount,
        deadElements: deadElementCount,
        maxConsecutiveDead: consecutiveDeadCount,
        passesPrototypeCheck: passes,
      ),
    );
  }

  PautCalculation<PautFocusResult> calculateFocus(PautFocusInput input) {
    final aperture = input.apertureMm;
    final frequency = input.frequencyMHz;
    final componentVelocity = input.componentVelocityMetersPerSecond;
    final wedgePath = input.wedgePathMm;
    final wedgeVelocity = input.wedgeVelocityMetersPerSecond;
    final focalPath = input.targetFocalPathMm;

    if (!_isPositive(aperture) ||
        !_isPositive(frequency) ||
        !_isPositive(componentVelocity) ||
        !_isFinite(wedgePath) ||
        wedgePath! < 0 ||
        !_isPositive(wedgeVelocity) ||
        !_isPositive(focalPath)) {
      return const PautCalculation.invalid(
        'Enter positive aperture, frequency, velocities, and focal path; wedge path cannot be negative.',
      );
    }

    final apertureValue = aperture!;
    final frequencyValue = frequency!;
    final componentVelocityValue = componentVelocity!;
    final wedgePathValue = wedgePath;
    final wedgeVelocityValue = wedgeVelocity!;
    final focalPathValue = focalPath!;

    final wavelength = componentVelocityValue / (frequencyValue * 1000);
    final nearField = (apertureValue * apertureValue) / (4 * wavelength);
    final wedgeEquivalent =
        wedgePathValue * (wedgeVelocityValue / componentVelocityValue);
    final effectiveNearField = math
        .max(0.0, nearField - wedgeEquivalent)
        .toDouble();
    final focusRatio = effectiveNearField > 0
        ? focalPathValue / effectiveNearField
        : 99.0;

    return PautCalculation.valid(
      PautFocusResult(
        wavelengthMm: wavelength,
        nearFieldMm: nearField,
        wedgeEquivalentMm: wedgeEquivalent,
        effectiveNearFieldMm: effectiveNearField,
        minus6DbFocalWidthMm:
            (1.02 * focalPathValue * wavelength) / apertureValue,
        focusRatio: focusRatio,
        focusValid: focalPathValue < effectiveNearField,
      ),
    );
  }

  PautCalculation<PautGratingResult> calculateGrating(PautGratingInput input) {
    final pitch = input.pitchMm;
    final frequency = input.frequencyMHz;
    final velocity = input.componentVelocityMetersPerSecond;
    final angle = input.maxSteeredAngleDegrees;

    if (!_isPositive(pitch) ||
        !_isPositive(frequency) ||
        !_isPositive(velocity) ||
        !_isFinite(angle) ||
        angle! < 0 ||
        angle > 85) {
      return const PautCalculation.invalid(
        'Enter positive pitch, frequency, and velocity, with a steering angle from 0° to 85°.',
      );
    }

    final radians = angle * _degreesToRadians;
    final wavelength = velocity! / (frequency! * 1000);
    final criticalPitch = wavelength / (1 + math.sin(radians));
    final sineGratingLobe = math.sin(radians) - (wavelength / pitch!);
    final hasLobeAngle = sineGratingLobe.abs() < 1;
    final lobeFree = !hasLobeAngle;
    final status = lobeFree
        ? 'Lobe-Free'
        : pitch > criticalPitch
        ? 'Exceeds p_max'
        : 'Grating Lobe';

    return PautCalculation.valid(
      PautGratingResult(
        wavelengthMm: wavelength,
        criticalPitchMm: criticalPitch,
        pitchWavelengthRatio: pitch / wavelength,
        sineGratingLobe: sineGratingLobe,
        gratingLobeAngleDegrees: hasLobeAngle
            ? math.asin(sineGratingLobe) * _radiansToDegrees
            : null,
        status: status,
        lobeFree: lobeFree,
      ),
    );
  }

  PautCalculation<PautScanResult> calculateScan(PautScanInput input) {
    final thickness = input.wallThicknessMm;
    final prf = input.pulseRepetitionFrequencyHz;
    final averaging = input.signalAveraging;
    final bevel = input.bevelAngleDegrees;
    final offset = input.indexOffsetMm;

    if (!_isPositive(thickness) ||
        !_isPositive(prf) ||
        !_isIntegerInRange(averaging, 1, 16) ||
        !_isFinite(bevel) ||
        bevel! < 0 ||
        bevel > 60 ||
        !_isFinite(offset) ||
        offset! < 0) {
      return const PautCalculation.invalid(
        'Enter positive wall thickness and PRF, averaging from 1–16, bevel from 0°–60°, and a non-negative offset.',
      );
    }

    final maxStep = thickness! <= 75 ? 1.0 : 2.0;
    final radians = bevel * _degreesToRadians;
    final halfCap = 2 + thickness * math.tan(radians);
    final firstLegAngle =
        math.atan((offset + 2) / thickness) * _radiansToDegrees;
    final secondLegAngle =
        math.atan((offset + halfCap) / (2 * thickness)) * _radiansToDegrees;

    return PautCalculation.valid(
      PautScanResult(
        maxEncoderStepMm: maxStep,
        maxScanSpeedMmPerSecond: (prf! * maxStep) / averaging!,
        weldHalfCapMm: halfCap,
        firstLegAngleDegrees: firstLegAngle,
        secondLegAngleDegrees: secondLegAngle,
      ),
    );
  }

  bool _isFinite(double? value) => value != null && value.isFinite;

  bool _isPositive(double? value) =>
      value != null && value.isFinite && value > 0;

  bool _isIntegerAtLeast(double? value, int minimum) =>
      value != null &&
      value.isFinite &&
      value >= minimum &&
      value == value.roundToDouble();

  bool _isIntegerInRange(double? value, int minimum, int maximum) =>
      _isIntegerAtLeast(value, minimum) && value != null && value <= maximum;
}

String _formatCount(double value) =>
    value == value.roundToDouble() ? value.toStringAsFixed(0) : '$value';
