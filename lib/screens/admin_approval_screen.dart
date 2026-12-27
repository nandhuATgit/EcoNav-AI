
import 'package:material_ui/material_ui.dart';
import '../database/database_helper.dart';

class AdminApprovalScreen extends StatefulWidget {
  const AdminApprovalScreen({super.key});

  @override
  State<AdminApprovalScreen> createState() =>
      _AdminApprovalScreenState();
}

class _AdminApprovalScreenState
    extends State<AdminApprovalScreen> {
  List<Map<String, dynamic>> _users = [];
  List<Map<String, dynamic>> _resources = [];

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData({bool showLoading = false}) async {
    if (showLoading && mounted) {
      setState(() => _isLoading = true);
    }

    try {
      final users = await DatabaseHelper.instance
          .getAllRegisteredUsers();

      final allResources = await DatabaseHelper.instance
          .getAllResources();

      if (!mounted) return;

      setState(() {
        _users = users;
        _resources = allResources
            .where((r) => r['verified'] == 0)
            .toList();
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => _isLoading = false);
      _showMessage('Failed to load data: $e');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // Checks whether a resource has valid GPS coordinates.
  bool _hasValidCoordinates(Map<String, dynamic> resource) {
    final latitude = double.tryParse(
      resource['latitude']?.toString() ?? '',
    );

    final longitude = double.tryParse(
      resource['longitude']?.toString() ?? '',
    );

    return latitude != null &&
        longitude != null &&
        latitude.isFinite &&
        longitude.isFinite &&
        latitude >= -90 &&
        latitude <= 90 &&
        longitude >= -180 &&
        longitude <= 180;
  }

  Future<void> _approveUser(int id) async {
    try {
      await DatabaseHelper.instance.approveUser(id);
      await _loadData();

      if (!mounted) return;
      _showMessage('Member approved successfully');
    } catch (e) {
      _showMessage('Could not approve member: $e');
    }
  }

  Future<void> _rejectUser(int id) async {
    try {
      await DatabaseHelper.instance.rejectUser(id);
      await _loadData();

      if (!mounted) return;
      _showMessage('Registration rejected');
    } catch (e) {
      _showMessage('Could not reject member: $e');
    }
  }

  Future<void> _verifyResource(
    Map<String, dynamic> resource,
  ) async {
    final int id = resource['id'] as int;

    if (!_hasValidCoordinates(resource)) {
      _showMessage(
        'Cannot verify: valid map coordinates are required.',
      );
      return;
    }

    try {
      await DatabaseHelper.instance.verifyResource(id);
      await _loadData();

      if (!mounted) return;
      _showMessage('Resource verified successfully');
    } catch (e) {
      _showMessage('Could not verify resource: $e');
    }
  }

  Future<void> _rejectResource(int id) async {
    try {
      await DatabaseHelper.instance.rejectResource(id);
      await _loadData();

      if (!mounted) return;
      _showMessage('Resource rejected and removed');
    } catch (e) {
      _showMessage('Could not reject resource: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Admin Approval'),
          bottom: const TabBar(
            tabs: [
              Tab(
                icon: Icon(Icons.people),
                text: 'Members',
              ),
              Tab(
                icon: Icon(Icons.location_on),
                text: 'Resources',
              ),
            ],
          ),
        ),
        body: _isLoading
            ? const Center(
                child: CircularProgressIndicator(),
              )
            : TabBarView(
                children: [
                  _buildMembersTab(),
                  _buildResourcesTab(),
                ],
              ),
      ),
    );
  }

  Widget _buildMembersTab() {
    if (_users.isEmpty) {
      return RefreshIndicator(
        onRefresh: _loadData,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 250),
            Center(child: Text('No registrations found')),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: _users.length,
        itemBuilder: (context, index) {
          final user = _users[index];

          final int id = user['id'] as int;
          final String status =
              (user['registration_status'] ?? 'pending')
                  .toString();

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user['full_name'] ?? '',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium,
                  ),
                  const SizedBox(height: 6),
                  Text('Member ID: ${user['member_id']}'),
                  Text(
                    'Organisation: ${user['organization']}',
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Status: ${status.toUpperCase()}',
                    style: TextStyle(
                      color: status == 'approved'
                          ? Colors.green
                          : status == 'rejected'
                              ? Colors.red
                              : Colors.orange,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (status == 'pending') ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => _approveUser(id),
                            child: const Text('Approve'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => _rejectUser(id),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                            ),
                            child: const Text('Reject'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildResourcesTab() {
    if (_resources.isEmpty) {
      return RefreshIndicator(
        onRefresh: _loadData,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 250),
            Center(
              child: Text('No resources waiting for verification'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: _resources.length,
        itemBuilder: (context, index) {
          final resource = _resources[index];

          final int id = resource['id'] as int;
          final bool hasCoordinates =
              _hasValidCoordinates(resource);

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    resource['name'] ?? '',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text('Type: ${resource['type']}'),
                  Text('Location: ${resource['location']}'),

                  if (resource['capacity'] != null)
                    Text(
                      'Capacity: ${resource['occupancy'] ?? 0}'
                      '/${resource['capacity']}',
                    ),

                  const SizedBox(height: 8),
                  Text(
                    'Added by: ${resource['updated_by'] ?? 'Unknown'}',
                  ),
                  Text(
                    'Updated: ${resource['updated_at'] ?? 'Unknown'}',
                  ),

                  const SizedBox(height: 12),

                  if (hasCoordinates) ...[
                    const Text(
                      'Map Coordinates',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Latitude: ${resource['latitude']}',
                    ),
                    Text(
                      'Longitude: ${resource['longitude']}',
                    ),
                    const SizedBox(height: 8),
                    const Row(
                      children: [
                        Icon(
                          Icons.check_circle,
                          color: Colors.green,
                          size: 18,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Valid coordinates available',
                          style: TextStyle(
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),
                  ] else ...[
                    const Row(
                      children: [
                        Icon(
                          Icons.warning,
                          color: Colors.orange,
                          size: 18,
                        ),
                        SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Missing or invalid coordinates. '
                            'The rescue member must edit this '
                            'resource and select a map location.',
                            style: TextStyle(
                              color: Colors.orange,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],

                  const SizedBox(height: 12),

                  const Text(
                    'Status: UNVERIFIED',
                    style: TextStyle(
                      color: Colors.orange,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: hasCoordinates
                              ? () => _verifyResource(resource)
                              : null,
                          child: const Text('Verify'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => _rejectResource(id),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                          ),
                          child: const Text('Reject'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
