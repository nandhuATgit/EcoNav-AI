
import 'package:material_ui/material_ui.dart';

import 'resource_management_screen.dart';
import 'coordination_screen.dart';
import 'rescue_messages_screen.dart';

class RescueDashboardScreen extends StatelessWidget {
  final Map<String, dynamic> user;

  const RescueDashboardScreen({
    super.key,
    required this.user,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rescue Team Dashboard'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.shield_rounded,
              size: 65,
              color: Color(0xFF19B6A0),
            ),
            const SizedBox(height: 16),

            Text(
              'Welcome, ${user['full_name']}!',
              style: Theme.of(context).textTheme.headlineSmall,
            ),

            const SizedBox(height: 8),

            const Text(
              'You are logged in as an approved rescue team member.',
            ),

            const SizedBox(height: 24),

            Card(
              child: ListTile(
                leading: const Icon(Icons.badge),
                title: const Text('Member ID'),
                subtitle: Text('${user['member_id']}'),
              ),
            ),

            Card(
              child: ListTile(
                leading: const Icon(Icons.groups),
                title: const Text('Organisation'),
                subtitle: Text('${user['organization']}'),
              ),
            ),

            const SizedBox(height: 28),

            Text(
              'Rescue Team Access',
              style: Theme.of(context).textTheme.titleLarge,
            ),

            const SizedBox(height: 12),

            Card(
              child: ListTile(
                leading: const Icon(Icons.inventory_2),
                title: const Text('Resource Management'),
                subtitle: const Text(
                  'Add, update and manage disaster relief resources.',
                ),
                trailing: const Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ResourceManagementScreen(
                        user: user,
                      ),
                    ),
                  );
                },
              ),
            ),

            Card(
              child: ListTile(
                leading: const Icon(Icons.campaign),
                title: const Text('Coordination'),
                subtitle: const Text(
                  'Post and view resource availability updates.',
                ),
                trailing: const Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CoordinationScreen(
                        user: user,
                      ),
                    ),
                  );
                },
              ),
            ),

            Card(
              child: ListTile(
                leading: const Icon(Icons.message),
                title: const Text('Messages'),
                subtitle: const Text(
                  'Send and receive messages with rescue team members.',
                ),
                trailing: const Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => RescueMessagesScreen(
                        user: user,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
