import 'package:flutter_test/flutter_test.dart';
import 'package:ndt_suite/main.dart';

void main() {
  testWidgets('renders application title', (tester) async {
    await tester.pumpWidget(const NdtEngineeringApp());

    expect(find.text('NDT Engineering Suite'), findsOneWidget);
  });
}
