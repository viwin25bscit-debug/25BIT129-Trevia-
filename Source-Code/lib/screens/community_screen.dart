import 'package:material_ui/material_ui.dart';

import '../widgets/empty_state_view.dart';

/// Community members, updates, and discussions screen.
class CommunityScreen extends StatelessWidget {
  const CommunityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Community')),
      body: const EmptyStateView(
        icon: Icons.groups_rounded,
        title: 'TREVIA Community',
        message:
            'Connect with active volunteers, coordinators, and local eco groups.',
      ),
    );
  }
}
