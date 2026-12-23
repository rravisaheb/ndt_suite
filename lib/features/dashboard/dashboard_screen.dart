import 'package:material_ui/material_ui.dart';
import 'package:ndt_suite/features/dashboard/module_catalog.dart';
import 'package:ndt_suite/features/code_references/presentation/code_reference_tables_screen.dart';
import 'package:ndt_suite/features/flaw_acceptance/presentation/flaw_acceptance_screen.dart';
import 'package:ndt_suite/features/paut/presentation/paut_calculator_screen.dart';
import 'package:ndt_suite/features/tofd/presentation/tofd_calculator_screen.dart';
import 'package:ndt_suite/features/ut/presentation/ut_calculator_screen.dart';
import 'package:ndt_suite/features/validation_block/presentation/validation_block_designer_screen.dart';
import 'package:ndt_suite/shared/presentation/engineering_status_button.dart';

const _navy = Color(0xFF0B1324);
const _blue = Color(0xFF2563EB);
const _slate = Color(0xFF475569);
const _appVersion = 'v1.0.1';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;

  void _selectDestination(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 900;
        final isPhone = constraints.maxWidth < 700;

        return Scaffold(
          appBar: AppBar(
            title: const _AppBrand(),
            actions: const [
              EngineeringStatusButton(),
              Padding(
                padding: EdgeInsets.only(right: 16),
                child: _VersionBadge(),
              ),
            ],
          ),
          drawer: isWide || isPhone
              ? null
              : Drawer(
                  child: SafeArea(
                    child: _NavigationList(
                      selectedIndex: _selectedIndex,
                      onSelected: (index) {
                        _selectDestination(index);
                        Navigator.of(context).pop();
                      },
                    ),
                  ),
                ),
          bottomNavigationBar: isPhone
              ? NavigationBar(
                  selectedIndex: _phoneSelectedIndex,
                  onDestinationSelected: (index) {
                    if (index == 4) {
                      _showMoreTools();
                    } else {
                      _selectDestination(index);
                    }
                  },
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(
                        Icons.dashboard_outlined,
                        key: ValueKey('phone-nav-home'),
                      ),
                      label: 'Home',
                    ),
                    NavigationDestination(
                      icon: Icon(
                        Icons.rule_folder_outlined,
                        key: ValueKey('phone-nav-flaw'),
                      ),
                      label: 'Flaw',
                    ),
                    NavigationDestination(
                      icon: Icon(
                        Icons.graphic_eq_outlined,
                        key: ValueKey('phone-nav-ut'),
                      ),
                      label: 'UT',
                    ),
                    NavigationDestination(
                      icon: Icon(
                        Icons.tune_outlined,
                        key: ValueKey('phone-nav-paut'),
                      ),
                      label: 'PAUT',
                    ),
                    NavigationDestination(
                      icon: Icon(
                        Icons.more_horiz,
                        key: ValueKey('phone-nav-more'),
                      ),
                      label: 'More',
                    ),
                  ],
                )
              : null,
          body: Row(
            children: [
              if (isWide) ...[
                NavigationRail(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: _selectDestination,
                  labelType: NavigationRailLabelType.all,
                  backgroundColor: Colors.white,
                  destinations: _destinations,
                ),
                const VerticalDivider(width: 1, thickness: 1),
              ],
              Expanded(
                child: _selectedIndex == 0
                    ? _OverviewPage(onOpenModule: _openModule)
                    : _selectedIndex == 1
                    ? const FlawAcceptanceScreen()
                    : _selectedIndex == 2
                    ? const UtCalculatorScreen()
                    : _selectedIndex == 3
                    ? const PautCalculatorScreen()
                    : _selectedIndex == 4
                    ? const TofdCalculatorScreen()
                    : _selectedIndex == 5
                    ? const ValidationBlockDesignerScreen()
                    : _selectedIndex == 6
                    ? const CodeReferenceTablesScreen()
                    : _ModulePage(
                        module: moduleCatalog[_selectedIndex - 1],
                        onBackToOverview: () => _selectDestination(0),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _openModule(int moduleIndex) {
    setState(() => _selectedIndex = moduleIndex + 1);
  }

  int get _phoneSelectedIndex => _selectedIndex < 4 ? _selectedIndex : 4;

  void _showMoreTools() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ListTile(
                title: Text('More tools'),
                subtitle: Text('Choose another inspection workflow'),
              ),
              ListTile(
                leading: const Icon(Icons.waves_outlined),
                title: const Text('TOFD Calculators'),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _selectDestination(4);
                },
              ),
              ListTile(
                leading: const Icon(Icons.architecture_outlined),
                title: const Text('Validation Block Designer'),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _selectDestination(5);
                },
              ),
              ListTile(
                leading: const Icon(Icons.table_chart_outlined),
                title: const Text('Code Reference Tables'),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _selectDestination(6);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AppBrand extends StatelessWidget {
  const _AppBrand();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: _blue.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(11),
            border: Border.all(color: _blue.withValues(alpha: 0.45)),
          ),
          child: const Icon(
            Icons.monitor_heart_outlined,
            color: Colors.blueAccent,
          ),
        ),
        const SizedBox(width: 12),
        const Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'NDT Engineering Suite',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
              Text(
                'Acceptance and flaw tools',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11, color: Colors.white70),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _VersionBadge extends StatelessWidget {
  const _VersionBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.amber.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.amber.withValues(alpha: 0.55)),
      ),
      child: const Text(
        _appVersion,
        style: TextStyle(
          color: Color(0xFFFFD166),
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

const _destinations = <NavigationRailDestination>[
  NavigationRailDestination(
    icon: Icon(Icons.dashboard_outlined),
    selectedIcon: Icon(Icons.dashboard),
    label: Text('Overview'),
  ),
  NavigationRailDestination(
    icon: Icon(Icons.rule_folder_outlined),
    selectedIcon: Icon(Icons.rule_folder),
    label: Text('Flaw'),
  ),
  NavigationRailDestination(
    icon: Icon(Icons.graphic_eq_outlined),
    selectedIcon: Icon(Icons.graphic_eq),
    label: Text('UT'),
  ),
  NavigationRailDestination(
    icon: Icon(Icons.tune_outlined),
    selectedIcon: Icon(Icons.tune),
    label: Text('PAUT'),
  ),
  NavigationRailDestination(
    icon: Icon(Icons.waves_outlined),
    selectedIcon: Icon(Icons.waves),
    label: Text('TOFD'),
  ),
  NavigationRailDestination(
    icon: Icon(Icons.architecture_outlined),
    selectedIcon: Icon(Icons.architecture),
    label: Text('Block CAD'),
  ),
  NavigationRailDestination(
    icon: Icon(Icons.table_chart_outlined),
    selectedIcon: Icon(Icons.table_chart),
    label: Text('Code Tables'),
  ),
];

class _NavigationList extends StatelessWidget {
  const _NavigationList({
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 12),
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 12, 16, 12),
          child: Text(
            'WORKSPACE',
            style: TextStyle(
              color: _slate,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
        ),
        _navigationTile(
          icon: Icons.dashboard_outlined,
          title: 'Overview',
          index: 0,
        ),
        _navigationTile(
          icon: Icons.rule_folder_outlined,
          title: 'Flaw Acceptance',
          index: 1,
        ),
        _navigationTile(
          icon: Icons.graphic_eq_outlined,
          title: 'UT Calculators',
          index: 2,
        ),
        _navigationTile(
          icon: Icons.tune_outlined,
          title: 'PAUT Calculators',
          index: 3,
        ),
        _navigationTile(
          icon: Icons.waves_outlined,
          title: 'TOFD Calculators',
          index: 4,
        ),
        _navigationTile(
          icon: Icons.architecture_outlined,
          title: 'Validation Block Designer',
          index: 5,
        ),
        _navigationTile(
          icon: Icons.table_chart_outlined,
          title: 'Code Reference Tables',
          index: 6,
        ),
      ],
    );
  }

  Widget _navigationTile({
    required IconData icon,
    required String title,
    required int index,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      selected: selectedIndex == index,
      onTap: () => onSelected(index),
    );
  }
}

class _OverviewPage extends StatelessWidget {
  const _OverviewPage({required this.onOpenModule});

  final ValueChanged<int> onOpenModule;

  @override
  Widget build(BuildContext context) {
    return _PageFrame(
      children: [
        _HeroPanel(onOpenModule: onOpenModule),
        const SizedBox(height: 28),
        Text(
          'Engineering modules',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: const Color(0xFF0F172A),
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Choose a module to enter its inputs and review the available outputs.',
          style: TextStyle(color: _slate),
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 900
                ? 3
                : constraints.maxWidth >= 560
                ? 2
                : 1;
            const spacing = 14.0;
            final cardWidth =
                (constraints.maxWidth - spacing * (columns - 1)) / columns;

            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: [
                for (var index = 0; index < moduleCatalog.length; index++)
                  SizedBox(
                    width: cardWidth,
                    child: _ModuleCard(
                      module: moduleCatalog[index],
                      onTap: () => onOpenModule(index),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 20),
        const _ProjectOwnershipCard(),
      ],
    );
  }
}

class _ProjectOwnershipCard extends StatelessWidget {
  const _ProjectOwnershipCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Project ownership',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: const Color(0xFF0F172A),
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 520 ? 2 : 1;
                const spacing = 12.0;
                final width =
                    (constraints.maxWidth - spacing * (columns - 1)) / columns;
                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: [
                    SizedBox(
                      width: width,
                      child: const _OwnershipItem(
                        label: 'Product Owned By',
                        value: 'Jigar Mehta',
                      ),
                    ),
                    SizedBox(
                      width: width,
                      child: const _OwnershipItem(
                        label: 'Authored By',
                        value: 'Nebulus Softwares',
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _OwnershipItem extends StatelessWidget {
  const _OwnershipItem({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: _slate,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFF0F172A),
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroPanel extends StatelessWidget {
  const _HeroPanel({required this.onOpenModule});

  final ValueChanged<int> onOpenModule;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _navy,
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [_navy, Color(0xFF17294A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 620;
          final text = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'NDT ENGINEERING WORKSPACE',
                style: TextStyle(
                  color: Color(0xFF93C5FD),
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Plan, inspect, and review with confidence.',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'A workspace for NDT acceptance, UT, PAUT, TOFD, and validation block workflows.',
                style: TextStyle(color: Colors.white70, height: 1.5),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: () => onOpenModule(0),
                icon: const Icon(Icons.arrow_forward),
                label: const Text('Open flaw acceptance'),
              ),
            ],
          );
          if (compact) return text;

          return Row(
            children: [
              Expanded(child: text),
              const SizedBox(width: 24),
              const Icon(
                Icons.monitor_heart_outlined,
                color: Color(0xFF60A5FA),
                size: 96,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ModuleCard extends StatelessWidget {
  const _ModuleCard({required this.module, required this.onTap});

  final ModuleDefinition module;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(module.icon, color: _blue),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      module.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                module.description,
                style: const TextStyle(color: _slate, height: 1.4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModulePage extends StatelessWidget {
  const _ModulePage({required this.module, required this.onBackToOverview});

  final ModuleDefinition module;
  final VoidCallback onBackToOverview;

  @override
  Widget build(BuildContext context) {
    return _PageFrame(
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Back to overview',
              onPressed: onBackToOverview,
              icon: const Icon(Icons.arrow_back),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                module.title,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF0F172A),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(module.description, style: const TextStyle(color: _slate)),
        const SizedBox(height: 18),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 900 ? 3 : 1;
            final width = columns == 1
                ? constraints.maxWidth
                : (constraints.maxWidth - 28) / 3;
            return Wrap(
              spacing: 14,
              runSpacing: 14,
              children: [
                SizedBox(
                  width: width,
                  child: _PlanningCard(
                    title: 'Planned workflow areas',
                    icon: Icons.view_list_outlined,
                    items: module.plannedFeatures,
                  ),
                ),
                SizedBox(
                  width: width,
                  child: _PlanningCard(
                    title: 'Inputs to confirm',
                    icon: Icons.input_outlined,
                    items: module.plannedInputs,
                  ),
                ),
                SizedBox(
                  width: width,
                  child: _PlanningCard(
                    title: 'Outputs to define',
                    icon: Icons.output_outlined,
                    items: module.plannedOutputs,
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 18),
        Card(
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFFE2E8F0)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.rate_review_outlined, color: _blue),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Requirements are being gathered',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Confirm input definitions, units, expected outputs, and evidence with users and engineering reviewers before implementation.',
                        style: TextStyle(color: _slate, height: 1.45),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _PlanningCard extends StatelessWidget {
  const _PlanningCard({
    required this.title,
    required this.icon,
    required this.items,
  });

  final String title;
  final IconData icon;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: _blue),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 10),
            for (final item in items)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 6),
                      child: Icon(Icons.circle, size: 6, color: _blue),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        item,
                        style: const TextStyle(color: _slate, height: 1.35),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PageFrame extends StatelessWidget {
  const _PageFrame({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children,
          ),
        ),
      ),
    );
  }
}
