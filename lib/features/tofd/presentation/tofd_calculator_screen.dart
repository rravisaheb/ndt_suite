import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ndt_suite/features/tofd/domain/tofd_calculator_service.dart';
import 'package:ndt_suite/shared/presentation/mobile_workflow_frame.dart';

const _tofdInk = Color(0xFF0F172A);
const _tofdMuted = Color(0xFF475569);

class TofdCalculatorScreen extends StatefulWidget {
  const TofdCalculatorScreen({super.key});

  @override
  State<TofdCalculatorScreen> createState() => _TofdCalculatorScreenState();
}

class _TofdCalculatorScreenState extends State<TofdCalculatorScreen> {
  final _service = const TofdCalculatorService();
  final _pcsFields = [
    TextEditingController(text: '25.0'),
    TextEditingController(text: '60'),
    TextEditingController(text: '0.67'),
  ];
  final _sizingFields = [
    TextEditingController(text: '58.0'),
    TextEditingController(text: '5920'),
    TextEditingController(text: '25.0'),
    TextEditingController(text: '6.40'),
    TextEditingController(text: '16.90'),
    TextEditingController(text: '17.85'),
  ];
  final _deadZoneFields = [
    TextEditingController(text: '10.0'),
    TextEditingController(text: '1.5'),
  ];

  late TofdCalculation<TofdPcsResult> _pcs;
  late TofdCalculation<TofdSizingResult> _sizing;
  late TofdCalculation<TofdDeadZoneResult> _deadZones;
  int _mobileStep = 0;

  @override
  void initState() {
    super.initState();
    _recalculate();
  }

  @override
  void dispose() {
    for (final controller in [
      ..._pcsFields,
      ..._sizingFields,
      ..._deadZoneFields,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  double? _value(List<TextEditingController> fields, int index) =>
      double.tryParse(fields[index].text);

  void _recalculate() {
    _pcs = _service.calculatePcs(
      TofdPcsInput(
        thicknessMm: _value(_pcsFields, 0),
        probeAngleDegrees: _value(_pcsFields, 1),
        focusFraction: _value(_pcsFields, 2),
      ),
    );
    _sizing = _service.calculateSizing(
      TofdSizingInput(
        pcsMm: _value(_sizingFields, 0),
        velocityMetersPerSecond: _value(_sizingFields, 1),
        thicknessMm: _value(_sizingFields, 2),
        twoWayWedgeDelayUs: _value(_sizingFields, 3),
        upperTipTimeUs: _value(_sizingFields, 4),
        lowerTipTimeUs: _value(_sizingFields, 5),
      ),
    );
    _deadZones = _service.calculateDeadZones(
      TofdDeadZoneInput(
        pcsMm: _value(_sizingFields, 0),
        velocityMetersPerSecond: _value(_sizingFields, 1),
        thicknessMm: _value(_sizingFields, 2),
        frequencyMHz: _value(_deadZoneFields, 0),
        ringCycles: _value(_deadZoneFields, 1),
      ),
    );
  }

  void _onInputChanged() => setState(_recalculate);

  void _setFocusFraction(double fraction) {
    _pcsFields[2].text = fraction.toStringAsFixed(2);
    _onInputChanged();
  }

  void _applyCalculatedPcs() {
    final result = _pcs.value;
    if (result == null) return;
    _sizingFields[0].text = result.optimalPcsMm.toStringAsFixed(1);
    _sizingFields[2].text = _pcsFields[0].text;
    _onInputChanged();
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
          constraints: const BoxConstraints(maxWidth: 1300),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'TOFD Calculators',
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(color: _tofdInk, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              const Text(
                'Edit time-of-flight diffraction setup values to update each calculator result.',
                style: TextStyle(color: _tofdMuted),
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
                      SizedBox(width: cardWidth, child: _buildPcsCard()),
                      SizedBox(width: cardWidth, child: _buildSizingCard()),
                      SizedBox(width: cardWidth, child: _buildDeadZoneCard()),
                      SizedBox(width: cardWidth, child: _buildRayPathCard()),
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
      _buildPcsCard(),
      _buildSizingCard(),
      _buildDeadZoneCard(),
      _buildRayPathCard(),
    ];
    return MobileWorkflowFrame(
      title: 'TOFD Calculators',
      subtitle: 'Select a calculator or view the ray-path schematic.',
      steps: const ['PCS setup', 'Tip sizing', 'Dead zones', 'Ray paths'],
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

  Widget _buildPcsCard() {
    final result = _pcs.value;
    return _TofdSectionCard(
      title: '1. Optimal Probe Center Separation (PCS)',
      formula: 'PCS = 2 × dᶠᵒᶜᵘˢ × tan(θ)',
      badge: result == null ? 'Check inputs' : 'Setup estimate',
      error: _pcs.error,
      fields: [
        _field(
          'Thickness t',
          'mm',
          _pcsFields[0],
          key: const ValueKey('tofd-pcs-thickness'),
        ),
        _field(
          'Probe angle θ',
          'deg',
          _pcsFields[1],
          key: const ValueKey('tofd-pcs-angle'),
        ),
        _field(
          'Focus fraction dᶠᵒᶜᵘˢ/t',
          '',
          _pcsFields[2],
          key: const ValueKey('tofd-pcs-fraction'),
        ),
      ],
      actions: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            _focusButton('1/2 t', 0.5),
            _focusButton('2/3 t', 0.6667),
            _focusButton('3/4 t', 0.75),
            FilledButton.tonalIcon(
              key: const ValueKey('tofd-apply-pcs'),
              onPressed: result == null ? null : _applyCalculatedPcs,
              icon: const Icon(Icons.south, size: 16),
              label: const Text('Apply PCS'),
            ),
          ],
        ),
      ],
      results: result == null
          ? const []
          : [
              _metric('Optimal PCS', '${_fixed(result.optimalPcsMm, 1)} mm'),
              _metric('Half-PCS (S)', '${_fixed(result.halfPcsMm, 1)} mm'),
              _metric('Focus depth', '${_fixed(result.focusDepthMm, 1)} mm'),
            ],
    );
  }

  Widget _buildSizingCard() {
    final result = _sizing.value;
    return _TofdSectionCard(
      title: '2. Flaw Depth & Height from Transit Times',
      formula: 'd = √[(Vₗ(t − 2tʷ)/2)² − S²]',
      badge: result == null ? 'Check inputs' : 'Tip diffraction',
      error: _sizing.error,
      fields: [
        _field('Active PCS', 'mm', _sizingFields[0]),
        _field('Longitudinal velocity Vₗ', 'm/s', _sizingFields[1]),
        _field('Thickness t', 'mm', _sizingFields[2]),
        _field('Two-way wedge delay 2tʷ', 'µs', _sizingFields[3]),
        _field('Upper tip time t₁', 'µs', _sizingFields[4]),
        _field('Lower tip time t₂', 'µs', _sizingFields[5]),
      ],
      results: result == null
          ? const []
          : [
              _metric(
                'Expected lateral wave tLW',
                '${_fixed(result.expectedLateralWaveUs, 2)} µs',
              ),
              _metric(
                'Expected backwall tBW',
                '${_fixed(result.expectedBackwallUs, 2)} µs',
              ),
              _metric(
                'Upper tip depth d₁',
                '${_fixed(result.upperTipDepthMm, 2)} mm',
              ),
              _metric(
                'Lower tip depth d₂',
                '${_fixed(result.lowerTipDepthMm, 2)} mm',
              ),
              _metric('Flaw height h', '${_fixed(result.flawHeightMm, 2)} mm'),
            ],
      note: 'Tip depths at or before the PCS half-path are reported as zero, matching the reference prototype.',
    );
  }

  Widget _buildDeadZoneCard() {
    final result = _deadZones.value;
    return _TofdSectionCard(
      title: '3. OD Lateral-Wave & ID Backwall Dead Zones',
      formula: 'τ = ring cycles / frequency',
      badge: result == null ? 'Check inputs' : 'Dead-zone estimate',
      error: _deadZones.error,
      fields: [
        _field('Probe frequency f', 'MHz', _deadZoneFields[0]),
        _field('Pulse ring cycles', '', _deadZoneFields[1]),
      ],
      results: result == null
          ? const []
          : [
              _metric(
                'Pulse duration τ',
                '${_fixed(result.pulseDurationUs, 3)} µs',
              ),
              _metric(
                'OD dead zone (LW)',
                '${_fixed(result.odDeadZoneMm, 2)} mm',
              ),
              _metric(
                'ID dead zone (BW)',
                '${_fixed(result.idDeadZoneMm, 2)} mm',
              ),
            ],
    );
  }

  Widget _buildRayPathCard() {
    final pcsResult = _pcs.value;
    final sizingResult = _sizing.value;
    final deadZoneResult = _deadZones.value;
    final canDraw =
        pcsResult != null && sizingResult != null && deadZoneResult != null;

    return _TofdCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Live TOFD Ray-Path Schematic',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(color: _tofdInk, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          const Text(
            'Pitch-catch paths, tip locations, and estimated OD/ID dead zones.',
            style: TextStyle(color: _tofdMuted, fontSize: 12),
          ),
          const Divider(height: 22),
          if (canDraw)
            AspectRatio(
              aspectRatio: 420 / 330,
              child: CustomPaint(
                painter: TofdRayPathPainter(
                  thicknessMm: _value(_sizingFields, 2)!,
                  pcsMm: _value(_sizingFields, 0)!,
                  upperTipDepthMm: sizingResult.upperTipDepthMm,
                  lowerTipDepthMm: sizingResult.lowerTipDepthMm,
                  flawHeightMm: sizingResult.flawHeightMm,
                  odDeadZoneMm: deadZoneResult.odDeadZoneMm,
                  idDeadZoneMm: deadZoneResult.idDeadZoneMm,
                ),
              ),
            )
          else
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Text(
                  'Enter valid values in each calculator to draw the ray paths.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: _tofdMuted),
                ),
              ),
            ),
          const SizedBox(height: 10),
          const _TofdNote(
            message: 'Schematic is illustrative and not to scale. Validate probe geometry and dead-zone assumptions before use.',
          ),
        ],
      ),
    );
  }

  Widget _focusButton(String label, double fraction) {
    return OutlinedButton(
      onPressed: () => _setFocusFraction(fraction),
      child: Text(label),
    );
  }

  Widget _field(
    String label,
    String unit,
    TextEditingController controller, {
    Key? key,
  }) {
    return _TofdNumberField(
      key: key,
      label: label,
      unit: unit,
      controller: controller,
      onChanged: _onInputChanged,
    );
  }

  _TofdMetric _metric(String label, String value) =>
      _TofdMetric(label: label, value: value);

  String _fixed(double value, int places) => value.toStringAsFixed(places);
}

class _TofdSectionCard extends StatelessWidget {
  const _TofdSectionCard({
    required this.title,
    required this.formula,
    required this.badge,
    required this.fields,
    required this.results,
    this.error,
    this.note,
    this.actions = const [],
  });

  final String title;
  final String formula;
  final String badge;
  final List<Widget> fields;
  final List<_TofdMetric> results;
  final String? error;
  final String? note;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return _TofdCard(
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
                        color: _tofdInk,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formula,
                      style: const TextStyle(color: _tofdMuted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _TofdBadge(label: badge),
            ],
          ),
          const Divider(height: 22),
          if (actions.isNotEmpty) ...[
            for (final action in actions) ...[
              action,
              const SizedBox(height: 12),
            ],
          ],
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 520 ? 2 : 1;
              const gap = 10.0;
              final width =
                  (constraints.maxWidth - gap * (columns - 1)) / columns;
              return Wrap(
                spacing: gap,
                runSpacing: 12,
                children: [
                  for (final field in fields)
                    SizedBox(width: width, child: field),
                ],
              );
            },
          ),
          if (error != null) ...[
            const SizedBox(height: 12),
            _TofdNote(message: error!, error: true),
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
                        child: _TofdMetricTile(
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
            _TofdNote(message: note!),
          ],
        ],
      ),
    );
  }
}

class _TofdMetric {
  const _TofdMetric({required this.label, required this.value});

  final String label;
  final String value;
}

class _TofdNumberField extends StatelessWidget {
  const _TofdNumberField({
    super.key,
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
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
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

class _TofdMetricTile extends StatelessWidget {
  const _TofdMetricTile({required this.label, required this.value});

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
          Text(label, style: const TextStyle(color: _tofdMuted, fontSize: 11)),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: _tofdInk,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _TofdBadge extends StatelessWidget {
  const _TofdBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(7),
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

class _TofdNote extends StatelessWidget {
  const _TofdNote({required this.message, this.error = false});

  final String message;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final foreground = error
        ? const Color(0xFF991B1B)
        : const Color(0xFF92400E);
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
            color: foreground,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: foreground, fontSize: 12, height: 1.35),
            ),
          ),
        ],
      ),
    );
  }
}

class _TofdCard extends StatelessWidget {
  const _TofdCard({required this.child});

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

class TofdRayPathPainter extends CustomPainter {
  const TofdRayPathPainter({
    required this.thicknessMm,
    required this.pcsMm,
    required this.upperTipDepthMm,
    required this.lowerTipDepthMm,
    required this.flawHeightMm,
    required this.odDeadZoneMm,
    required this.idDeadZoneMm,
  });

  final double thicknessMm;
  final double pcsMm;
  final double upperTipDepthMm;
  final double lowerTipDepthMm;
  final double flawHeightMm;
  final double odDeadZoneMm;
  final double idDeadZoneMm;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 420, size.height / 330);
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 420, 330),
      Paint()..color = const Color(0xFF0F172A),
    );

    const wall = Rect.fromLTWH(35, 64, 350, 195);
    const wallTop = 64.0;
    const wallHeight = 195.0;
    const centerX = 210.0;
    final scaleY = wallHeight / thicknessMm;
    final halfSpan = ((pcsMm / 2) * scaleY * 0.85).clamp(55.0, 135.0);
    final txX = centerX - halfSpan;
    final rxX = centerX + halfSpan;
    final odZoneHeight = (odDeadZoneMm * scaleY).clamp(0.0, wallHeight * 0.3);
    final idZoneHeight = (idDeadZoneMm * scaleY).clamp(0.0, wallHeight * 0.3);
    final upperY = (wallTop + upperTipDepthMm * scaleY).clamp(
      wallTop,
      wall.bottom,
    );
    final lowerY = (wallTop + lowerTipDepthMm * scaleY)
        .clamp(upperY + 4, wall.bottom)
        .toDouble();

    canvas.drawRRect(
      RRect.fromRectAndRadius(wall, const Radius.circular(4)),
      Paint()..color = const Color(0xFF1E293B),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(wall, const Radius.circular(4)),
      Paint()
        ..color = const Color(0xFF64748B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    canvas.drawRect(
      Rect.fromLTWH(wall.left + 1, wall.top + 1, wall.width - 2, odZoneHeight),
      Paint()..color = const Color(0x55F59E0B),
    );
    canvas.drawRect(
      Rect.fromLTWH(
        wall.left + 1,
        wall.bottom - idZoneHeight - 1,
        wall.width - 2,
        idZoneHeight,
      ),
      Paint()..color = const Color(0x55F59E0B),
    );

    _drawLine(
      canvas,
      Offset(txX, 28),
      Offset(rxX, 28),
      const Color(0xFFCBD5E1),
    );
    _drawLine(
      canvas,
      Offset(txX, 23),
      Offset(txX, 33),
      const Color(0xFFCBD5E1),
    );
    _drawLine(
      canvas,
      Offset(rxX, 23),
      Offset(rxX, 33),
      const Color(0xFFCBD5E1),
    );
    _drawText(
      canvas,
      'PCS = ${pcsMm.toStringAsFixed(1)} mm',
      Offset(centerX, 20),
      color: const Color(0xFFF8FAFC),
      fontSize: 11,
      centered: true,
    );

    _drawTransducer(canvas, txX);
    _drawTransducer(canvas, rxX);
    _drawText(
      canvas,
      'Tx',
      Offset(txX, 49),
      color: Colors.white,
      fontSize: 11,
      centered: true,
    );
    _drawText(
      canvas,
      'Rx',
      Offset(rxX, 49),
      color: Colors.white,
      fontSize: 11,
      centered: true,
    );

    _drawLine(
      canvas,
      Offset(txX, wallTop + 2),
      Offset(rxX, wallTop + 2),
      const Color(0xFF22D3EE),
      width: 2.5,
    );
    _drawPath(canvas, [
      Offset(txX, wallTop),
      Offset(centerX, upperY),
      Offset(rxX, wallTop),
    ], const Color(0xFFFBBF24));
    _drawPath(canvas, [
      Offset(txX, wallTop),
      Offset(centerX, lowerY),
      Offset(rxX, wallTop),
    ], const Color(0xFFFB7185));
    _drawPath(canvas, [
      Offset(txX, wallTop),
      Offset(centerX, wall.bottom),
      Offset(rxX, wallTop),
    ], const Color(0xFF34D399));

    _drawLine(
      canvas,
      Offset(centerX, upperY),
      Offset(centerX, lowerY),
      Colors.white,
      width: 4,
    );
    canvas.drawCircle(
      Offset(centerX, upperY),
      4,
      Paint()..color = const Color(0xFFFBBF24),
    );
    canvas.drawCircle(
      Offset(centerX, lowerY),
      4,
      Paint()..color = const Color(0xFFFB7185),
    );

    _drawText(
      canvas,
      'OD dead zone: ${odDeadZoneMm.toStringAsFixed(2)} mm',
      const Offset(43, 82),
      color: const Color(0xFFFBBF24),
      fontSize: 10,
    );
    _drawText(
      canvas,
      'ID dead zone: ${idDeadZoneMm.toStringAsFixed(2)} mm',
      const Offset(43, 251),
      color: const Color(0xFF34D399),
      fontSize: 10,
    );
    _drawText(
      canvas,
      't = ${thicknessMm.toStringAsFixed(1)} mm',
      const Offset(375, 282),
      color: const Color(0xFFCBD5E1),
      fontSize: 11,
      centered: true,
    );
    _drawText(
      canvas,
      'h = ${flawHeightMm.toStringAsFixed(2)} mm',
      Offset(centerX + 10, (upperY + lowerY) / 2 + 4),
      color: Colors.white,
      fontSize: 11,
    );
    canvas.restore();
  }

  void _drawTransducer(Canvas canvas, double centerX) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(centerX, 50), width: 36, height: 24),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFF2563EB),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(centerX, 50), width: 36, height: 24),
        const Radius.circular(4),
      ),
      Paint()
        ..color = const Color(0xFF93C5FD)
        ..style = PaintingStyle.stroke,
    );
  }

  void _drawLine(
    Canvas canvas,
    Offset start,
    Offset end,
    Color color, {
    double width = 1.5,
  }) {
    canvas.drawLine(
      start,
      end,
      Paint()
        ..color = color
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
    );
  }

  void _drawPath(Canvas canvas, List<Offset> points, Color color) {
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );
  }

  void _drawText(
    Canvas canvas,
    String text,
    Offset position, {
    required Color color,
    required double fontSize,
    bool centered = false,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
      textAlign: centered ? TextAlign.center : TextAlign.left,
      maxLines: 1,
    )..layout(maxWidth: 340);
    painter.paint(
      canvas,
      Offset(
        centered ? position.dx - painter.width / 2 : position.dx,
        position.dy,
      ),
    );
  }

  @override
  bool shouldRepaint(TofdRayPathPainter oldDelegate) =>
      thicknessMm != oldDelegate.thicknessMm ||
      pcsMm != oldDelegate.pcsMm ||
      upperTipDepthMm != oldDelegate.upperTipDepthMm ||
      lowerTipDepthMm != oldDelegate.lowerTipDepthMm ||
      flawHeightMm != oldDelegate.flawHeightMm ||
      odDeadZoneMm != oldDelegate.odDeadZoneMm ||
      idDeadZoneMm != oldDelegate.idDeadZoneMm;
}
