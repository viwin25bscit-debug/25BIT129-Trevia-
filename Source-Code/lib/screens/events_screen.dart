import 'package:material_ui/material_ui.dart';

import '../widgets/empty_state_view.dart';

/// Community planting events and RSVP screen.
class EventsScreen extends StatelessWidget {
  const EventsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Events')),
      body: const EmptyStateView(
        icon: Icons.event_rounded,
        title: 'Planting Events',
        message:
            'Browse upcoming community drives, workshops, and maintenance days.',
      ),
    );
  }
}
