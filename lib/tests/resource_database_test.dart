import 'package:material_ui/material_ui.dart';
import '../database/database_helper.dart';

class ResourceDatabaseTest extends StatefulWidget {
  const ResourceDatabaseTest({super.key});

  @override
  State<ResourceDatabaseTest> createState() =>
      _ResourceDatabaseTestState();
}

class _ResourceDatabaseTestState
    extends State<ResourceDatabaseTest> {

  String result = 'Database test not started';

  Future<void> runTest() async {
    final db = DatabaseHelper.instance;

    try {
      // 1. Insert sample resource
      final id = await db.insertResource({
        'name': 'Test Emergency Shelter',
        'type': 'Shelter',
        'location': 'Thrissur',
        'capacity': 100,
        'occupancy': 25,
        'verified': 1,
        'updated_by': 'TEST_MEMBER',
        'updated_at': DateTime.now().toIso8601String(),
      });

      // 2. Retrieve resources
      final resources = await db.getAllResources();

      // 3. Update sample resource
      await db.updateResource(id, {
        'occupancy': 30,
        'updated_at': DateTime.now().toIso8601String(),
      });

      // 4. Retrieve updated resource
      final updatedResources = await db.getAllResources();
      final updatedResource = updatedResources.firstWhere(
       (resource) => resource['id'] == id,
   );

      // 5. Delete test resource
      await db.deleteResource(id);

      if (!mounted) return;

      setState(() {
        result = '''
INSERT: SUCCESS (ID: $id)

RETRIEVE: SUCCESS
Records found: ${resources.length}

UPDATE: SUCCESS
Updated occupancy: ${updatedResource['occupancy']}

DELETE: SUCCESS

All database operations completed!
''';
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        result = 'Database test failed: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Resource Database Test'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(result),
              const SizedBox(height: 25),
              ElevatedButton(
                onPressed: runTest,
                child: const Text('Run Database Test'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}