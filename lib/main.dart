import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const NdtEngineeringApp());
}

class NdtEngineeringApp extends StatelessWidget {
  const NdtEngineeringApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NDT Engineering Suite',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2563EB),
        ),
      ),
      home: const Scaffold(
        body: Center(
          child: Text('NDT Engineering Suite'),
        ),
      ),
    );
  }
}
