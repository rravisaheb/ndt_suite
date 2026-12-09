import 'package:material_ui/material_ui.dart';
import 'package:ndt_suite/features/dashboard/dashboard_screen.dart';

void main() {
  runApp(const NdtEngineeringApp());
}

class NdtEngineeringApp extends StatelessWidget {
  const NdtEngineeringApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seedColor = Color(0xFF2563EB);

    return MaterialApp(
      title: 'NDT Engineering Suite',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: seedColor,
          surface: const Color(0xFFF1F5F9),
        ),
        scaffoldBackgroundColor: const Color(0xFFF1F5F9),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0B1324),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
      ),
      home: const DashboardScreen(),
    );
  }
}
