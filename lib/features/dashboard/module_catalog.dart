import 'package:material_ui/material_ui.dart';

class ModuleDefinition {
  const ModuleDefinition({
    required this.title,
    required this.shortTitle,
    required this.description,
    required this.icon,
    required this.plannedFeatures,
    required this.plannedInputs,
    required this.plannedOutputs,
  });

  final String title;
  final String shortTitle;
  final String description;
  final IconData icon;
  final List<String> plannedFeatures;
  final List<String> plannedInputs;
  final List<String> plannedOutputs;
}

const moduleCatalog = <ModuleDefinition>[
  ModuleDefinition(
    title: 'Flaw Acceptance',
    shortTitle: 'Flaw',
    description: 'Enter flaw measurements and review the evaluation output.',
    icon: Icons.rule_folder_outlined,
    plannedFeatures: [
      'Four distinct blueprint prototype methods',
      'Single-flaw evaluation with thickness and cladding inputs',
      'Pairwise flaw grouping and aligned-planar check',
    ],
    plannedInputs: [
      't₁ and optional dissimilar-side t₂',
      'Length, height, and nearest-surface ligament',
      'Cladding and interpolation mode',
    ],
    plannedOutputs: [
      'Flaw classification',
      'Clause, limits, and prototype result',
      'Combined or separate pair decision',
    ],
  ),
  ModuleDefinition(
    title: 'UT Calculators',
    shortTitle: 'UT',
    description: 'Edit conventional ultrasonic testing inputs and inspect live prototype calculations.',
    icon: Icons.graphic_eq_outlined,
    plannedFeatures: [
      'Live Snell refraction and critical-angle calculations',
      'Editable wavelength, near-field, and beam-spread inputs',
      'Skip distance, curved-pipe depth, V-path, and gain tools',
    ],
    plannedInputs: [
      'Material and wedge velocities',
      'Probe, frequency, angle, and depth',
      'Thickness and calibration measurements',
    ],
    plannedOutputs: [
      'Angles and acoustic distances',
      'Beam and near-field estimates',
      'Measurement summaries and warnings',
    ],
  ),
  ModuleDefinition(
    title: 'PAUT Calculators',
    shortTitle: 'PAUT',
    description: 'Edit phased-array probe, focusing, grating-lobe, and scan-planning inputs.',
    icon: Icons.tune_outlined,
    plannedFeatures: [
      'Live active-aperture and dead-element check',
      'Effective near-field and focal-width estimates',
      'Grating-lobe pitch and encoder scan planning',
    ],
    plannedInputs: [
      'Array elements, pitch, and dimensions',
      'Frequency, velocity, and focus depth',
      'Scan setup and encoder parameters',
    ],
    plannedOutputs: [
      'Aperture and focus summaries',
      'Scan parameter estimates',
      'Warnings with supporting assumptions',
    ],
  ),
  ModuleDefinition(
    title: 'TOFD Calculators',
    shortTitle: 'TOFD',
    description: 'Edit time-of-flight diffraction setup values and inspect live sizing estimates.',
    icon: Icons.waves_outlined,
    plannedFeatures: [
      'Probe center separation planning with focus presets',
      'Upper/lower tip depth and flaw-height estimates',
      'OD/ID dead-zone estimates and ray-path schematic',
    ],
    plannedInputs: [
      'Probe separation and wall thickness',
      'Velocity and measured transit times',
      'Probe and setup parameters',
    ],
    plannedOutputs: [
      'Setup distance summaries',
      'Depth and height estimates',
      'Ray-path and dead-zone views',
    ],
  ),
  ModuleDefinition(
    title: 'Validation Block Designer',
    shortTitle: 'Block CAD',
    description: 'Edit validation-block geometry and reflector details in a live four-view CAD-style sketch.',
    icon: Icons.architecture_outlined,
    plannedFeatures: [
      'Live plate/pipe geometry and weld groove sketch',
      'Add/remove reflector positions and depth checks',
      'Prototype qualification range and draft title block',
    ],
    plannedInputs: [
      'Block geometry, material, and access',
      'Groove and weld dimensions',
      'Reflector positions and drawing metadata',
    ],
    plannedOutputs: [
      'Dimensioned drawing views',
      'Geometry review warnings',
      'Draft status and calibration dimensions',
    ],
  ),
  ModuleDefinition(
    title: 'Code Reference Tables',
    shortTitle: 'References',
    description:
        'Browse the reference tables and behavior copied from blueprint 2.',
    icon: Icons.table_chart_outlined,
    plannedFeatures: [
      'Acceptance code matrix',
      'Division 2, B31.1, and B31.3 reference tables',
      'API 650 table and pairwise grouping summary',
    ],
    plannedInputs: [],
    plannedOutputs: [
      'Read-only prototype reference data',
      'Thickness ranges and grouping summaries',
    ],
  ),
];
