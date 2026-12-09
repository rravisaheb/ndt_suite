import 'dart:math' as math;

class UtRefractionInput {
  const UtRefractionInput({
    required this.wedgeVelocity,
    required this.incidentAngleDegrees,
    required this.longitudinalVelocity,
    required this.shearVelocity,
  });

  final double? wedgeVelocity;
  final double? incidentAngleDegrees;
  final double? longitudinalVelocity;
  final double? shearVelocity;
}

class UtRefractionResult {
  const UtRefractionResult({
    required this.refractedAngleDegrees,
    required this.totalInternalReflection,
    required this.firstCriticalAngleDegrees,
    required this.secondCriticalAngleDegrees,
  });

  final double? refractedAngleDegrees;
  final bool totalInternalReflection;
  final double? firstCriticalAngleDegrees;
  final double? secondCriticalAngleDegrees;
}

class UtBeamInput {
  const UtBeamInput({
    required this.frequencyMHz,
    required this.velocityMetersPerSecond,
    required this.elementDiameterMm,
    required this.soundPathMm,
  });

  final double? frequencyMHz;
  final double? velocityMetersPerSecond;
  final double? elementDiameterMm;
  final double? soundPathMm;
}

class UtBeamResult {
  const UtBeamResult({
    required this.wavelengthMm,
    required this.nearFieldMm,
    required this.minus6DbSpreadDegrees,
    required this.minus20DbSpreadDegrees,
    required this.minus6DbBeamDiameterMm,
  });

  final double wavelengthMm;
  final double nearFieldMm;
  final double minus6DbSpreadDegrees;
  final double minus20DbSpreadDegrees;
  final double minus6DbBeamDiameterMm;
}

class UtSkipInput {
  const UtSkipInput({
    required this.wallThicknessMm,
    required this.pipeOutsideDiameterMm,
    required this.refractedAngleDegrees,
    required this.soundPathMm,
  });

  final double? wallThicknessMm;
  final double? pipeOutsideDiameterMm;
  final double? refractedAngleDegrees;
  final double? soundPathMm;
}

class UtSkipResult {
  const UtSkipResult({
    required this.halfSkipMm,
    required this.fullSkipMm,
    required this.vPathMm,
    required this.surfaceDistanceMm,
    required this.legNumber,
    required this.trueDepthMm,
    required this.curvedPipeCorrectionUsed,
  });

  final double halfSkipMm;
  final double fullSkipMm;
  final double vPathMm;
  final double surfaceDistanceMm;
  final int legNumber;
  final double trueDepthMm;
  final bool curvedPipeCorrectionUsed;
}

class UtGainInput {
  const UtGainInput({
    required this.initialFshPercent,
    required this.gainChangeDb,
    required this.distance1Mm,
    required this.distance2Mm,
    required this.attenuationDbPerMm,
  });

  final double? initialFshPercent;
  final double? gainChangeDb;
  final double? distance1Mm;
  final double? distance2Mm;
  final double? attenuationDbPerMm;
}

class UtGainResult {
  const UtGainResult({
    required this.amplitudeRatio,
    required this.newFshPercent,
    required this.distanceAttenuationDb,
    required this.saturation,
  });

  final double amplitudeRatio;
  final double newFshPercent;
  final double? distanceAttenuationDb;
  final bool saturation;
}

class UtCalculation<T> {
  const UtCalculation._({this.value, this.error});

  const UtCalculation.valid(T value) : this._(value: value);

  const UtCalculation.invalid(String error) : this._(error: error);

  final T? value;
  final String? error;

  bool get isValid => value != null;
}

class UtCalculatorService {
  const UtCalculatorService();

  static const _degreesToRadians = math.pi / 180;
  static const _radiansToDegrees = 180 / math.pi;

  UtCalculation<UtRefractionResult> calculateRefraction(
    UtRefractionInput input,
  ) {
    final v1 = input.wedgeVelocity;
    final theta1 = input.incidentAngleDegrees;
    final v2l = input.longitudinalVelocity;
    final v2s = input.shearVelocity;

    if (!_isPositive(v1) ||
        !_isFinite(theta1) ||
        !_isPositive(v2l) ||
        !_isPositive(v2s)) {
      return const UtCalculation.invalid(
        'Enter finite positive velocities and a finite incident angle.',
      );
    }

    final sinTheta2 = (v2s! / v1!) * math.sin(theta1! * _degreesToRadians);
    final totalInternalReflection = sinTheta2 >= 1;
    final refractedAngle = totalInternalReflection
        ? null
        : math.asin(math.max(-1, sinTheta2)) * _radiansToDegrees;

    return UtCalculation.valid(
      UtRefractionResult(
        refractedAngleDegrees: refractedAngle,
        totalInternalReflection: totalInternalReflection,
        firstCriticalAngleDegrees: v2l! > v1
            ? math.asin(v1 / v2l) * _radiansToDegrees
            : null,
        secondCriticalAngleDegrees: v2s > v1
            ? math.asin(v1 / v2s) * _radiansToDegrees
            : null,
      ),
    );
  }

  UtCalculation<UtBeamResult> calculateBeam(UtBeamInput input) {
    final frequency = input.frequencyMHz;
    final velocity = input.velocityMetersPerSecond;
    final diameter = input.elementDiameterMm;
    final soundPath = input.soundPathMm;

    if (!_isPositive(frequency) ||
        !_isPositive(velocity) ||
        !_isPositive(diameter) ||
        !_isFinite(soundPath) ||
        soundPath! < 0) {
      return const UtCalculation.invalid(
        'Frequency, velocity, and element diameter must be positive; sound path cannot be negative.',
      );
    }

    final wavelength = velocity! / (frequency! * 1000);
    final nearField = (diameter! * diameter) / (4 * wavelength);
    final gamma6 = math.asin(math.min(1, (0.51 * wavelength) / diameter));
    final gamma20 = math.asin(math.min(1, (1.22 * wavelength) / diameter));
    final beamDiameter = 2 * soundPath * math.tan(gamma6);

    return UtCalculation.valid(
      UtBeamResult(
        wavelengthMm: wavelength,
        nearFieldMm: nearField,
        minus6DbSpreadDegrees: gamma6 * _radiansToDegrees,
        minus20DbSpreadDegrees: gamma20 * _radiansToDegrees,
        minus6DbBeamDiameterMm: beamDiameter,
      ),
    );
  }

  UtCalculation<UtSkipResult> calculateSkip(UtSkipInput input) {
    final thickness = input.wallThicknessMm;
    final outsideDiameter = input.pipeOutsideDiameterMm;
    final angle = input.refractedAngleDegrees;
    final soundPath = input.soundPathMm;

    if (!_isPositive(thickness) ||
        !_isFinite(outsideDiameter) ||
        outsideDiameter! < 0 ||
        !_isFinite(angle) ||
        angle! <= 0 ||
        angle >= 90 ||
        !_isPositive(soundPath)) {
      return const UtCalculation.invalid(
        'Enter positive wall thickness and sound path, a non-negative pipe OD, and an angle between 0° and 90°.',
      );
    }

    final radians = angle * _degreesToRadians;
    final halfSkip = thickness! * math.tan(radians);
    final fullSkip = 2 * halfSkip;
    final legPath = thickness / math.cos(radians);
    final vPath = 2 * legPath;
    final legNumber = (soundPath! / legPath).floor() + 1;
    var trueDepth = 0.0;
    var surfaceDistance = soundPath * math.sin(radians);
    final usesCurvedCorrection = outsideDiameter > 2 * thickness;

    if (usesCurvedCorrection) {
      final radius = outsideDiameter / 2;
      final innerRadius = radius - thickness;
      final discriminant =
          math.pow(radius * math.cos(radians), 2) -
          (radius * radius - innerRadius * innerRadius);
      final firstPath = discriminant >= 0
          ? radius * math.cos(radians) - math.sqrt(discriminant)
          : legPath;

      if (firstPath <= 0 || !firstPath.isFinite) {
        return const UtCalculation.invalid(
          'Pipe geometry does not produce a valid curved-wall ray path.',
        );
      }

      final legIndex = (soundPath / firstPath).floor();
      final remainingPath = soundPath - legIndex * firstPath;
      if (legIndex.isEven) {
        final currentRadius = math.sqrt(
          radius * radius +
              remainingPath * remainingPath -
              2 * radius * remainingPath * math.cos(radians),
        );
        trueDepth = radius - currentRadius;
      } else {
        final innerAngle = math.asin(
          math.min(1, (radius * math.sin(radians)) / innerRadius),
        );
        final currentRadius = math.sqrt(
          innerRadius * innerRadius +
              remainingPath * remainingPath +
              2 * innerRadius * remainingPath * math.cos(innerAngle),
        );
        trueDepth = radius - currentRadius;
      }
      surfaceDistance = radius * ((soundPath * math.sin(radians)) / radius);
    } else {
      final flatDepth = soundPath * math.cos(radians);
      final cycle = (flatDepth / thickness).floor();
      final remainder = flatDepth % thickness;
      trueDepth = cycle.isEven ? remainder : thickness - remainder;
    }

    return UtCalculation.valid(
      UtSkipResult(
        halfSkipMm: halfSkip,
        fullSkipMm: fullSkip,
        vPathMm: vPath,
        surfaceDistanceMm: surfaceDistance,
        legNumber: legNumber,
        trueDepthMm: math.max(0, trueDepth),
        curvedPipeCorrectionUsed: usesCurvedCorrection,
      ),
    );
  }

  UtCalculation<UtGainResult> calculateGain(UtGainInput input) {
    final initialFsh = input.initialFshPercent;
    final gainChange = input.gainChangeDb;
    final distance1 = input.distance1Mm;
    final distance2 = input.distance2Mm;
    final attenuation = input.attenuationDbPerMm;

    if (!_isFinite(initialFsh) ||
        initialFsh! < 1 ||
        initialFsh > 100 ||
        !_isFinite(gainChange) ||
        !_isFinite(attenuation) ||
        attenuation! < 0) {
      return const UtCalculation.invalid(
        'Enter an initial FSH from 1–100%, a finite gain change, and non-negative attenuation.',
      );
    }

    final amplitudeRatio = math.pow(10, gainChange! / 20).toDouble();
    final newFsh = initialFsh * amplitudeRatio;
    final hasPositiveDistances =
        _isPositive(distance1) && _isPositive(distance2);
    final distanceAttenuation = hasPositiveDistances
        ? 20 * math.log(distance2! / distance1!) / math.ln10 +
              attenuation * (distance2 - distance1)
        : null;

    return UtCalculation.valid(
      UtGainResult(
        amplitudeRatio: amplitudeRatio,
        newFshPercent: newFsh,
        distanceAttenuationDb: distanceAttenuation,
        saturation: newFsh > 100,
      ),
    );
  }

  bool _isFinite(double? value) => value != null && value.isFinite;

  bool _isPositive(double? value) =>
      value != null && value.isFinite && value > 0;
}
