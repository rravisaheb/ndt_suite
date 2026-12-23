import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ndt_suite/features/flaw_acceptance/domain/flaw_acceptance_evaluator.dart';
import 'package:ndt_suite/features/validation_block/domain/validation_block_designer.dart';
import 'package:ndt_suite/features/validation_block/presentation/validation_block_drawing.dart';
import 'package:ndt_suite/shared/presentation/mobile_workflow_frame.dart';

const _cadInk = Color(0xFF0F172A);
const _cadMuted = Color(0xFF475569);

class ValidationBlockDesignerScreen extends StatefulWidget {
  const ValidationBlockDesignerScreen({super.key});

  @override
  State<ValidationBlockDesignerScreen> createState() =>
      _ValidationBlockDesignerScreenState();
}

class _ValidationBlockDesignerScreenState
    extends State<ValidationBlockDesignerScreen> {
  final _designer = const ValidationBlockDesigner();
  final _sheetKey = GlobalKey();
  final _thickness = TextEditingController(text: '40');
  final _length = TextEditingController(text: '400');
  final _width = TextEditingController(text: '300');
  final _pipeOd = TextEditingController(text: '273.1');
  final _leftMargin = TextEditingController(text: '50');
  final _rightMargin = TextEditingController(text: '50');
  final _uniformSpacing = TextEditingController(text: '44');
  final _rootGap = TextEditingController(text: '3.0');
  final _rootFace = TextEditingController(text: '2.0');
  final _hotPassHeight = TextEditingController(text: '4.0');
  final _symHotPassAngle = TextEditingController(text: '37.5');
  final _symFillAngle = TextEditingController(text: '20.0');
  final _leftHotPassAngle = TextEditingController(text: '35.0');
  final _rightHotPassAngle = TextEditingController(text: '25.0');
  final _leftFillAngle = TextEditingController(text: '20.0');
  final _rightFillAngle = TextEditingController(text: '10.0');
  final _capHeight = TextEditingController(text: '2.0');
  final _idPenetration = TextEditingController(text: '1.0');
  final _blockId = TextEditingController(text: 'VB-PAUT-TOFD-01');
  final _drawingNumber = TextEditingController(text: 'PAUT-VB-2026-001');
  final _material = TextEditingController(text: 'SA-516 Gr.70 (P-No.1)');
  final _preparedBy = TextEditingController();

  late final List<_FlawDraft> _oneSideFlaws = _defaultOneSideFlaws();
  late final List<_FlawDraft> _twoSideFlaws = _defaultTwoSideFlaws();
  FlawEvaluationMode _code = FlawEvaluationMode.div2;
  ValidationBlockGeometry _geometry = ValidationBlockGeometry.flatPlate;
  ValidationBlockAccess _access = ValidationBlockAccess.oneSide;
  ValidationBlockGrooveSymmetry _symmetry =
      ValidationBlockGrooveSymmetry.symmetric;
  int _flawScalePercent = 100;
  int _mobileStep = 0;
  int _mobileFlawIndex = 0;
  late ValidationBlockCalculation _calculation;

  List<_FlawDraft> get _currentFlaws =>
      _access == ValidationBlockAccess.oneSide ? _oneSideFlaws : _twoSideFlaws;

  @override
  void initState() {
    super.initState();
    _recalculate();
  }

  @override
  void dispose() {
    for (final controller in [
      _thickness,
      _length,
      _width,
      _pipeOd,
      _leftMargin,
      _rightMargin,
      _uniformSpacing,
      _rootGap,
      _rootFace,
      _hotPassHeight,
      _symHotPassAngle,
      _symFillAngle,
      _leftHotPassAngle,
      _rightHotPassAngle,
      _leftFillAngle,
      _rightFillAngle,
      _capHeight,
      _idPenetration,
      _blockId,
      _drawingNumber,
      _material,
      _preparedBy,
      ..._oneSideFlaws.expand((flaw) => flaw.controllers),
      ..._twoSideFlaws.expand((flaw) => flaw.controllers),
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  double _number(TextEditingController controller) =>
      double.tryParse(controller.text) ?? double.nan;

  ValidationBlockInput _input() => ValidationBlockInput(
    code: _code,
    geometry: _geometry,
    access: _access,
    thicknessMm: _number(_thickness),
    lengthMm: _number(_length),
    widthMm: _number(_width),
    pipeOutsideDiameterMm: _number(_pipeOd),
    flawScalePercent: _flawScalePercent,
    leftMarginMm: _number(_leftMargin),
    rightMarginMm: _number(_rightMargin),
    groove: ValidationBlockGrooveInput(
      symmetry: _symmetry,
      rootGapMm: _number(_rootGap),
      rootFaceHeightMm: _number(_rootFace),
      hotPassHeightMm: _number(_hotPassHeight),
      symmetricHotPassAngleDegrees: _number(_symHotPassAngle),
      symmetricFillAngleDegrees: _number(_symFillAngle),
      leftHotPassAngleDegrees: _number(_leftHotPassAngle),
      rightHotPassAngleDegrees: _number(_rightHotPassAngle),
      leftFillAngleDegrees: _number(_leftFillAngle),
      rightFillAngleDegrees: _number(_rightFillAngle),
      capHeightMm: _number(_capHeight),
      idPenetrationMm: _number(_idPenetration),
    ),
    flaws: _currentFlaws.map((flaw) => flaw.toInput()).toList(),
  );

  void _recalculate() {
    _calculation = _designer.evaluate(_input());
  }

  void _changed(VoidCallback change) {
    setState(() {
      change();
      _recalculate();
    });
  }

  void _applyUniformSpacing() {
    final spacing = mathMax(5, _number(_uniformSpacing));
    _changed(() {
      for (var index = 0; index < _currentFlaws.length - 1; index++) {
        _currentFlaws[index].spacingAfter.text = spacing.toStringAsFixed(0);
      }
    });
  }

  void _addFlaw() {
    final flaws = _currentFlaws;
    final ids = flaws.map((flaw) => flaw.id).toSet();
    var next = flaws.length + 1;
    while (ids.contains('D$next')) {
      next++;
    }
    _changed(() {
      flaws.add(
        _FlawDraft(
          id: 'D$next',
          active: true,
          type: ValidationBlockFlawType.subsurface,
          side: ValidationBlockGrooveSide.centerline,
          depth: _number(_thickness) / 2,
          spacing: 44,
        ),
      );
      _mobileFlawIndex = flaws.length - 1;
    });
  }

  void _removeFlaw(int index) {
    if (_currentFlaws.length <= 1) return;
    final flaws = _currentFlaws;
    final removed = flaws[index];
    _changed(() {
      flaws.removeAt(index);
      _mobileFlawIndex = _mobileFlawIndex.clamp(0, flaws.length - 1);
    });
    for (final controller in removed.controllers) {
      controller.dispose();
    }
  }

  void _autoFit() {
    _recalculate();
    final design = _calculation.design;
    if (design == null) return;
    _changed(() {
      _length.text = design.autoFitLengthMm.toStringAsFixed(0);
      _width.text = design.autoFitWidthMm.toStringAsFixed(0);
    });
  }

  void _setAccess(ValidationBlockAccess access) {
    _changed(() {
      _access = access;
      _mobileFlawIndex = 0;
      _blockId.text = access == ValidationBlockAccess.oneSide
          ? 'VB-PAUT-TOFD-01'
          : 'VB-PAUT-TOFD-02';
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 700) {
          return _buildMobileLayout();
        }
        final wide =
            constraints.maxWidth >= 1180 && constraints.maxHeight > 620;
        if (wide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 420,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 8, 16),
                  child: _buildControls(),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 16, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildHeader(),
                      const SizedBox(height: 12),
                      Expanded(child: _buildDrawingPane(fillAvailable: true)),
                    ],
                  ),
                ),
              ),
            ],
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 14),
                  _buildControls(),
                  const SizedBox(height: 16),
                  _buildDrawingPane(fillAvailable: false),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildMobileLayout() {
    final Widget section = switch (_mobileStep) {
      0 => _buildBlockCard(),
      1 => _buildGrooveCard(),
      2 => _buildFlawCard(mobile: true),
      3 => _buildMetadataCard(),
      _ => _buildDrawingPane(fillAvailable: false),
    };

    return MobileWorkflowFrame(
      title: 'Validation Block CAD',
      subtitle: 'Edit one drawing section at a time, then review the sketch.',
      steps: const ['Block', 'Groove', 'Reflectors', 'Title block', 'Drawing'],
      selectedStep: _mobileStep,
      onStepSelected: (index) => setState(() => _mobileStep = index),
      content: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [section],
        ),
      ),
    );
  }

  Widget _buildHeader() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Validation Block CAD Sketch',
        style: Theme.of(context).textTheme.headlineSmall
            ?.copyWith(color: _cadInk, fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 5),
      const Text(
        'Adjust block, weld, and reflector inputs to update the drawing.',
        style: TextStyle(color: _cadMuted),
      ),
    ],
  );

  Widget _buildControls() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _buildBlockCard(),
      const SizedBox(height: 12),
      _buildGrooveCard(),
      const SizedBox(height: 12),
      _buildFlawCard(),
      const SizedBox(height: 12),
      _buildMetadataCard(),
    ],
  );

  Widget _buildBlockCard() => _cadCard(
    title: '1. Validation Block & Access Mode',
    subtitle: 'Choose access mode, then add or remove reflectors as needed.',
    trailing: TextButton.icon(
      onPressed: _autoFit,
      icon: const Icon(Icons.fit_screen, size: 18),
      label: const Text('Auto-fit'),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _choiceButtons<ValidationBlockAccess>(
          options: const [
            (ValidationBlockAccess.oneSide, 'One-side access'),
            (ValidationBlockAccess.twoSide, 'Two-side access'),
          ],
          selected: _access,
          onSelected: _setAccess,
        ),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, constraints) => Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              SizedBox(
                width: (constraints.maxWidth - 10) / 2,
                child: _enumField<FlawEvaluationMode>(
                  label: 'Governing code',
                  value: _code,
                  values: const [
                    FlawEvaluationMode.b31_1,
                    FlawEvaluationMode.b31_3,
                    FlawEvaluationMode.div2,
                    FlawEvaluationMode.api650,
                  ],
                  labelFor: (value) => switch (value) {
                    FlawEvaluationMode.b31_1 => 'ASME B31.1 App. O',
                    FlawEvaluationMode.b31_3 => 'ASME B31.3 App. R',
                    FlawEvaluationMode.div2 => 'ASME Section VIII Div. 2',
                    FlawEvaluationMode.api650 => 'API 650 Annex U',
                  },
                  onChanged: (value) => _changed(() => _code = value ?? _code),
                ),
              ),
              SizedBox(
                width: (constraints.maxWidth - 10) / 2,
                child: _enumField<ValidationBlockGeometry>(
                  label: 'Block geometry',
                  value: _geometry,
                  values: const [
                    ValidationBlockGeometry.flatPlate,
                    ValidationBlockGeometry.pipe,
                  ],
                  labelFor: (value) =>
                      value == ValidationBlockGeometry.flatPlate
                      ? 'Flat plate butt weld'
                      : 'Curved pipe butt weld',
                  onChanged: (value) =>
                      _changed(() => _geometry = value ?? _geometry),
                ),
              ),
            ],
          ),
        ),
        if (_geometry == ValidationBlockGeometry.pipe) ...[
          const SizedBox(height: 10),
          _numberField('Pipe outside diameter OD', 'mm', _pipeOd),
        ],
        const SizedBox(height: 10),
        _fieldGrid([
          _numberField('Thickness T', 'mm', _thickness),
          _numberField('Length L', 'mm', _length),
          _numberField('Width W', 'mm', _width),
        ]),
        const SizedBox(height: 8),
        _qualificationNote(),
        const Divider(height: 24),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Reflector size scale',
                style: TextStyle(
                  color: _cadInk,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              '$_flawScalePercent%',
              style: const TextStyle(
                color: _cadInk,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        Slider(
          value: _flawScalePercent.toDouble(),
          min: 40,
          max: 100,
          divisions: 12,
          label: '$_flawScalePercent%',
          onChanged: (value) =>
              _changed(() => _flawScalePercent = value.round()),
        ),
        Wrap(
          spacing: 8,
          children: [
            for (final scale in [100, 80, 60, 50])
              ChoiceChip(
                label: Text('$scale%'),
                selected: _flawScalePercent == scale,
                onSelected: (_) => _changed(() => _flawScalePercent = scale),
              ),
          ],
        ),
      ],
    ),
  );

  Widget _qualificationNote() {
    final qualification = _calculation.design?.qualification;
    if (qualification == null) return const SizedBox.shrink();
    return _CadMessage(
      message:
          'Blueprint prototype qualification: '
          '${qualification.minimumThicknessMm.toStringAsFixed(1)}–'
          '${qualification.maximumThicknessMm.toStringAsFixed(1)} mm '
          '(T ± 13 mm). Calibration SDH: PAUT Ø'
          '${qualification.pautSdhDiameterMm.toStringAsFixed(1)} mm; TOFD Ø'
          '${qualification.tofdSdhDiameterMm.toStringAsFixed(1)} mm.',
      error: false,
    );
  }

  Widget _buildGrooveCard() {
    final groove = _calculation.design?.groove;
    return _cadCard(
      title: '2. Custom Weld Groove Design',
      subtitle: 'Compound root, hot-pass, and fill bevels',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _choiceButtons<ValidationBlockGrooveSymmetry>(
            options: const [
              (ValidationBlockGrooveSymmetry.symmetric, 'Symmetrical'),
              (ValidationBlockGrooveSymmetry.asymmetric, 'Asymmetrical'),
            ],
            selected: _symmetry,
            onSelected: (value) => _changed(() => _symmetry = value),
          ),
          const SizedBox(height: 10),
          _fieldGrid([
            _numberField('Root gap g', 'mm', _rootGap),
            _numberField('Root face height', 'mm', _rootFace),
            _numberField('Hot-pass height', 'mm', _hotPassHeight),
            _numberField('OD cap height', 'mm', _capHeight),
            _numberField('ID root penetration', 'mm', _idPenetration),
          ]),
          const SizedBox(height: 8),
          if (_symmetry == ValidationBlockGrooveSymmetry.symmetric)
            _fieldGrid([
              _numberField('Hot-pass angle', 'deg', _symHotPassAngle),
              _numberField('Fill angle', 'deg', _symFillAngle),
            ])
          else
            _fieldGrid([
              _numberField('Left / near HP angle', 'deg', _leftHotPassAngle),
              _numberField('Right / far HP angle', 'deg', _rightHotPassAngle),
              _numberField('Left / near fill angle', 'deg', _leftFillAngle),
              _numberField('Right / far fill angle', 'deg', _rightFillAngle),
            ]),
          if (groove?.warning case final warning?) ...[
            const SizedBox(height: 10),
            _CadMessage(message: warning, error: true),
          ],
          if (groove != null) ...[
            const Divider(height: 22),
            _fieldGrid([
              _CadMetric(
                label: 'Fill height',
                value: '${groove.fillHeightMm.toStringAsFixed(1)} mm',
              ),
              _CadMetric(
                label: 'OD groove width',
                value: '${groove.odWidthMm.toStringAsFixed(1)} mm',
              ),
              _CadMetric(
                label: 'HP / fill included',
                value:
                    '${(groove.leftHotPassAngleDegrees + groove.rightHotPassAngleDegrees).toStringAsFixed(1)}° / '
                    '${(groove.leftFillAngleDegrees + groove.rightFillAngleDegrees).toStringAsFixed(1)}°',
              ),
            ]),
          ],
        ],
      ),
    );
  }

  Widget _buildFlawCard({bool mobile = false}) {
    final design = _calculation.design;
    final selectedFlawIndex = _mobileFlawIndex
        .clamp(0, _currentFlaws.length - 1)
        .toInt();
    return _cadCard(
      title: '3. Reflector Spacing & Depths',
      subtitle: 'Edit each reflector’s type, side, spacing, and depth',
      trailing: SizedBox(
        width: 84,
        child: TextField(
          controller: _uniformSpacing,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [_decimalFormatter],
          decoration: const InputDecoration(
            labelText: 'Set spacing',
            suffixText: 'mm',
            isDense: true,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (mobile) ...[
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (var index = 0; index < _currentFlaws.length; index++)
                  ChoiceChip(
                    label: Text(_currentFlaws[index].id),
                    selected: selectedFlawIndex == index,
                    onSelected: (_) => setState(() => _mobileFlawIndex = index),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
            const SizedBox(height: 8),
          ],
          OutlinedButton.icon(
            onPressed: _applyUniformSpacing,
            icon: const Icon(Icons.space_bar),
            label: const Text('Apply spacing to all'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _addFlaw,
            icon: const Icon(Icons.add),
            label: const Text('Add reflector'),
          ),
          const SizedBox(height: 8),
          _fieldGrid([
            _numberField('Left edge margin', 'mm', _leftMargin),
            _numberField('Right edge margin', 'mm', _rightMargin),
          ]),
          const SizedBox(height: 8),
          if (mobile)
            _buildFlawEditor(
              _currentFlaws[selectedFlawIndex],
              selectedFlawIndex,
            )
          else
            for (var index = 0; index < _currentFlaws.length; index++)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _buildFlawEditor(_currentFlaws[index], index),
              ),
          if (design != null)
            _CadMessage(
              message: design.lengthFits
                  ? 'Block length fits: L = ${_number(_length).toStringAsFixed(0)} mm; required Lmin = ${design.minimumRequiredLengthMm.toStringAsFixed(1)} mm.'
                  : 'Length alert: L = ${_number(_length).toStringAsFixed(0)} mm is below required Lmin = ${design.minimumRequiredLengthMm.toStringAsFixed(1)} mm. Use Auto-fit or increase length.',
              error: !design.lengthFits,
            ),
        ],
      ),
    );
  }

  Widget _buildFlawEditor(_FlawDraft flaw, int index) => _CadInset(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Checkbox(
              value: flaw.active,
              onChanged: (value) =>
                  _changed(() => flaw.active = value ?? false),
            ),
            Text(
              flaw.id,
              style: const TextStyle(
                color: _cadInk,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                flaw.type.name.toUpperCase(),
                style: const TextStyle(
                  color: _cadMuted,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            IconButton(
              tooltip: 'Remove ${flaw.id}',
              onPressed: _currentFlaws.length > 1
                  ? () => _removeFlaw(index)
                  : null,
              icon: const Icon(Icons.delete_outline),
            ),
          ],
        ),
        _fieldGrid([
          _enumField<ValidationBlockFlawType>(
            label: 'Flaw type',
            value: flaw.type,
            values: const [
              ValidationBlockFlawType.od,
              ValidationBlockFlawType.subsurface,
              ValidationBlockFlawType.id,
            ],
            labelFor: (value) => switch (value) {
              ValidationBlockFlawType.od => 'OD surface',
              ValidationBlockFlawType.subsurface => 'Subsurface',
              ValidationBlockFlawType.id => 'ID surface',
            },
            onChanged: (value) =>
                _changed(() => flaw.type = value ?? flaw.type),
          ),
          _enumField<ValidationBlockGrooveSide>(
            label: 'Groove side',
            value: flaw.side,
            values: const [
              ValidationBlockGrooveSide.near,
              ValidationBlockGrooveSide.centerline,
              ValidationBlockGrooveSide.far,
            ],
            labelFor: (value) => switch (value) {
              ValidationBlockGrooveSide.near => 'Near / scan side',
              ValidationBlockGrooveSide.centerline => 'Centerline',
              ValidationBlockGrooveSide.far => 'Far side',
            },
            onChanged: (value) =>
                _changed(() => flaw.side = value ?? flaw.side),
          ),
          if (flaw.type == ValidationBlockFlawType.subsurface)
            _numberField('Depth from OD Z', 'mm', flaw.subsurfaceDepth),
          if (index < _currentFlaws.length - 1)
            _numberField('Spacing after', 'mm', flaw.spacingAfter),
        ]),
        if (flaw.type == ValidationBlockFlawType.subsurface &&
            index < (_calculation.design?.placedFlaws.length ?? 0)) ...[
          const SizedBox(height: 6),
          _subsurfaceStatus(flaw.id),
        ],
      ],
    ),
  );

  Widget _subsurfaceStatus(String id) {
    final placedFlaws = _calculation.design?.placedFlaws ?? const [];
    ValidationBlockPlacedFlaw? flaw;
    for (final candidate in placedFlaws) {
      if (candidate.id == id) {
        flaw = candidate;
        break;
      }
    }
    if (flaw == null) return const SizedBox.shrink();
    return Text(
      flaw.ligamentIsValid
          ? 'Ligaments: OD ${flaw.odLigamentMm.toStringAsFixed(1)} / ID ${flaw.idLigamentMm.toStringAsFixed(1)} mm — prototype check OK'
          : 'Ligament proximity warning: OD ${flaw.odLigamentMm.toStringAsFixed(1)} / ID ${flaw.idLigamentMm.toStringAsFixed(1)} mm',
      style: TextStyle(
        color: flaw.ligamentIsValid
            ? const Color(0xFF166534)
            : const Color(0xFF991B1B),
        fontSize: 10,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  Widget _buildMetadataCard() => _cadCard(
    title: '4. Drawing Title Block',
    subtitle: 'These fields appear on the generated sheet.',
    child: _fieldGrid([
      _textField('Block ID', _blockId),
      _textField('Drawing number', _drawingNumber),
      _textField('Material specification', _material),
      _textField('Prepared by', _preparedBy),
    ]),
  );

  Widget _buildDrawingPane({required bool fillAvailable}) {
    final design = _calculation.design;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Icon(Icons.description_outlined, size: 16, color: _cadMuted),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                '4-view draft drawing — not for fabrication',
                style: TextStyle(color: _cadInk, fontWeight: FontWeight.w800),
              ),
            ),
            IconButton(
              tooltip: 'Auto-fit block size',
              onPressed: _autoFit,
              icon: const Icon(Icons.fit_screen),
            ),
          ],
        ),
        if (design == null)
          if (fillAvailable)
            Expanded(
              child: Center(
                child: _CadMessage(
                  message:
                      _calculation.error ??
                      'Correct the inputs to draw the block.',
                  error: true,
                ),
              ),
            )
          else
            SizedBox(
              height: 220,
              child: Center(
                child: _CadMessage(
                  message:
                      _calculation.error ??
                      'Correct the inputs to draw the block.',
                  error: true,
                ),
              ),
            )
        else if (fillAvailable)
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: _buildSheet(
                    design,
                    mathMax(780, constraints.maxWidth),
                  ),
                ),
              ),
            ),
          )
        else
          SizedBox(
            height: 604,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: _buildSheet(design, 780),
            ),
          ),
      ],
    );
  }

  Widget _buildSheet(ValidationBlockDesign design, double width) => SizedBox(
    width: width,
    child: AspectRatio(
      aspectRatio: 1240 / 960,
      child: RepaintBoundary(
        key: _sheetKey,
        child: CustomPaint(
          painter: ValidationBlockDrawingPainter(
            design: design,
            input: _input(),
            blockId: _blockId.text,
            drawingNumber: _drawingNumber.text,
            materialSpecification: _material.text,
            preparedBy: _preparedBy.text,
          ),
          child: const SizedBox.expand(),
        ),
      ),
    ),
  );

  Widget _fieldGrid(List<Widget> children) => LayoutBuilder(
    builder: (context, constraints) {
      final columns = constraints.maxWidth >= 640
          ? 3
          : constraints.maxWidth >= 360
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

  Widget _numberField(
    String label,
    String unit,
    TextEditingController controller,
  ) => TextField(
    controller: controller,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    inputFormatters: [_decimalFormatter],
    onChanged: (_) => _changed(() {}),
    decoration: InputDecoration(
      labelText: label,
      suffixText: unit,
      isDense: true,
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(9)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(9),
        borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
      ),
    ),
  );

  Widget _textField(String label, TextEditingController controller) =>
      TextField(
        controller: controller,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          labelText: label,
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
        DropdownMenuItem<T>(
          value: option,
          child: Text(
            labelFor(option),
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ),
    ],
    onChanged: onChanged,
  );

  Widget _choiceButtons<T>({
    required List<(T, String)> options,
    required T selected,
    required ValueChanged<T> onSelected,
  }) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final (value, label) in options)
        ChoiceChip(
          label: Text(label),
          selected: value == selected,
          onSelected: (_) => onSelected(value),
        ),
    ],
  );
}

class _FlawDraft {
  _FlawDraft({
    required this.id,
    required this.active,
    required this.type,
    required this.side,
    required double depth,
    required double spacing,
  }) : subsurfaceDepth = TextEditingController(text: depth.toString()),
       spacingAfter = TextEditingController(text: spacing.toString());

  final String id;
  bool active;
  ValidationBlockFlawType type;
  ValidationBlockGrooveSide side;
  final TextEditingController subsurfaceDepth;
  final TextEditingController spacingAfter;

  List<TextEditingController> get controllers => [
    subsurfaceDepth,
    spacingAfter,
  ];

  ValidationBlockFlawInput toInput() => ValidationBlockFlawInput(
    id: id,
    active: active,
    type: type,
    side: side,
    subsurfaceDepthMm: double.tryParse(subsurfaceDepth.text) ?? double.nan,
    spacingAfterMm: double.tryParse(spacingAfter.text) ?? double.nan,
  );
}

List<_FlawDraft> _defaultOneSideFlaws() => [
  _FlawDraft(
    id: 'D1',
    active: true,
    type: ValidationBlockFlawType.od,
    side: ValidationBlockGrooveSide.near,
    depth: 8,
    spacing: 44,
  ),
  _FlawDraft(
    id: 'D2',
    active: true,
    type: ValidationBlockFlawType.od,
    side: ValidationBlockGrooveSide.far,
    depth: 8,
    spacing: 44,
  ),
  _FlawDraft(
    id: 'D3',
    active: true,
    type: ValidationBlockFlawType.subsurface,
    side: ValidationBlockGrooveSide.near,
    depth: 8,
    spacing: 44,
  ),
  _FlawDraft(
    id: 'D4',
    active: true,
    type: ValidationBlockFlawType.subsurface,
    side: ValidationBlockGrooveSide.far,
    depth: 13,
    spacing: 44,
  ),
  _FlawDraft(
    id: 'D5',
    active: true,
    type: ValidationBlockFlawType.id,
    side: ValidationBlockGrooveSide.near,
    depth: 8,
    spacing: 44,
  ),
  _FlawDraft(
    id: 'D6',
    active: true,
    type: ValidationBlockFlawType.id,
    side: ValidationBlockGrooveSide.far,
    depth: 8,
    spacing: 0,
  ),
];

List<_FlawDraft> _defaultTwoSideFlaws() => [
  _FlawDraft(
    id: 'D1',
    active: true,
    type: ValidationBlockFlawType.od,
    side: ValidationBlockGrooveSide.near,
    depth: 10,
    spacing: 60,
  ),
  _FlawDraft(
    id: 'D2',
    active: true,
    type: ValidationBlockFlawType.subsurface,
    side: ValidationBlockGrooveSide.centerline,
    depth: 10.5,
    spacing: 60,
  ),
  _FlawDraft(
    id: 'D3',
    active: true,
    type: ValidationBlockFlawType.id,
    side: ValidationBlockGrooveSide.far,
    depth: 10,
    spacing: 0,
  ),
];

Widget _cadCard({
  required String title,
  required Widget child,
  String? subtitle,
  Widget? trailing,
}) => Card(
  elevation: 0,
  color: Colors.white,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(14),
    side: const BorderSide(color: Color(0xFFE2E8F0)),
  ),
  child: Padding(
    padding: const EdgeInsets.all(14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: _cadInk,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: const TextStyle(color: _cadMuted, fontSize: 11),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...[const SizedBox(width: 8), trailing],
          ],
        ),
        const Divider(height: 20),
        child,
      ],
    ),
  ),
);

class _CadMetric extends StatelessWidget {
  const _CadMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 54),
    padding: const EdgeInsets.all(8),
    decoration: BoxDecoration(
      color: const Color(0xFFF8FAFC),
      borderRadius: BorderRadius.circular(9),
      border: Border.all(color: const Color(0xFFE2E8F0)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(label, style: const TextStyle(color: _cadMuted, fontSize: 9)),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: _cadInk,
            fontSize: 11,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    ),
  );
}

class _CadMessage extends StatelessWidget {
  const _CadMessage({required this.message, required this.error});

  final String message;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final color = error ? const Color(0xFF991B1B) : const Color(0xFF78350F);
    final background = error
        ? const Color(0xFFFEF2F2)
        : const Color(0xFFFFFBEB);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: error ? const Color(0xFFFCA5A5) : const Color(0xFFFDE68A),
        ),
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
              style: TextStyle(
                color: color,
                fontSize: 11,
                height: 1.35,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CadInset extends StatelessWidget {
  const _CadInset({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(9),
    decoration: BoxDecoration(
      color: const Color(0xFFF8FAFC),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: const Color(0xFFE2E8F0)),
    ),
    child: child,
  );
}

final _decimalFormatter = FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'));

double mathMax(double min, double value) =>
    value.isFinite ? value.clamp(min, double.infinity).toDouble() : min;
