import 'package:material_ui/material_ui.dart';

const _referenceSections = <_ReferenceSection>[
  _ReferenceSection(
    title: 'Acceptance code matrix',
    headers: ['Code / clause', 'Thickness', 'Proximity', 'Grouping summary'],
    rows: [
      [
        'ASME VIII Div. 2',
        't ≥ 6 mm',
        'S ≤ 0.5H',
        'ΔY ≤ 13; ΔX/ΔZ by d; aligned-depth check',
      ],
      ['ASME B31.3 App. R', '25.4–300 mm', 'S ≤ 0.5H', 'ΔY ≤ min(12.7, 0.5Tw)'],
      ['ASME B31.1 App. O', 't ≤ 300 mm', 'S ≤ 0.5H', 'ΔY ≤ min(13, 0.5t)'],
      [
        'API 650 Annex U',
        '6–<44 mm',
        'S ≤ 0.5H',
        'ΔY ≤ 13; ΔX/ΔZ by flaw dimensions',
      ],
    ],
  ),
  _ReferenceSection(
    title: 'Division 2 — Tables 7.8 and 7.9',
    headers: [
      'Thickness',
      'Surface a limit',
      'Subsurface a limit',
      'Max length',
    ],
    rows: [
      ['6 mm', '0.95 mm', '0.48 mm', '6.4 mm'],
      ['10 mm', '1.04 mm', '0.52 mm', '6.4 mm'],
      ['13 mm', '1.13 mm', '0.57 mm', '6.4 mm'],
      ['13–<25 mm', 'a/t ≤ 0.087', 'a/t ≤ 0.143', '6.4 mm'],
    ],
  ),
  _ReferenceSection(
    title: 'Division 2 — Tables 7.10 and 7.11',
    headers: [
      'a/ℓ',
      '7.10 surface 25–64',
      '7.10 sub 25–64',
      '7.10 surface 100–300',
      '7.10 sub 100–300',
      '7.11 surface ≥400',
      '7.11 sub ≥400',
    ],
    rows: [
      ['0.00', '0.031', '0.034', '0.019', '0.020', '5.8 mm', '6.1 mm'],
      ['0.05', '0.033', '0.038', '0.020', '0.022', '6.1 mm', '6.7 mm'],
      ['0.10', '0.036', '0.043', '0.022', '0.025', '6.7 mm', '7.6 mm'],
      ['0.15', '0.041', '0.054', '0.025', '0.029', '7.6 mm', '8.8 mm'],
      ['0.20', '0.047', '0.066', '0.028', '0.034', '8.5 mm', '10.1 mm'],
      ['0.25', '0.055', '0.078', '0.033', '0.040', '10.1 mm', '11.6 mm'],
      ['0.30', '0.064', '0.090', '0.038', '0.047', '11.6 mm', '13.4 mm'],
      ['0.35', '0.074', '0.103', '0.044', '0.054', '13.4 mm', '15.5 mm'],
      ['0.40', '0.083', '0.116', '0.050', '0.061', '15.2 mm', '17.7 mm'],
      ['0.45', '0.085', '0.129', '0.051', '0.069', '15.5 mm', '20.4 mm'],
      ['0.50', '0.087', '0.143', '0.052', '0.076', '15.8 mm', '23.2 mm'],
    ],
  ),
  _ReferenceSection(
    title: 'B31.3 — Table R308-1 surface',
    headers: ['H/ℓ', '25–65 mm', '100–300 mm'],
    rows: [
      ['0.00', '0.031', '0.019'],
      ['0.05', '0.033', '0.020'],
      ['0.10', '0.036', '0.022'],
      ['0.15', '0.041', '0.025'],
      ['0.20', '0.047', '0.028'],
      ['0.25', '0.055', '0.033'],
      ['0.30', '0.064', '0.038'],
      ['0.35', '0.074', '0.044'],
      ['0.40', '0.083', '0.050'],
      ['0.45', '0.085', '0.051'],
      ['0.50', '0.087', '0.052'],
    ],
  ),
  _ReferenceSection(
    title: 'B31.3 — Table R308-2 subsurface',
    headers: ['H/ℓ', '25–65 mm', '100–300 mm'],
    rows: [
      ['0.00', '0.068', '0.040'],
      ['0.10', '0.076', '0.044'],
      ['0.20', '0.086', '0.050'],
      ['0.30', '0.108', '0.058'],
      ['0.40', '0.132', '0.066'],
      ['0.50', '0.156', '0.080'],
      ['0.60', '0.180', '0.094'],
      ['0.70', '0.206', '0.108'],
      ['0.80', '0.232', '0.122'],
      ['0.90', '0.258', '0.138'],
      ['1.00', '0.286', '0.152'],
    ],
  ),
  _ReferenceSection(
    title: 'B31.1 — Table O-9-2 surface',
    headers: ['H/ℓ', '25–64 mm', '100–300 mm'],
    rows: [
      ['0.00', '0.031', '0.019'],
      ['0.05', '0.033', '0.020'],
      ['0.10', '0.036', '0.022'],
      ['0.15', '0.041', '0.025'],
      ['0.20', '0.047', '0.028'],
      ['0.25', '0.055', '0.033'],
      ['0.30', '0.064', '0.038'],
      ['0.35', '0.074', '0.044'],
      ['0.40', '0.083', '0.050'],
      ['0.45', '0.085', '0.051'],
      ['0.50', '0.087', '0.052'],
    ],
  ),
  _ReferenceSection(
    title: 'B31.1 — Table O-9-3 subsurface',
    headers: ['H/ℓ', '25–64 mm', '100–300 mm'],
    rows: [
      ['0.00', '0.068', '0.040'],
      ['0.10', '0.076', '0.044'],
      ['0.20', '0.086', '0.050'],
      ['0.30', '0.098', '0.058'],
      ['0.40', '0.114', '0.066'],
      ['0.50', '0.132', '0.076'],
      ['0.60', '0.156', '0.088'],
      ['0.70', '0.180', '0.102'],
      ['0.80', '0.210', '0.116'],
      ['0.90', '0.246', '0.134'],
      ['1.00', '0.286', '0.152'],
    ],
  ),
  _ReferenceSection(
    title: 'API 650 Annex U — Table U.1a (mm)',
    headers: [
      'Thickness',
      'Surface ≤2',
      'Surface ≤2.5',
      'Surface ≤3',
      'Subsurface ≤2',
      'Subsurface ≤3',
      'Subsurface ≤4',
      'Subsurface ≤5',
      'Subsurface ≤6',
    ],
    rows: [
      [
        '6–<10',
        '8',
        '4',
        '3',
        '5',
        '3',
        'Not allowed',
        'Not allowed',
        'Not allowed',
      ],
      ['10–<13', '8', '8', '4', '14', '5', '4', 'Not allowed', 'Not allowed'],
      ['13–<19', '8', '8', '4', '38', '8', '5', '4', '3'],
      ['19–<25', '8', '8', '4', '75', '13', '8', '6', '5'],
      ['25–<32', '9', '8', '4', '100', '20', '9', '8', '6'],
      ['32–<40', '9', '8', '4', '125', '30', '10', '8', '8'],
      ['40–<44', '9', '8', '4', '150', '38', '10', '9', '8'],
    ],
  ),
  _ReferenceSection(
    title: 'Pairwise grouping summary',
    headers: [
      'Method',
      'Parallel-plane gap ΔY',
      'Axial gap ΔX',
      'Through-wall gap ΔZ',
    ],
    rows: [
      ['Division 2', '≤13 mm', 'By d and surface involvement', '≤ max(d₁,d₂)'],
      ['B31.3', '≤ min(12.7 mm, 0.5Tw)', '< max(H₁,H₂)', '< max(H₁,H₂)'],
      ['B31.1', '≤ min(13 mm, 0.5t)', '< max(H₁,H₂)', '< max(H₁,H₂)'],
      ['API 650', '≤13 mm', '< max(ℓ₁,ℓ₂)', '< max(H₁,H₂)'],
    ],
  ),
];

class CodeReferenceTablesScreen extends StatelessWidget {
  const CodeReferenceTablesScreen({super.key});

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(16),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1200),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Code Reference Tables',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: const Color(0xFF0F172A),
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Read-only tables copied from blueprint 2 for prototype reference.',
              style: TextStyle(color: Color(0xFF475569)),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFFCD34D)),
              ),
              child: const Text(
                'Prototype reference only — these tables are not independently verified or approved acceptance criteria.',
                style: TextStyle(
                  color: Color(0xFF78350F),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 12),
            for (final section in _referenceSections)
              _ReferenceSectionCard(section: section),
          ],
        ),
      ),
    ),
  );
}

class _ReferenceSection {
  const _ReferenceSection({
    required this.title,
    required this.headers,
    required this.rows,
  });

  final String title;
  final List<String> headers;
  final List<List<String>> rows;
}

class _ReferenceSectionCard extends StatelessWidget {
  const _ReferenceSectionCard({required this.section});

  final _ReferenceSection section;

  @override
  Widget build(BuildContext context) => Card(
    elevation: 0,
    margin: const EdgeInsets.only(bottom: 10),
    color: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: const BorderSide(color: Color(0xFFE2E8F0)),
    ),
    child: ExpansionTile(
      title: Text(
        section.title,
        style: const TextStyle(
          color: Color(0xFF0F172A),
          fontWeight: FontWeight.w800,
        ),
      ),
      childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Table(
            defaultColumnWidth: const FixedColumnWidth(118),
            border: TableBorder.all(color: const Color(0xFFCBD5E1), width: 0.6),
            children: [
              TableRow(
                decoration: const BoxDecoration(color: Color(0xFFEFF6FF)),
                children: [
                  for (final header in section.headers)
                    _cell(header, isHeader: true),
                ],
              ),
              for (final row in section.rows)
                TableRow(children: [for (final value in row) _cell(value)]),
            ],
          ),
        ),
      ],
    ),
  );
}

Widget _cell(String value, {bool isHeader = false}) => Padding(
  padding: const EdgeInsets.all(8),
  child: Text(
    value,
    style: TextStyle(
      color: const Color(0xFF0F172A),
      fontSize: isHeader ? 11 : 12,
      fontWeight: isHeader ? FontWeight.w800 : FontWeight.w500,
    ),
  ),
);
