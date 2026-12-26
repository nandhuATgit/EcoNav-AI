
import 'package:material_ui/material_ui.dart';

import '../database/database_helper.dart';

class CoordinationScreen extends StatefulWidget {
  final Map<String, dynamic> user;

  const CoordinationScreen({
    super.key,
    required this.user,
  });

  @override
  State<CoordinationScreen> createState() =>
      _CoordinationScreenState();
}

class _CoordinationScreenState extends State<CoordinationScreen> {
  final DatabaseHelper _db = DatabaseHelper.instance;
  final TextEditingController _messageController =
      TextEditingController();

  List<Map<String, dynamic>> _resources = [];
  List<Map<String, dynamic>> _updates = [];

  int? _selectedResourceId;
  String _selectedStatus = 'Available';

  bool _isLoading = true;
  bool _isPosting = false;

  final List<String> _statuses = [
    'Available',
    'Limited',
    'Full',
    'Unavailable',
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      final allResources = await _db.getAllResources();
      final allUpdates = await _db.getAllCoordinationUpdates();

      final verifiedResources = allResources
          .where((resource) => resource['verified'] == 1)
          .map((resource) => Map<String, dynamic>.from(resource))
          .toList();

      if (!mounted) return;

      setState(() {
        _resources = verifiedResources;
        _updates = allUpdates
            .map((update) => Map<String, dynamic>.from(update))
            .toList();

        if (_resources.isNotEmpty &&
            !_resources.any(
              (resource) => resource['id'] == _selectedResourceId,
            )) {
          _selectedResourceId = _resources.first['id'] as int;
        }

        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to load data: $e')),
      );
    }
  }

  Future<void> _postUpdate() async {
    if (_selectedResourceId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a resource.'),
        ),
      );
      return;
    }

    final selectedResource = _resources.firstWhere(
      (resource) => resource['id'] == _selectedResourceId,
    );

    setState(() {
      _isPosting = true;
    });

    try {
      await _db.insertCoordinationUpdate(
        resourceId: _selectedResourceId!,
        resourceName: selectedResource['name'].toString(),
        status: _selectedStatus,
        message: _messageController.text.trim().isEmpty
            ? null
            : _messageController.text.trim(),
        updatedBy: widget.user['member_id'].toString(),
      );

      _messageController.clear();

      await _loadData();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Coordination update posted successfully.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to post update: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isPosting = false;
        });
      }
    }
  }

  String _formatDate(String? value) {
    if (value == null) return 'Unknown time';

    final date = DateTime.tryParse(value);
    if (date == null) return value;

    final localDate = date.toLocal();

    return '${localDate.day.toString().padLeft(2, '0')}/'
        '${localDate.month.toString().padLeft(2, '0')}/'
        '${localDate.year} '
        '${localDate.hour.toString().padLeft(2, '0')}:'
        '${localDate.minute.toString().padLeft(2, '0')}';
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Available':
        return Colors.green;
      case 'Limited':
        return Colors.orange;
      case 'Full':
        return Colors.red;
      case 'Unavailable':
        return Colors.grey;
      default:
        return Colors.blue;
    }
  }

  Widget _buildUpdateCard(Map<String, dynamic> update) {
    final status = update['status']?.toString() ?? 'Unknown';
    final message = update['message']?.toString() ?? '';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    update['resource_name']?.toString() ??
                        'Unknown resource',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                Chip(
                  label: Text(
                    status,
                    style: const TextStyle(color: Colors.white),
                  ),
                  backgroundColor: _statusColor(status),
                ),
              ],
            ),
            if (message.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(message),
            ],
            const SizedBox(height: 10),
            Text(
              'Updated by: ${update['updated_by'] ?? 'Unknown'}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 4),
            Text(
              _formatDate(update['updated_at']?.toString()),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Resource Coordination'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    'Post Resource Update',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),

                  if (_resources.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Text(
                          'No verified resources available. '
                          'Only verified resources can receive coordination updates.',
                        ),
                      ),
                    )
                  else ...[
                    DropdownButtonFormField<int>(
                      initialValue: _selectedResourceId,
                      decoration: const InputDecoration(
                        labelText: 'Select Resource',
                        border: OutlineInputBorder(),
                      ),
                      items: _resources.map((resource) {
                        return DropdownMenuItem<int>(
                          value: resource['id'] as int,
                          child: Text(
                            '${resource['name']} (${resource['type']})',
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedResourceId = value;
                        });
                      },
                    ),

                    const SizedBox(height: 16),

                    DropdownButtonFormField<String>(
                      initialValue: _selectedStatus,
                      decoration: const InputDecoration(
                        labelText: 'Availability Status',
                        border: OutlineInputBorder(),
                      ),
                      items: _statuses.map((status) {
                        return DropdownMenuItem<String>(
                          value: status,
                          child: Text(status),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _selectedStatus = value;
                          });
                        }
                      },
                    ),

                    const SizedBox(height: 16),

                    TextField(
                      controller: _messageController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Additional Message (Optional)',
                        hintText: 'Enter any important information...',
                        border: OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height: 16),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _isPosting ? null : _postUpdate,
                        icon: const Icon(Icons.send),
                        label: Text(
                          _isPosting ? 'Posting...' : 'Post Update',
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 28),

                  Text(
                    'Recent Coordination Updates',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),

                  const SizedBox(height: 12),

                  if (_updates.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Text(
                          'No coordination updates posted yet.',
                        ),
                      ),
                    )
                  else
                    ..._updates.map(_buildUpdateCard),
                ],
              ),
            ),
    );
  }
}
