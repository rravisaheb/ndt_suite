import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ndt_suite/features/paut/domain/paut_calculator_service.dart';
import 'package:ndt_suite/shared/presentation/mobile_workflow_frame.dart';

const _pautInk = Color(0xFF0F172A);
const _pautMuted = Color(0xFF475569);

class PautCalculatorScreen extends StatefulWidget {
  const PautCalculatorScreen({super.key});

  @override
  State<PautCalculatorScreen> createState() => _PautCalculatorScreenState();
}

class _PautCalculatorScreenState extends State<PautCalculatorScreen> {
  final _service = const PautCalculatorService();
  final _apertureFields = [
    TextEditingController(text: '16'),
    TextEditingController(text: '0.60'),
    TextEditingController(text: '0.50'),
    TextEditingController(text: '64'),
    TextEditingController(text: '2'),
    TextEditingController(text: '1'),
  ];
  final _focusFields = [
    TextEditingController(text: '9.5'),
    TextEditingController(text: '5.0'),
    TextEditingController(text: '3240'),
    TextEditingController(text: '14.0'),
    TextEditingController(text: '2337'),
    TextEditingController(text: '22.0'),
  ];
  final _gratingFields = [
    TextEditingController(text: '0.60'),
    TextEditingController(text: '5.0'),
    TextEditingController(text: '3240'),
    TextEditingController(text: '65.0'),
  ];
  final _scanFields = [
    TextEditingController(text: '25.4'),
    TextEditingController(text: '150'),
    TextEditingController(text: '1'),
    TextEditingController(text: '30'),
    TextEditingController(text: '12.0'),
  ];

  late PautCalculation<PautApertureResult> _aperture;
  late PautCalculation<PautFocusResult> _focus;
  late PautCalculation<PautGratingResult> _grating;
  late PautCalculation<PautScanResult> _scan;
  int _mobileStep = 0;

  @override
  void initState() {
    super.initState();
    _recalculate();
  }

  @override
  void dispose() {
    for (final controller in [
      ..._apertureFields,
      ..._focusFields,
      ..._gratingFields,
      ..._scanFields,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  double? _value(List<TextEditingController> fields, int index) =>
      double.tryParse(fields[index].text);

  void _recalculate() {
    _aperture = _service.calculateAperture(
      PautApertureInput(
        activeElements: _value(_apertureFields, 0),
        pitchMm: _value(_apertureFields, 1),
        elementWidthMm: _value(_apertureFields, 2),
        totalElements: _value(_apertureFields, 3),
        deadElements: _value(_apertureFields, 4),
        maxConsecutiveDead: _value(_apertureFields, 5),
      ),
    );
    _focus = _service.calculateFocus(
      PautFocusInput(
        apertureMm: _value(_focusFields, 0),
        frequencyMHz: _value(_focusFields, 1),
        componentVelocityMetersPerSecond: _value(_focusFields, 2),
        wedgePathMm: _value(_focusFields, 3),
        wedgeVelocityMetersPerSecond: _value(_focusFields, 4),
        targetFocalPathMm: _value(_focusFields, 5),
      ),
    );
    _grating = _service.calculateGrating(
      PautGratingInput(
        pitchMm: _value(_gratingFields, 0),
        frequencyMHz: _value(_gratingFields, 1),
        componentVelocityMetersPerSecond: _value(_gratingFields, 2),
        maxSteeredAngleDegrees: _value(_gratingFields, 3),
      ),
    );
    _scan = _service.calculateScan(
      PautScanInput(
        wallThicknessMm: _value(_scanFields, 0),
        pulseRepetitionFrequencyHz: _value(_scanFields, 1),
        signalAveraging: _value(_scanFields, 2),
        bevelAngleDegrees: _value(_scanFields, 3),
        indexOffsetMm: _value(_scanFields, 4),
      ),
    );
  }

  void _onInputChanged() => setState(_recalculate);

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
                'PAUT Calculators',
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(color: _pautInk, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              const Text(
                'Edit phased-array setup values to update each calculator result.',
                style: TextStyle(color: _pautMuted),
              ),
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth >= 940 ? 2 : 1;
                  const gap = 16.0;
                  final cardWidth =
                      (constraints.maxWidth - gap * (columns - 1)) / columns;
                  return Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: [
                      SizedBox(width: cardWidth, child: _buildApertureCard()),
                      SizedBox(width: cardWidth, child: _buildFocusCard()),
                      SizedBox(width: cardWidth, child: _buildGratingCard()),
                      SizedBox(width: cardWidth, child: _buildScanCard()),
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
      _buildApertureCard(),
      _buildFocusCard(),
      _buildGratingCard(),
      _buildScanCard(),
    ];
    return MobileWorkflowFrame(
      title: 'PAUT Calculators',
      subtitle: 'Select a calculator, then edit its inputs.',
      steps: const ['Aperture', 'Focus', 'Grating', 'Scan plan'],
      selectedStep: _mobileStep,
      onStepSelected: (index) => setState(() => _mobileStep = index),
      content: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [sections[_mobileStep]],
        ),
      ),
    );
  }

  Widget _buildApertureCard() {
    final result = _aperture.value;
    return _PautSectionCard(
      title: '1. Active Aperture & Dead Element Check',
      formula: 'A = (n − 1) × p + e',
      badge: result == null
          ? 'Check inputs'
          : result.passesPrototypeCheck
          ? 'PASS'
          : 'FAIL',
      badgePass: result?.passesPrototypeCheck,
      fields: [
        _field('Active elements n', '', _apertureFields[0], integer: true),
        _field('Pitch p', 'mm', _apertureFields[1]),
        _field('Element width e', 'mm', _apertureFields[2]),
        _field('Total elements', '', _apertureFields[3], integer: true),
        _field('Dead elements', '', _apertureFields[4], integer: true),
        _field('Max consecutive dead', '', _apertureFields[5], integer: true),
      ],
      error: _aperture.error,
      results: result == null
          ? const []
          : [
              _metric('Active aperture', '${_fixed(result.apertureMm, 2)} mm'),
              _metric(
                'Dead elements',
                '${_fixed(result.deadPercent, 1)}% '
                    '(${_count(result.deadElements)}/${_count(result.totalElements)})',
              ),
              _metric('Adjacent rule', result.adjacentStatus),
            ],
      note: 'Prototype check: dead elements ≤25%, max consecutive dead ≤1, and dead elements ≤ total.',
    );
  }

  Widget _buildFocusCard() {
    final result = _focus.value;
    return _PautSectionCard(
      title: '2. Effective Near-Field & -6 dB Focal Spot',
      formula: 'W₋₆dB = 1.02 × F × λ / A',
      badge: result == null
          ? 'Check inputs'
          : result.focusValid
          ? 'Valid Focus'
          : 'Beyond Near-Field',
      badgePass: result?.focusValid,
      fields: [
        _field('Aperture A', 'mm', _focusFields[0]),
        _field('Frequency f', 'MHz', _focusFields[1]),
        _field('Component velocity V', 'm/s', _focusFields[2]),
        _field('Wedge path Zw', 'mm', _focusFields[3]),
        _field('Wedge velocity Vw', 'm/s', _focusFields[4]),
        _field('Target focal path F', 'mm', _focusFields[5]),
      ],
      error: _focus.error,
      results: result == null
          ? const []
          : [
              _metric(
                'Effective near-field Neff',
                '${_fixed(result.effectiveNearFieldMm, 1)} mm',
              ),
              _metric(
                '-6 dB focal width',
                '${_fixed(result.minus6DbFocalWidthMm, 2)} mm',
              ),
              _metric('Focus ratio F/Neff', '${_fixed(result.focusRatio, 2)}×'),
            ],
    );
  }

  Widget _buildGratingCard() {
    final result = _grating.value;
    return _PautSectionCard(
      title: '3. Grating-Lobe Critical Pitch Check',
      formula: 'pmax = λ / (1 + sin(θs))',
      badge: result?.status ?? 'Check inputs',
      badgePass: result?.lobeFree,
      fields: [
        _field('Element pitch p', 'mm', _gratingFields[0]),
        _field('Frequency f', 'MHz', _gratingFields[1]),
        _field('Component velocity V', 'm/s', _gratingFields[2]),
        _field('Max steered angle θs', 'deg', _gratingFields[3]),
      ],
      error: _grating.error,
      results: result == null
          ? const []
          : [
              _metric(
                'Critical pitch pmax',
                '${_fixed(result.criticalPitchMm, 3)} mm',
              ),
              _metric(
                'Pitch ratio p/λ',
                '${_fixed(result.pitchWavelengthRatio, 2)} λ',
              ),
              _metric(
                'Grating-lobe angle',
                result.gratingLobeAngleDegrees == null
                    ? 'Suppressed'
                    : '${_fixed(result.gratingLobeAngleDegrees!, 1)}°',
              ),
            ],
    );
  }

  Widget _buildScanCard() {
    final result = _scan.value;
    return _PautSectionCard(
      title: '4. Encoder Step & Max Scan Speed',
      formula: 'Vmax = PRF × step / averaging',
      badge: 'Scan Plan',
      fields: [
        _field('Wall thickness t', 'mm', _scanFields[0]),
        _field('Pulse repetition frequency', 'Hz', _scanFields[1]),
        _field('Signal averaging', '', _scanFields[2], integer: true),
        _field('Bevel angle β', 'deg', _scanFields[3]),
        _field('Index offset', 'mm', _scanFields[4]),
      ],
      error: _scan.error,
      results: result == null
          ? const []
          : [
              _metric(
                'Max encoder step',
                '${_fixed(result.maxEncoderStepMm, 1)} mm',
              ),
              _metric(
                'Max scan speed',
                '${_fixed(result.maxScanSpeedMmPerSecond, 1)} mm/s',
              ),
              _metric('Weld half-cap', '${_fixed(result.weldHalfCapMm, 1)} mm'),
              _metric(
                '1st / 2nd leg angle',
                '${_fixed(result.firstLegAngleDegrees, 0)}° / '
                    '${_fixed(result.secondLegAngleDegrees, 0)}°',
              ),
            ],
    );
  }

  Widget _field(
    String label,
    String unit,
    TextEditingController controller, {
    bool integer = false,
  }) {
    return _PautNumberField(
      label: label,
      unit: unit,
      controller: controller,
      integer: integer,
      onChanged: _onInputChanged,
    );
  }

  _PautMetric _metric(String label, String value) =>
      _PautMetric(label: label, value: value);

  String _fixed(double value, int places) => value.toStringAsFixed(places);

  String _count(double value) => value.toStringAsFixed(0);
}

class _PautSectionCard extends StatelessWidget {
  const _PautSectionCard({
    required this.title,
    required this.formula,
    required this.badge,
    required this.fields,
    required this.results,
    this.badgePass,
    this.error,
    this.note,
  });

  final String title;
  final String formula;
  final String badge;
  final List<Widget> fields;
  final List<_PautMetric> results;
  final bool? badgePass;
  final String? error;
  final String? note;

  @override
  Widget build(BuildContext context) {
    return _PautCard(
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
                        color: _pautInk,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formula,
                      style: const TextStyle(color: _pautMuted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _PautBadge(label: badge, pass: badgePass),
            ],
          ),
          const Divider(height: 22),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 520 ? 2 : 1;
              const gap = 10.0;
              final width =
                  (constraints.maxWidth - gap * (columns - 1)) / columns;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final field in fields)
                    SizedBox(width: width, child: field),
                ],
              );
            },
          ),
          if (error != null) ...[
            const SizedBox(height: 12),
            _PautMessage(message: error!, error: true),
          ],
          if (results.isNotEmpty) ...[
            const Divider(height: 24),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 600 ? 3 : 2;
                const gap = 8.0;
                final width =
                    (constraints.maxWidth - gap * (columns - 1)) / columns;
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    for (final result in results)
                      SizedBox(
                        width: width,
                        child: _PautMetricTile(
                          label: result.label,
                          value: result.value,
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
          if (note != null) ...[
            const SizedBox(height: 12),
            _PautMessage(message: note!, error: false),
          ],
        ],
      ),
    );
  }
}

class _PautMetric {
  const _PautMetric({required this.label, required this.value});

  final String label;
  final String value;
}

class _PautNumberField extends StatelessWidget {
  const _PautNumberField({
    required this.label,
    required this.unit,
    required this.controller,
    required this.integer,
    required this.onChanged,
  });

  final String label;
  final String unit;
  final TextEditingController controller;
  final bool integer;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.numberWithOptions(decimal: !integer),
      inputFormatters: [
        FilteringTextInputFormatter.allow(
          integer ? RegExp(r'[0-9]') : RegExp(r'[0-9.]'),
        ),
      ],
      onChanged: (_) => onChanged(),
      decoration: InputDecoration(
        labelText: label,
        suffixText: unit.isEmpty ? null : unit,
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

class _PautMetricTile extends StatelessWidget {
  const _PautMetricTile({required this.label, required this.value});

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
          Text(label, style: const TextStyle(color: _pautMuted, fontSize: 11)),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: _pautInk,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _PautBadge extends StatelessWidget {
  const _PautBadge({required this.label, this.pass});

  final String label;
  final bool? pass;

  @override
  Widget build(BuildContext context) {
    final background = pass == null
        ? const Color(0xFFEFF6FF)
        : pass!
        ? const Color(0xFFDCFCE7)
        : const Color(0xFFFEE2E2);
    final foreground = pass == null
        ? const Color(0xFF1D4ED8)
        : pass!
        ? const Color(0xFF166534)
        : const Color(0xFF991B1B);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(7),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: foreground,
          fontSize: 10,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _PautMessage extends StatelessWidget {
  const _PautMessage({required this.message, required this.error});

  final String message;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final color = error ? const Color(0xFF991B1B) : const Color(0xFF92400E);
    final background = error
        ? const Color(0xFFFEF2F2)
        : const Color(0xFFFFFBEB);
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
          Icon(
            error ? Icons.error_outline : Icons.info_outline,
            size: 18,
            color: color,
          ),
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

class _PautCard extends StatelessWidget {
  const _PautCard({required this.child});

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
