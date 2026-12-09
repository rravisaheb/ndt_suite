import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ndt_suite/shared/presentation/mobile_workflow_frame.dart';
import 'package:ndt_suite/features/ut/domain/ut_calculator_service.dart';

const _utInk = Color(0xFF0F172A);
const _utMuted = Color(0xFF475569);

class UtCalculatorScreen extends StatefulWidget {
  const UtCalculatorScreen({super.key});

  @override
  State<UtCalculatorScreen> createState() => _UtCalculatorScreenState();
}

class _UtCalculatorScreenState extends State<UtCalculatorScreen> {
  final _service = const UtCalculatorService();
  final _refractionFields = [
    TextEditingController(text: '2337'),
    TextEditingController(text: '38.7'),
    TextEditingController(text: '5920'),
    TextEditingController(text: '3240'),
  ];
  final _beamFields = [
    TextEditingController(text: '4.0'),
    TextEditingController(text: '3240'),
    TextEditingController(text: '10.0'),
    TextEditingController(text: '50.0'),
  ];
  final _skipFields = [
    TextEditingController(text: '20.0'),
    TextEditingController(text: '273.1'),
    TextEditingController(text: '60.0'),
    TextEditingController(text: '32.0'),
  ];
  final _gainFields = [
    TextEditingController(text: '80'),
    TextEditingController(text: '-6.0'),
    TextEditingController(text: '25'),
    TextEditingController(text: '75'),
    TextEditingController(text: '0.02'),
  ];

  late UtCalculation<UtRefractionResult> _refraction;
  late UtCalculation<UtBeamResult> _beam;
  late UtCalculation<UtSkipResult> _skip;
  late UtCalculation<UtGainResult> _gain;
  int _mobileStep = 0;

  @override
  void initState() {
    super.initState();
    _recalculate();
  }

  @override
  void dispose() {
    for (final controller in [
      ..._refractionFields,
      ..._beamFields,
      ..._skipFields,
      ..._gainFields,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  double? _value(List<TextEditingController> fields, int index) =>
      double.tryParse(fields[index].text);

  void _recalculate() {
    _refraction = _service.calculateRefraction(
      UtRefractionInput(
        wedgeVelocity: _value(_refractionFields, 0),
        incidentAngleDegrees: _value(_refractionFields, 1),
        longitudinalVelocity: _value(_refractionFields, 2),
        shearVelocity: _value(_refractionFields, 3),
      ),
    );
    _beam = _service.calculateBeam(
      UtBeamInput(
        frequencyMHz: _value(_beamFields, 0),
        velocityMetersPerSecond: _value(_beamFields, 1),
        elementDiameterMm: _value(_beamFields, 2),
        soundPathMm: _value(_beamFields, 3),
      ),
    );
    _skip = _service.calculateSkip(
      UtSkipInput(
        wallThicknessMm: _value(_skipFields, 0),
        pipeOutsideDiameterMm: _value(_skipFields, 1),
        refractedAngleDegrees: _value(_skipFields, 2),
        soundPathMm: _value(_skipFields, 3),
      ),
    );
    _gain = _service.calculateGain(
      UtGainInput(
        initialFshPercent: _value(_gainFields, 0),
        gainChangeDb: _value(_gainFields, 1),
        distance1Mm: _value(_gainFields, 2),
        distance2Mm: _value(_gainFields, 3),
        attenuationDbPerMm: _value(_gainFields, 4),
      ),
    );
  }

  void _onInputChanged() => setState(_recalculate);

  void _applyPreset(double wedge, double longitudinal, double shear) {
    setState(() {
      _refractionFields[0].text = wedge.toStringAsFixed(0);
      _refractionFields[2].text = longitudinal.toStringAsFixed(0);
      _refractionFields[3].text = shear.toStringAsFixed(0);
      _beamFields[1].text = shear.toStringAsFixed(0);
      _recalculate();
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => constraints.maxWidth < 700
          ? _buildMobileLayout()
          : _buildDesktopLayout(),
    );
  }

  Widget _buildDesktopLayout() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'UT Calculators',
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(color: _utInk, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              const Text(
                'Edit the setup values to update each calculator result.',
                style: TextStyle(color: _utMuted),
              ),
              const SizedBox(height: 18),
              _buildPresets(),
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth >= 920 ? 2 : 1;
                  final gap = 16.0;
                  final cardWidth =
                      (constraints.maxWidth - gap * (columns - 1)) / columns;
                  return Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: [
                      SizedBox(width: cardWidth, child: _buildRefractionCard()),
                      SizedBox(width: cardWidth, child: _buildBeamCard()),
                      SizedBox(width: cardWidth, child: _buildSkipCard()),
                      SizedBox(width: cardWidth, child: _buildGainCard()),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMobileLayout() {
    final sections = [
      _buildRefractionCard(),
      _buildBeamCard(),
      _buildSkipCard(),
      _buildGainCard(),
    ];
    return MobileWorkflowFrame(
      title: 'UT Calculators',
      subtitle: 'Select a calculator, then edit its inputs.',
      steps: const ['Refraction', 'Beam', 'Skip path', 'Gain'],
      selectedStep: _mobileStep,
      onStepSelected: (index) => setState(() => _mobileStep = index),
      content: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_mobileStep == 0) ...[
              _buildPresets(),
              const SizedBox(height: 12),
            ],
            sections[_mobileStep],
          ],
        ),
      ),
    );
  }

  Widget _buildPresets() {
    return _UtCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Acoustic velocity presets',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(color: _utInk, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          const Text(
            'Presets update wedge, material, and active beam velocities.',
            style: TextStyle(color: _utMuted),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton(
                onPressed: () => _applyPreset(2337, 5920, 3240),
                child: const Text('Rexolite → Carbon steel'),
              ),
              OutlinedButton(
                onPressed: () => _applyPreset(2730, 5920, 3240),
                child: const Text('Acrylic → Carbon steel'),
              ),
              OutlinedButton(
                onPressed: () => _applyPreset(2337, 5790, 3100),
                child: const Text('Rexolite → SS / Inconel'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRefractionCard() {
    final result = _refraction.value;
    return _UtCalculatorCard(
      title: "1. Snell's Law & Critical Angles",
      subtitle: 'sin(θ₁) / V₁ = sin(θ₂) / V₂',
      badge: 'Refraction',
      fields: [
        _field('Wedge velocity V₁', 'm/s', _refractionFields[0]),
        _field('Incident angle θ₁', 'deg', _refractionFields[1]),
        _field('Longitudinal velocity V₂L', 'm/s', _refractionFields[2]),
        _field('Shear / active velocity V₂S', 'm/s', _refractionFields[3]),
      ],
      error: _refraction.error,
      results: result == null
          ? const []
          : [
              _result(
                'Refracted θ₂',
                result.totalInternalReflection
                    ? 'TIR (>90°)'
                    : '${_fixed(result.refractedAngleDegrees!, 2)}°',
              ),
              _result(
                '1st critical angle',
                _degreesOrNa(result.firstCriticalAngleDegrees),
              ),
              _result(
                '2nd critical angle',
                _degreesOrNa(result.secondCriticalAngleDegrees),
              ),
            ],
      warning: result?.totalInternalReflection == true
          ? 'Total internal reflection: incident angle exceeds the prototype critical-angle condition.'
          : null,
    );
  }

  Widget _buildBeamCard() {
    final result = _beam.value;
    return _UtCalculatorCard(
      title: '2. Wavelength, Near-Field & Beam Spread',
      subtitle: 'λ = V/f · N = D²/(4λ) · sin(γ) = kλ/D',
      badge: 'Sound field',
      fields: [
        _field('Frequency f', 'MHz', _beamFields[0]),
        _field('Velocity V', 'm/s', _beamFields[1]),
        _field('Element diameter D', 'mm', _beamFields[2]),
        _field('Sound path Z', 'mm', _beamFields[3]),
      ],
      error: _beam.error,
      results: result == null
          ? const []
          : [
              _result('Wavelength λ', '${_fixed(result.wavelengthMm, 3)} mm'),
              _result('Near-field N', '${_fixed(result.nearFieldMm, 1)} mm'),
              _result(
                '-6 dB / -20 dB spread',
                '${_fixed(result.minus6DbSpreadDegrees, 1)}° / ${_fixed(result.minus20DbSpreadDegrees, 1)}°',
              ),
              _result(
                '-6 dB diameter at Z',
                '${_fixed(result.minus6DbBeamDiameterMm, 1)} mm',
              ),
            ],
    );
  }

  Widget _buildSkipCard() {
    final result = _skip.value;
    return _UtCalculatorCard(
      title: '3. Skip, V-Path & Curved Pipe Depth',
      subtitle: 'Flat-plate path or curved-pipe OD correction',
      badge: 'Trigonometry',
      fields: [
        _field('Wall thickness t', 'mm', _skipFields[0]),
        _field('Pipe OD (0 = flat)', 'mm', _skipFields[1]),
        _field('Refracted angle θ', 'deg', _skipFields[2]),
        _field('Sound path SP', 'mm', _skipFields[3]),
      ],
      error: _skip.error,
      results: result == null
          ? const []
          : [
              _result(
                'Half / full skip',
                '${_fixed(result.halfSkipMm, 1)} / ${_fixed(result.fullSkipMm, 1)} mm',
              ),
              _result(
                'V-path (one full skip)',
                '${_fixed(result.vPathMm, 1)} mm',
              ),
              _result(
                'Surface distance / leg',
                '${_fixed(result.surfaceDistanceMm, 1)} mm (L${result.legNumber})',
              ),
              _result('True depth', '${_fixed(result.trueDepthMm, 2)} mm'),
            ],
      warning: result?.curvedPipeCorrectionUsed == true
          ? 'Curved-pipe correction applied using entered OD.'
          : null,
    );
  }

  Widget _buildGainCard() {
    final result = _gain.value;
    return _UtCalculatorCard(
      title: '4. dB Gain, %FSH & Attenuation',
      subtitle: 'ΔdB = 20·log₁₀(A₂/A₁) · distance + attenuation',
      badge: 'Amplitude',
      fields: [
        _field('Initial screen height', '% FSH', _gainFields[0]),
        _field('Gain change ΔdB', 'dB', _gainFields[1]),
        _field('Distance d₁', 'mm', _gainFields[2]),
        _field('Distance d₂', 'mm', _gainFields[3]),
        _field('Attenuation α', 'dB/mm', _gainFields[4]),
      ],
      error: _gain.error,
      results: result == null
          ? const []
          : [
              _result(
                'Amplitude ratio',
                '${_fixed(result.amplitudeRatio, 3)}×',
              ),
              _result(
                'New %FSH',
                '${_fixed(result.newFshPercent, 1)}%${result.saturation ? ' (SAT)' : ' FSH'}',
              ),
              _result(
                'Distance + attenuation ΔdB',
                result.distanceAttenuationDb == null
                    ? 'Enter positive distances'
                    : '${result.distanceAttenuationDb! >= 0 ? '+' : ''}${_fixed(result.distanceAttenuationDb!, 2)} dB',
              ),
            ],
    );
  }

  Widget _field(String label, String unit, TextEditingController controller) {
    return _UtNumberField(
      label: label,
      unit: unit,
      controller: controller,
      onChanged: _onInputChanged,
    );
  }

  _UtResult _result(String label, String value) =>
      _UtResult(label: label, value: value);

  String _degreesOrNa(double? value) =>
      value == null ? 'N/A' : '${_fixed(value, 2)}°';

  String _fixed(double value, int places) => value.toStringAsFixed(places);
}

class _UtCalculatorCard extends StatelessWidget {
  const _UtCalculatorCard({
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.fields,
    required this.results,
    this.error,
    this.warning,
  });

  final String title;
  final String subtitle;
  final String badge;
  final List<Widget> fields;
  final List<_UtResult> results;
  final String? error;
  final String? warning;

  @override
  Widget build(BuildContext context) {
    return _UtCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: _utInk,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(color: _utMuted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _UtBadge(label: badge),
            ],
          ),
          const Divider(height: 22),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 520 ? 2 : 1;
              final gap = 10.0;
              final fieldWidth =
                  (constraints.maxWidth - gap * (columns - 1)) / columns;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final field in fields)
                    SizedBox(width: fieldWidth, child: field),
                ],
              );
            },
          ),
          if (error != null) ...[
            const SizedBox(height: 12),
            _UtMessage(
              message: error!,
              color: const Color(0xFF991B1B),
              background: const Color(0xFFFEF2F2),
              icon: Icons.error_outline,
            ),
          ],
          if (warning != null) ...[
            const SizedBox(height: 12),
            _UtMessage(
              message: warning!,
              color: const Color(0xFF92400E),
              background: const Color(0xFFFFFBEB),
              icon: Icons.warning_amber_rounded,
            ),
          ],
          if (results.isNotEmpty) ...[
            const Divider(height: 24),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 600 ? 4 : 2;
                final gap = 8.0;
                final width =
                    (constraints.maxWidth - gap * (columns - 1)) / columns;
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    for (final result in results)
                      SizedBox(
                        width: width,
                        child: _UtMetric(
                          label: result.label,
                          value: result.value,
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _UtResult {
  const _UtResult({required this.label, required this.value});

  final String label;
  final String value;
}

class _UtNumberField extends StatelessWidget {
  const _UtNumberField({
    required this.label,
    required this.unit,
    required this.controller,
    required this.onChanged,
  });

  final String label;
  final String unit;
  final TextEditingController controller;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(
        decimal: true,
        signed: true,
      ),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.\-]'))],
      onChanged: (_) => onChanged(),
      decoration: InputDecoration(
        labelText: label,
        suffixText: unit,
        isDense: true,
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
        ),
      ),
    );
  }
}

class _UtMetric extends StatelessWidget {
  const _UtMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 68),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: _utMuted, fontSize: 11)),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: _utInk,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _UtBadge extends StatelessWidget {
  const _UtBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Color(0xFF1D4ED8),
          fontSize: 10,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _UtMessage extends StatelessWidget {
  const _UtMessage({
    required this.message,
    required this.color,
    required this.background,
    required this.icon,
  });

  final String message;
  final Color color;
  final Color background;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: color, fontSize: 12, height: 1.35),
            ),
          ),
        ],
      ),
    );
  }
}

class _UtCard extends StatelessWidget {
  const _UtCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      child: Padding(padding: const EdgeInsets.all(18), child: child),
    );
  }
}
