import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ndt_suite/features/flaw_acceptance/domain/flaw_acceptance_evaluator.dart';

const _ink = Color(0xFF0F172A);
const _muted = Color(0xFF475569);

class FlawAcceptanceScreen extends StatefulWidget {
  const FlawAcceptanceScreen({super.key});

  @override
  State<FlawAcceptanceScreen> createState() => _FlawAcceptanceScreenState();
}

class _FlawAcceptanceScreenState extends State<FlawAcceptanceScreen> {
  final _evaluator = const FlawAcceptanceEvaluator();
  final _thickness = TextEditingController(text: '40');
  final _oppositeThickness = TextEditingController();
  final _cladding = TextEditingController(text: '0');
  final _height1 = TextEditingController(text: '3.5');
  final _length1 = TextEditingController(text: '15');
  final _ligament1 = TextEditingController(text: '2.5');
  final _height2 = TextEditingController(text: '3.5');
  final _length2 = TextEditingController(text: '14');
  final _ligament2 = TextEditingController(text: '4');
  final _axialGap = TextEditingController(text: '3');
  final _throughWallGap = TextEditingController(text: '1.5');
  final _parallelGap = TextEditingController(text: '4');

  FlawEvaluationMode _mode = FlawEvaluationMode.div2;
  FlawInterpolationMode _interpolationMode = FlawInterpolationMode.linear;
  bool _evaluatePair = false;
  late FlawEvaluation _evaluation;
  late FlawPairEvaluation _pairEvaluation;

  @override
  void initState() {
    super.initState();
    _recalculate();
  }

  @override
  void dispose() {
    for (final controller in [
      _thickness,
      _oppositeThickness,
      _cladding,
      _height1,
      _length1,
      _ligament1,
      _height2,
      _length2,
      _ligament2,
      _axialGap,
      _throughWallGap,
      _parallelGap,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  double? _value(TextEditingController controller) =>
      double.tryParse(controller.text);

  FlawMeasurement _measurement(
    TextEditingController height,
    TextEditingController length,
    TextEditingController ligament,
  ) => FlawMeasurement(
    height: _value(height) ?? double.nan,
    length: _value(length) ?? double.nan,
    nearestSurfaceLigament: _value(ligament) ?? double.nan,
  );

  void _recalculate() {
    _evaluation = _evaluator.evaluate(
      FlawAcceptanceInput(
        mode: _mode,
        thickness: _value(_thickness),
        oppositeThickness: _value(_oppositeThickness),
        claddingThickness: _value(_cladding) ?? double.nan,
        height: _value(_height1),
        length: _value(_length1),
        nearestSurfaceLigament: _value(_ligament1),
        interpolationMode: _interpolationMode,
      ),
    );
    _pairEvaluation = _evaluator.evaluatePair(
      FlawPairInput(
        mode: _mode,
        thickness: _value(_thickness) ?? double.nan,
        oppositeThickness: _value(_oppositeThickness),
        claddingThickness: _value(_cladding) ?? double.nan,
        first: _measurement(_height1, _length1, _ligament1),
        second: _measurement(_height2, _length2, _ligament2),
        axialGap: _value(_axialGap) ?? double.nan,
        throughWallGap: _value(_throughWallGap) ?? double.nan,
        parallelPlaneGap: _value(_parallelGap) ?? double.nan,
        interpolationMode: _interpolationMode,
      ),
    );
  }

  void _changed(VoidCallback update) {
    setState(() {
      update();
      _recalculate();
    });
  }

  void _resetSample() {
    _changed(() {
      _mode = FlawEvaluationMode.div2;
      _interpolationMode = FlawInterpolationMode.linear;
      _evaluatePair = false;
      _thickness.text = '40';
      _oppositeThickness.clear();
      _cladding.text = '0';
      _height1.text = '3.5';
      _length1.text = '15';
      _ligament1.text = '2.5';
      _height2.text = '3.5';
      _length2.text = '14';
      _ligament2.text = '4';
      _axialGap.text = '3';
      _throughWallGap.text = '1.5';
      _parallelGap.text = '4';
    });
  }

  @override
  Widget build(BuildContext context) {
    final result = _evaluation.result;
    final pair = _pairEvaluation.result;
    final message = _evaluatePair ? _pairEvaluation.error : _evaluation.error;
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: EdgeInsets.all(constraints.maxWidth < 700 ? 12 : 20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1000),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Flaw Acceptance',
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(color: _ink, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Prototype evaluation based on blueprint 2; not independently validated code acceptance criteria.',
                    style: TextStyle(color: _muted),
                  ),
                  const SizedBox(height: 12),
                  _InputCard(
                    mode: _mode,
                    interpolationMode: _interpolationMode,
                    evaluatePair: _evaluatePair,
                    controllers: _FlawControllers(
                      thickness: _thickness,
                      oppositeThickness: _oppositeThickness,
                      cladding: _cladding,
                      height1: _height1,
                      length1: _length1,
                      ligament1: _ligament1,
                      height2: _height2,
                      length2: _length2,
                      ligament2: _ligament2,
                      axialGap: _axialGap,
                      throughWallGap: _throughWallGap,
                      parallelGap: _parallelGap,
                    ),
                    onModeChanged: (value) => _changed(() => _mode = value),
                    onInterpolationChanged: (value) =>
                        _changed(() => _interpolationMode = value),
                    onPairChanged: (value) =>
                        _changed(() => _evaluatePair = value),
                    onChanged: () => _changed(() {}),
                    onReset: _resetSample,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _evaluatePair ? 'Multiple-Flaw Evaluation' : 'Evaluation',
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(color: _ink, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  if (message != null)
                    _ErrorCard(message: message)
                  else if (_evaluatePair && pair != null)
                    _PairResultCard(result: pair)
                  else if (result != null)
                    _ResultCard(result: result),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _FlawControllers {
  const _FlawControllers({
    required this.thickness,
    required this.oppositeThickness,
    required this.cladding,
    required this.height1,
    required this.length1,
    required this.ligament1,
    required this.height2,
    required this.length2,
    required this.ligament2,
    required this.axialGap,
    required this.throughWallGap,
    required this.parallelGap,
  });

  final TextEditingController thickness;
  final TextEditingController oppositeThickness;
  final TextEditingController cladding;
  final TextEditingController height1;
  final TextEditingController length1;
  final TextEditingController ligament1;
  final TextEditingController height2;
  final TextEditingController length2;
  final TextEditingController ligament2;
  final TextEditingController axialGap;
  final TextEditingController throughWallGap;
  final TextEditingController parallelGap;
}

class _InputCard extends StatelessWidget {
  const _InputCard({
    required this.mode,
    required this.interpolationMode,
    required this.evaluatePair,
    required this.controllers,
    required this.onModeChanged,
    required this.onInterpolationChanged,
    required this.onPairChanged,
    required this.onChanged,
    required this.onReset,
  });

  final FlawEvaluationMode mode;
  final FlawInterpolationMode interpolationMode;
  final bool evaluatePair;
  final _FlawControllers controllers;
  final ValueChanged<FlawEvaluationMode> onModeChanged;
  final ValueChanged<FlawInterpolationMode> onInterpolationChanged;
  final ValueChanged<bool> onPairChanged;
  final VoidCallback onChanged;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) => _SurfaceCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Inputs',
                style: TextStyle(
                  color: _ink,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: onReset,
              icon: const Icon(Icons.restart_alt, size: 18),
              label: const Text('Reset sample'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _enumField<FlawEvaluationMode>(
          label: 'Governing acceptance standard',
          value: mode,
          values: FlawEvaluationMode.values,
          labelFor: _modeLabel,
          onChanged: (value) {
            if (value != null) onModeChanged(value);
          },
        ),
        const SizedBox(height: 8),
        _fieldGrid([
          _dimensionField(
            'Nominal thickness t₁ / Tw',
            controllers.thickness,
            onChanged,
          ),
          _dimensionField(
            'Dissimilar-side thickness t₂ (optional)',
            controllers.oppositeThickness,
            onChanged,
          ),
          _dimensionField(
            'Cladding thickness (datum shift)',
            controllers.cladding,
            onChanged,
          ),
          _dimensionField('Flaw #1 height H', controllers.height1, onChanged),
          _dimensionField('Flaw #1 length ℓ', controllers.length1, onChanged),
          _dimensionField(
            'Flaw #1 nearest ligament S',
            controllers.ligament1,
            onChanged,
          ),
        ]),
        const SizedBox(height: 8),
        _enumField<FlawInterpolationMode>(
          label: 'B31 aspect-ratio interpolation',
          value: interpolationMode,
          values: FlawInterpolationMode.values,
          labelFor: (value) => value == FlawInterpolationMode.linear
              ? 'Linear interpolation'
              : 'Conservative step-down',
          onChanged: (value) {
            if (value != null) onInterpolationChanged(value);
          },
        ),
        const SizedBox(height: 8),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: const Text('Evaluate a second flaw and grouping'),
          value: evaluatePair,
          onChanged: onPairChanged,
        ),
        if (evaluatePair) ...[
          const Divider(),
          Text(
            'Flaw #2 and separation gaps',
            style: Theme.of(context).textTheme.titleSmall
                ?.copyWith(color: _ink, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          _fieldGrid([
            _dimensionField(
              'Flaw #2 height H₂',
              controllers.height2,
              onChanged,
            ),
            _dimensionField(
              'Flaw #2 length ℓ₂',
              controllers.length2,
              onChanged,
            ),
            _dimensionField(
              'Flaw #2 ligament S₂',
              controllers.ligament2,
              onChanged,
            ),
            _dimensionField('Axial gap ΔX', controllers.axialGap, onChanged),
            _dimensionField(
              'Through-wall gap ΔZ',
              controllers.throughWallGap,
              onChanged,
            ),
            _dimensionField(
              'Parallel-plane gap ΔY',
              controllers.parallelGap,
              onChanged,
            ),
          ]),
        ],
      ],
    ),
  );
}

String _modeLabel(FlawEvaluationMode mode) => switch (mode) {
  FlawEvaluationMode.b31_1 => 'ASME B31.1 Appendix O',
  FlawEvaluationMode.b31_3 => 'ASME B31.3 Appendix R',
  FlawEvaluationMode.div2 => 'ASME Section VIII, Division 2',
  FlawEvaluationMode.api650 => 'API 650 Annex U',
};

Widget _fieldGrid(List<Widget> children) => LayoutBuilder(
  builder: (context, constraints) {
    final columns = constraints.maxWidth >= 620
        ? 3
        : constraints.maxWidth >= 320
        ? 2
        : 1;
    const gap = 8.0;
    final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
    return Wrap(
      spacing: gap,
      runSpacing: gap,
      children: [
        for (final child in children) SizedBox(width: width, child: child),
      ],
    );
  },
);

Widget _dimensionField(
  String label,
  TextEditingController controller,
  VoidCallback onChanged,
) => TextField(
  controller: controller,
  keyboardType: const TextInputType.numberWithOptions(decimal: true),
  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
  onChanged: (_) => onChanged(),
  decoration: InputDecoration(
    labelText: label,
    suffixText: 'mm',
    isDense: true,
    filled: true,
    fillColor: const Color(0xFFF8FAFC),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(9)),
  ),
);

Widget _enumField<T>({
  required String label,
  required T value,
  required List<T> values,
  required String Function(T) labelFor,
  required ValueChanged<T?> onChanged,
}) => DropdownButtonFormField<T>(
  initialValue: value,
  isExpanded: true,
  decoration: InputDecoration(
    labelText: label,
    isDense: true,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(9)),
  ),
  items: [
    for (final option in values)
      DropdownMenuItem(
        value: option,
        child: Text(labelFor(option), overflow: TextOverflow.ellipsis),
      ),
  ],
  onChanged: onChanged,
);

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.result});

  final FlawAcceptanceResult result;

  @override
  Widget build(BuildContext context) {
    final values = <(String, String)>[
      (result.evaluatedHeightLabel, _mm(result.evaluatedHeight)),
      ('Maximum allowable height', _mm(result.maximumHeight)),
      (result.aspectRatioLabel, result.aspectRatioDisplay),
      ('Measured length', _mm(result.length)),
      ('Maximum allowable length', _mm(result.maximumLength)),
      ('Maximum ratio', result.maximumRatio),
    ];
    return _SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            result.standardTitle,
            style: const TextStyle(
              color: _muted,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            result.geometry.position == FlawPosition.surface
                ? 'SURFACE FLAW (${result.geometry.surfaceSide})'
                : 'SUBSURFACE FLAW',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(color: _ink, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 10),
          _StatusBanner(
            status: result.status,
            label: _statusLabel(result.status),
          ),
          const SizedBox(height: 10),
          Text(result.clause, style: const TextStyle(color: _muted)),
          const SizedBox(height: 6),
          Text(
            result.reason,
            style: const TextStyle(color: _ink, height: 1.45),
          ),
          if (result.reclassified)
            const Padding(
              padding: EdgeInsets.only(top: 6),
              child: Text(
                'Surface proximity reclassification applied.',
                style: TextStyle(
                  color: Color(0xFF92400E),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          if (result.recordAlert)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                'Prototype note: record if found in non-amplitude techniques at or above 75% of the listed maximum length.',
                style: TextStyle(color: Color(0xFF92400E)),
              ),
            ),
          const SizedBox(height: 14),
          _metricGrid(values),
        ],
      ),
    );
  }
}

class _PairResultCard extends StatelessWidget {
  const _PairResultCard({required this.result});

  final FlawPairResult result;

  @override
  Widget build(BuildContext context) {
    final title = switch (result.disposition) {
      FlawPairDisposition.combined => 'COMBINED INTO ONE FLAW',
      FlawPairDisposition.separate => 'SEPARATE FLAWS',
      FlawPairDisposition.aligned => 'ALIGNED PLANAR FLAWS',
    };
    return _SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _StatusBanner(
            status: result.accepted
                ? FlawEvaluationStatus.accepted
                : FlawEvaluationStatus.rejected,
            label: title,
          ),
          const SizedBox(height: 8),
          Text(result.ruleDetails),
          if (result.disposition == FlawPairDisposition.combined &&
              result.combined != null) ...[
            const SizedBox(height: 10),
            Text(
              'Combined envelope: H ${_mm(result.combinedHeight!)} · '
              'ℓ ${_mm(result.combinedLength!)} · '
              'S ${_mm(result.combinedLigament!)}',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            _ResultCard(result: result.combined!),
          ] else ...[
            const SizedBox(height: 10),
            _CompactFlawResult(label: 'Flaw #1', result: result.first),
            const SizedBox(height: 8),
            _CompactFlawResult(label: 'Flaw #2', result: result.second),
            if (result.alignedDepthCheckPassed != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'Aligned depth check: ${result.alignedDepthCheckPassed! ? 'PASS' : 'FAIL'}',
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _CompactFlawResult extends StatelessWidget {
  const _CompactFlawResult({required this.label, required this.result});

  final String label;
  final FlawAcceptanceResult result;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          '$label · ${result.geometry.position.name} · '
          'H ${_mm(result.evaluatedHeight)} · ℓ ${_mm(result.length)}',
        ),
      ),
      Text(
        _statusLabel(result.status),
        style: TextStyle(
          color: _statusColor(result.status),
          fontWeight: FontWeight.w800,
        ),
      ),
    ],
  );
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({required this.status, required this.label});

  final FlawEvaluationStatus status;
  final String label;

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(status);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        label.toUpperCase(),
        textAlign: TextAlign.center,
        style: TextStyle(
          color: color,
          fontSize: 17,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => _SurfaceCard(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.error_outline, color: Color(0xFFB91C1C)),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            message,
            style: const TextStyle(color: Color(0xFF991B1B), height: 1.4),
          ),
        ),
      ],
    ),
  );
}

Widget _metricGrid(List<(String, String)> values) => LayoutBuilder(
  builder: (context, constraints) {
    const gap = 8.0;
    final width = (constraints.maxWidth - gap) / 2;
    return Wrap(
      spacing: gap,
      runSpacing: gap,
      children: [
        for (final (label, value) in values)
          SizedBox(
            width: width,
            child: Container(
              constraints: const BoxConstraints(minHeight: 66),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(9),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(color: _muted, fontSize: 11),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    value,
                    style: const TextStyle(
                      color: _ink,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  },
);

class _SurfaceCard extends StatelessWidget {
  const _SurfaceCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Card(
    elevation: 0,
    color: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: Color(0xFFE2E8F0)),
    ),
    child: Padding(padding: const EdgeInsets.all(16), child: child),
  );
}

Color _statusColor(FlawEvaluationStatus status) => switch (status) {
  FlawEvaluationStatus.accepted => const Color(0xFF166534),
  FlawEvaluationStatus.rejected => const Color(0xFF991B1B),
  FlawEvaluationStatus.outOfScope => const Color(0xFF92400E),
};

String _statusLabel(FlawEvaluationStatus status) => switch (status) {
  FlawEvaluationStatus.accepted => 'ACCEPT',
  FlawEvaluationStatus.rejected => 'REJECT',
  FlawEvaluationStatus.outOfScope => 'OUT OF SCOPE',
};

String _mm(double value) => '${value.toStringAsFixed(2)} mm';
