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
  final _thicknessController = TextEditingController(text: '25.4');
  final _lengthController = TextEditingController(text: '8.0');
  final _heightController = TextEditingController(text: '2.0');
  final _bottomDepthController = TextEditingController(text: '25.0');
  FlawEvaluationMode _mode = FlawEvaluationMode.b31;
  late FlawEvaluation _evaluation;

  @override
  void initState() {
    super.initState();
    _evaluation = _evaluate();
  }

  @override
  void dispose() {
    _thicknessController.dispose();
    _lengthController.dispose();
    _heightController.dispose();
    _bottomDepthController.dispose();
    super.dispose();
  }

  FlawEvaluation _evaluate() {
    return _evaluator.evaluate(
      FlawAcceptanceInput(
        mode: _mode,
        thickness: double.tryParse(_thicknessController.text),
        length: double.tryParse(_lengthController.text),
        height: double.tryParse(_heightController.text),
        bottomDepth: double.tryParse(_bottomDepthController.text),
      ),
    );
  }

  void _updateInput(void Function() update) {
    setState(() {
      update();
      _evaluation = _evaluate();
    });
  }

  void _resetSample() {
    _updateInput(() {
      _mode = FlawEvaluationMode.b31;
      _thicknessController.text = '25.4';
      _lengthController.text = '8.0';
      _heightController.text = '2.0';
      _bottomDepthController.text = '25.0';
    });
  }

  @override
  Widget build(BuildContext context) {
    final result = _evaluation.result;
    final Widget evaluationContent = _evaluation.error != null
        ? _ErrorCard(message: _evaluation.error!)
        : result != null
        ? _ResultCard(result: result)
        : const SizedBox.shrink();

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
                    'Enter measurements and review the evaluation.',
                    style: TextStyle(color: _muted),
                  ),
                  const SizedBox(height: 12),
                  _InputCard(
                    mode: _mode,
                    onModeChanged: (mode) => _updateInput(() => _mode = mode),
                    thicknessController: _thicknessController,
                    lengthController: _lengthController,
                    heightController: _heightController,
                    bottomDepthController: _bottomDepthController,
                    onChanged: () => _updateInput(() {}),
                    onResetSample: _resetSample,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Evaluation',
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(color: _ink, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  evaluationContent,
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _InputCard extends StatelessWidget {
  const _InputCard({
    required this.mode,
    required this.onModeChanged,
    required this.thicknessController,
    required this.lengthController,
    required this.heightController,
    required this.bottomDepthController,
    required this.onChanged,
    required this.onResetSample,
  });

  final FlawEvaluationMode mode;
  final ValueChanged<FlawEvaluationMode> onModeChanged;
  final TextEditingController thicknessController;
  final TextEditingController lengthController;
  final TextEditingController heightController;
  final TextEditingController bottomDepthController;
  final VoidCallback onChanged;
  final VoidCallback onResetSample;

  @override
  Widget build(BuildContext context) {
    return _SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Inputs',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(color: _ink, fontWeight: FontWeight.w800),
                ),
              ),
              TextButton.icon(
                onPressed: onResetSample,
                icon: const Icon(Icons.restart_alt, size: 18),
                label: const Text('Reset sample'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<FlawEvaluationMode>(
            initialValue: mode,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Evaluation method',
              border: OutlineInputBorder(),
              filled: true,
              fillColor: Color(0xFFF8FAFC),
            ),
            items: const [
              DropdownMenuItem(
                value: FlawEvaluationMode.b31,
                child: Text('ASME B31.1 / B31.3 Appendix R'),
              ),
              DropdownMenuItem(
                value: FlawEvaluationMode.div2,
                child: Text('ASME Section VIII, Division 2'),
              ),
              DropdownMenuItem(
                value: FlawEvaluationMode.api650,
                child: Text('API 650 Annex U'),
              ),
            ],
            onChanged: (value) {
              if (value != null) onModeChanged(value);
            },
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 300 ? 2 : 1;
              final fieldWidth =
                  (constraints.maxWidth - (columns - 1) * 8) / columns;
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  SizedBox(
                    width: fieldWidth,
                    child: _DimensionField(
                      label: 'Wall thickness (t)',
                      controller: thicknessController,
                      onChanged: onChanged,
                    ),
                  ),
                  SizedBox(
                    width: fieldWidth,
                    child: _DimensionField(
                      label: 'Flaw length (l)',
                      controller: lengthController,
                      onChanged: onChanged,
                    ),
                  ),
                  SizedBox(
                    width: fieldWidth,
                    child: _DimensionField(
                      label: 'Flaw height (h)',
                      controller: heightController,
                      onChanged: onChanged,
                    ),
                  ),
                  SizedBox(
                    width: fieldWidth,
                    child: _DimensionField(
                      label: 'Bottom depth from OD',
                      controller: bottomDepthController,
                      onChanged: onChanged,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _DimensionField extends StatelessWidget {
  const _DimensionField({
    required this.label,
    required this.controller,
    required this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
      onChanged: (_) => onChanged(),
      decoration: InputDecoration(
        labelText: label,
        suffixText: 'mm',
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
        ),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.result});

  final FlawAcceptanceResult result;

  @override
  Widget build(BuildContext context) {
    final surface = result.geometry.position == FlawPosition.surface;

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
          const SizedBox(height: 8),
          Text(
            surface
                ? 'SURFACE FLAW (${result.geometry.surfaceSide} side)'
                : 'SUBSURFACE FLAW (Embedded)',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(color: _ink, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 5),
          Text(
            result.thicknessTier,
            style: const TextStyle(color: _muted, fontSize: 12),
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: result.accepted
                  ? const Color(0xFFDCFCE7)
                  : const Color(0xFFFEE2E2),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: result.accepted
                    ? const Color(0xFF86EFAC)
                    : const Color(0xFFFCA5A5),
              ),
            ),
            child: Text(
              result.accepted ? 'ACCEPT' : 'REJECT',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: result.accepted
                    ? const Color(0xFF166534)
                    : const Color(0xFF991B1B),
                fontSize: 24,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.3,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            result.reason,
            style: const TextStyle(color: _ink, height: 1.45),
          ),
          if (result.recordAlert) ...[
            const SizedBox(height: 12),
            const _RecordAlert(),
          ],
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              const spacing = 10.0;
              final tileWidth = (constraints.maxWidth - spacing) / 2;
              final values = <(String, String)>[
                (result.evaluatedHeightLabel, _mm(result.evaluatedHeight)),
                (
                  'Maximum allowable height',
                  '${_mm(result.maximumHeight)}${result.mode == FlawEvaluationMode.api650 ? ' (Cap)' : ''}',
                ),
                (result.aspectRatioLabel, result.aspectRatioDisplay),
                ('Actual length', _mm(result.length)),
                ('Maximum allowable length', _mm(result.maximumLength)),
                ('Maximum ratio', result.maximumRatio),
              ];
              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: [
                  for (final (label, value) in values)
                    SizedBox(
                      width: tileWidth,
                      child: _MetricTile(label: label, value: value),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  String _mm(double value) => '${value.toStringAsFixed(2)} mm';
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 74),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: _muted, fontSize: 11)),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: _ink,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: const Color(0xFFFEF2F2),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFFCA5A5)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.error_outline, color: Color(0xFFB91C1C)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Invalid input / out-of-code geometry',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: const Color(0xFF991B1B),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(message, style: const TextStyle(color: _ink)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecordAlert extends StatelessWidget {
  const _RecordAlert();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFFCD34D)),
      ),
      child: const Text(
        'Prototype note: record if found in non-amplitude techniques at or above 75% of the listed maximum length.',
        style: TextStyle(color: Color(0xFF78350F), fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _SurfaceCard extends StatelessWidget {
  const _SurfaceCard({required this.child});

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
