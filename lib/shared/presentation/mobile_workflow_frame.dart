import 'package:material_ui/material_ui.dart';

class MobileWorkflowFrame extends StatelessWidget {
  const MobileWorkflowFrame({
    super.key,
    required this.title,
    required this.subtitle,
    required this.steps,
    required this.selectedStep,
    required this.onStepSelected,
    required this.content,
  });

  final String title;
  final String subtitle;
  final List<String> steps;
  final int selectedStep;
  final ValueChanged<int> onStepSelected;
  final Widget content;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: const Color(0xFF0F172A),
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Color(0xFF475569), fontSize: 12),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Wrap(
            spacing: 6,
            runSpacing: 0,
            children: [
              for (var index = 0; index < steps.length; index++)
                ChoiceChip(
                  label: Text(steps[index]),
                  selected: selectedStep == index,
                  onSelected: (_) => onStepSelected(index),
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Expanded(child: content),
      ],
    );
  }
}
