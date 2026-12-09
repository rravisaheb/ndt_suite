import 'package:material_ui/material_ui.dart';

class EngineeringStatusButton extends StatelessWidget {
  const EngineeringStatusButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      key: const ValueKey('engineering-status-button'),
      tooltip: 'Engineering status',
      icon: const Icon(Icons.info_outline),
      onPressed: () {
        showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Engineering status'),
            content: const SingleChildScrollView(
              child: Text(
                'Calculations and drawings in this app are based on a reference prototype and have not been independently verified. They are not approved acceptance criteria, inspection procedures, or fabrication instructions. Have applicable sources, assumptions, and results reviewed by a qualified engineering authority before use.',
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Close'),
              ),
            ],
          ),
        );
      },
    );
  }
}
