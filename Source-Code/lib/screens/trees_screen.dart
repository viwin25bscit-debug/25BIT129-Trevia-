import 'package:material_ui/material_ui.dart';

import '../widgets/empty_state_view.dart';

/// Trees catalog and planting tracker screen.
class TreesScreen extends StatelessWidget {
  const TreesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Trees')),
      body: const EmptyStateView(
        icon: Icons.park_rounded,
        title: 'Tree Planting Tracker',
        message:
            'Track planted saplings, species details, and growth milestones here.',
      ),
    );
  }
}
