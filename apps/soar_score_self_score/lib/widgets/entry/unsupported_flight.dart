import 'package:material_ui/material_ui.dart';

/// Shown when the server asks for scores this form cannot enter yet.
class UnsupportedFlight extends StatelessWidget {
  const UnsupportedFlight({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Text(
        'This kind of flight cannot be scored here yet. Give your score to '
        'the contest director.',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyLarge,
      ),
    ),
  );
}
