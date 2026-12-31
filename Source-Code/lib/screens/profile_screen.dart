import 'package:material_ui/material_ui.dart';

import '../widgets/empty_state_view.dart';

/// User profile, preferences, and personal impact summary screen.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: const EmptyStateView(
        icon: Icons.person_rounded,
        title: 'Your Profile',
        message:
            'View your personal planting impact, badges, and app preferences.',
      ),
    );
  }
}
