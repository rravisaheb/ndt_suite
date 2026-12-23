import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ndt_suite/main.dart';
import 'package:ndt_suite/features/validation_block/presentation/validation_block_drawing.dart';

void main() {
  testWidgets('shows home branding, modules, and ownership details', (
    tester,
  ) async {
    await tester.pumpWidget(const NdtEngineeringApp());

    expect(find.text('NDT Engineering Suite'), findsOneWidget);
    expect(find.text('v1.0.1'), findsOneWidget);
    expect(find.text('Engineering modules'), findsOneWidget);
    expect(find.text('Flaw Acceptance'), findsOneWidget);
    expect(find.text('UT Calculators'), findsOneWidget);
    expect(find.text('PAUT Calculators'), findsOneWidget);
    expect(find.text('TOFD Calculators'), findsOneWidget);
    expect(find.text('Validation Block Designer'), findsOneWidget);
    expect(
      find.textContaining('has not been independently verified'),
      findsNothing,
    );
    expect(find.byTooltip('Engineering status'), findsOneWidget);
    expect(find.text('WEB'), findsNothing);
    expect(find.text('ANDROID'), findsNothing);
    expect(find.text('IOS PLANNED'), findsNothing);
    expect(find.textContaining('PILOT'), findsNothing);
    expect(find.text('Project ownership'), findsOneWidget);
    expect(find.text('Product Owned By'), findsOneWidget);
    expect(find.text('Jigar Mehta'), findsOneWidget);
    expect(find.text('Authored By'), findsOneWidget);
    expect(find.text('Nebulus Softwares'), findsOneWidget);
  });

  testWidgets('opens the engineering disclosure from the app bar', (
    tester,
  ) async {
    await tester.pumpWidget(const NdtEngineeringApp());

    await tester.tap(find.byTooltip('Engineering status'));
    await tester.pumpAndSettle();

    expect(find.text('Engineering status'), findsOneWidget);
    expect(
      find.textContaining('have not been independently verified'),
      findsOneWidget,
    );
    expect(
      find.textContaining('not approved acceptance criteria'),
      findsOneWidget,
    );
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Engineering status'), findsNothing);
  });

  testWidgets('opens a module from the mobile navigation drawer', (
    tester,
  ) async {
    await tester.pumpWidget(const NdtEngineeringApp());

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('TOFD Calculators').last);
    await tester.pumpAndSettle();

    expect(
      find.text('1. Optimal Probe Center Separation (PCS)'),
      findsOneWidget,
    );
    expect(
      find.text('2. Flaw Depth & Height from Transit Times'),
      findsOneWidget,
    );
    expect(
      find.text('3. OD Lateral-Wave & ID Backwall Dead Zones'),
      findsOneWidget,
    );
    expect(find.text('Live TOFD Ray-Path Schematic'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(11));
    expect(find.textContaining('Independently verify'), findsNothing);
    expect(find.byTooltip('Engineering status'), findsOneWidget);
    await tester.tap(find.byTooltip('Engineering status'));
    await tester.pumpAndSettle();
    expect(find.text('Engineering status'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('1/2 t'));
    await tester.pumpAndSettle();
    expect(find.text('43.3 mm'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('tofd-apply-pcs')));
    await tester.pumpAndSettle();
    final fields = tester
        .widgetList<TextField>(find.byType(TextField))
        .toList();
    expect(fields[3].controller!.text, '43.3');
    expect(fields[5].controller!.text, '25.0');
  });

  testWidgets('opens the interactive UT calculators from navigation', (
    tester,
  ) async {
    await tester.pumpWidget(const NdtEngineeringApp());

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('UT Calculators').last);
    await tester.pumpAndSettle();

    expect(find.text('1. Snell\'s Law & Critical Angles'), findsOneWidget);
    expect(
      find.text('2. Wavelength, Near-Field & Beam Spread'),
      findsOneWidget,
    );
    expect(find.text('3. Skip, V-Path & Curved Pipe Depth'), findsOneWidget);
    expect(find.text('4. dB Gain, %FSH & Attenuation'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(17));
    expect(find.text('Rexolite → Carbon steel'), findsOneWidget);
    expect(find.textContaining('independently verify'), findsNothing);

    await tester.tap(find.text('Acrylic → Carbon steel'));
    await tester.pumpAndSettle();
    final fields = tester
        .widgetList<TextField>(find.byType(TextField))
        .toList();
    expect(fields[0].controller!.text, '2730');
    expect(fields[2].controller!.text, '5920');
    expect(fields[3].controller!.text, '3240');
    expect(fields[5].controller!.text, '3240');
  });

  testWidgets('opens and updates the PAUT calculator module', (tester) async {
    await tester.pumpWidget(const NdtEngineeringApp());

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('PAUT Calculators').last);
    await tester.pumpAndSettle();

    expect(
      find.text('1. Active Aperture & Dead Element Check'),
      findsOneWidget,
    );
    expect(
      find.text('2. Effective Near-Field & -6 dB Focal Spot'),
      findsOneWidget,
    );
    expect(find.text('3. Grating-Lobe Critical Pitch Check'), findsOneWidget);
    expect(find.text('4. Encoder Step & Max Scan Speed'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(21));
    expect(find.text('PASS'), findsOneWidget);
    expect(find.textContaining('independently verify'), findsNothing);

    await tester.enterText(find.byType(TextField).at(4), '20');
    await tester.pumpAndSettle();

    expect(find.text('FAIL'), findsOneWidget);
    expect(find.textContaining('31.3% (20/64)'), findsOneWidget);
  });

  testWidgets('opens the editable Validation Block CAD sketch', (tester) async {
    await tester.pumpWidget(const NdtEngineeringApp());

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Validation Block Designer').last);
    await tester.pumpAndSettle();

    expect(find.text('Validation Block CAD Sketch'), findsOneWidget);
    expect(find.text('1. Validation Block & Access Mode'), findsOneWidget);
    expect(find.text('2. Custom Weld Groove Design'), findsOneWidget);
    expect(find.text('3. Reflector Spacing & Depths'), findsOneWidget);
    expect(
      find.text('4-view draft drawing — not for fabrication'),
      findsOneWidget,
    );
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is CustomPaint &&
            widget.painter is ValidationBlockDrawingPainter,
      ),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextField).first, '35');
    await tester.pumpAndSettle();
    expect(find.text('29.0 mm'), findsOneWidget);
    expect(find.textContaining('Prototype sketch only'), findsNothing);
  });

  testWidgets('updates flaw results and clears them for invalid input', (
    tester,
  ) async {
    await tester.pumpWidget(const NdtEngineeringApp());

    await tester.tap(find.text('Open flaw acceptance'));
    await tester.pumpAndSettle();

    expect(find.text('ACCEPT'), findsOneWidget);
    expect(find.text('Evaluation'), findsOneWidget);
    expect(find.text('Weld wall cross-section'), findsNothing);

    await tester.enterText(find.byType(TextField).at(3), '6.0');
    await tester.pumpAndSettle();
    expect(find.text('REJECT'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, '0');
    await tester.pumpAndSettle();
    expect(find.textContaining('must be positive'), findsOneWidget);
    expect(find.text('REJECT'), findsNothing);
  });

  testWidgets('uses a navigation rail on wide layouts', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const NdtEngineeringApp());

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.text('Engineering modules'), findsOneWidget);
  });

  testWidgets(
    'uses bottom navigation and shows Flaw inputs and results together',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const NdtEngineeringApp());

      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(Drawer), findsNothing);

      await tester.tap(find.byKey(const ValueKey('phone-nav-ut')));
      await tester.pumpAndSettle();
      expect(find.text("1. Snell's Law & Critical Angles"), findsOneWidget);
      expect(find.byType(TextField), findsNWidgets(4));

      await tester.tap(find.text('Beam'));
      await tester.pumpAndSettle();
      expect(
        find.text('2. Wavelength, Near-Field & Beam Spread'),
        findsOneWidget,
      );
      expect(find.byType(TextField), findsNWidgets(4));

      await tester.tap(find.byKey(const ValueKey('phone-nav-paut')));
      await tester.pumpAndSettle();
      expect(
        find.text('1. Active Aperture & Dead Element Check'),
        findsOneWidget,
      );
      expect(find.byType(TextField), findsNWidgets(6));
      await tester.tap(find.text('Focus'));
      await tester.pumpAndSettle();
      expect(
        find.text('2. Effective Near-Field & -6 dB Focal Spot'),
        findsOneWidget,
      );
      expect(find.byType(TextField), findsNWidgets(6));

      await tester.tap(find.byKey(const ValueKey('phone-nav-flaw')));
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsNWidgets(6));
      expect(find.text('ACCEPT'), findsOneWidget);
      expect(find.text('Evaluation'), findsOneWidget);
      expect(find.text('Sketch'), findsNothing);
      expect(find.text('Weld wall cross-section'), findsNothing);
      final flawFieldRects = List.generate(
        6,
        (index) => tester.getRect(find.byType(TextField).at(index)),
      );
      expect(flawFieldRects[0].top, flawFieldRects[1].top);
      expect(flawFieldRects[2].top, flawFieldRects[3].top);
      expect(flawFieldRects[4].top, flawFieldRects[5].top);
      expect(flawFieldRects[0].top, lessThan(flawFieldRects[2].top));
      expect(flawFieldRects[2].top, lessThan(flawFieldRects[4].top));
    },
  );

  testWidgets('stacks Flaw inputs on narrow phones', (tester) async {
    tester.view.physicalSize = const Size(320, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const NdtEngineeringApp());
    await tester.tap(find.byKey(const ValueKey('phone-nav-flaw')));
    await tester.pumpAndSettle();

    final firstInput = tester.getRect(find.byType(TextField).at(0));
    final secondInput = tester.getRect(find.byType(TextField).at(1));
    expect(firstInput.top, lessThan(secondInput.top));
    expect(find.text('Evaluation'), findsOneWidget);
  });

  testWidgets('offers TOFD and CAD through More and sections on phone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const NdtEngineeringApp());

    await tester.tap(find.byKey(const ValueKey('phone-nav-more')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('TOFD Calculators').last);
    await tester.pumpAndSettle();
    expect(find.text('PCS setup'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(3));

    await tester.tap(find.byKey(const ValueKey('phone-nav-more')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Validation Block Designer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reflectors'));
    await tester.pumpAndSettle();
    expect(find.text('D1'), findsWidgets);
    await tester.ensureVisible(find.text('Add reflector'));
    await tester.tap(find.text('Add reflector'));
    await tester.pumpAndSettle();
    expect(find.text('D7'), findsWidgets);
    await tester.ensureVisible(find.byTooltip('Remove D7'));
    await tester.tap(find.byTooltip('Remove D7'));
    await tester.pumpAndSettle();
    expect(find.text('D7'), findsNothing);

    await tester.tap(find.text('Drawing'));
    await tester.pumpAndSettle();
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is CustomPaint &&
            widget.painter is ValidationBlockDrawingPainter,
      ),
      findsOneWidget,
    );
  });

  testWidgets('opens blueprint code reference tables from More', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const NdtEngineeringApp());

    await tester.tap(find.byKey(const ValueKey('phone-nav-more')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Code Reference Tables').last);
    await tester.pumpAndSettle();
    expect(find.text('Code Reference Tables'), findsOneWidget);
    expect(find.textContaining('not independently verified'), findsOneWidget);
    await tester.ensureVisible(
      find.text('API 650 Annex U — Table U.1a (mm)'),
    );
    await tester.tap(find.text('API 650 Annex U — Table U.1a (mm)'));
    await tester.pumpAndSettle();
    expect(find.text('40–<44'), findsOneWidget);
    expect(find.text('150'), findsOneWidget);
  });
}
