
import 'package:material_ui/material_ui.dart';

import '../database/database_helper.dart';
import 'resource_location_picker_screen.dart';

class ResourceManagementScreen extends StatefulWidget {
  final Map<String, dynamic> user;

  const ResourceManagementScreen({
    super.key,
    required this.user,
  });

  @override
  State<ResourceManagementScreen> createState() =>
      _ResourceManagementScreenState();
}

class _ResourceManagementScreenState
    extends State<ResourceManagementScreen> {
  List<Map<String, dynamic>> _resources = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadResources();
  }

  Future<void> _loadResources() async {
    try {
      final resources =
          await DatabaseHelper.instance.getAllResources();

      if (!mounted) return;

      setState(() {
        _resources = resources;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      _showMessage('Failed to load resources: $e');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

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

  Future<void> _showResourceForm({
    Map<String, dynamic>? resource,
  }) async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => ResourceFormDialog(
        resource: resource,
      ),
    );

    if (result == null) return;

    final now = DateTime.now().toIso8601String();

    result['updated_by'] = widget.user['member_id'];
    result['updated_at'] = now;
    result['verified'] = 0;

    try {
      if (resource == null) {
        await DatabaseHelper.instance.insertResource(result);
        _showMessage('Resource added successfully.');
      } else {
        await DatabaseHelper.instance.updateResource(
          resource['id'] as int,
          result,
        );
        _showMessage('Resource updated successfully.');
      }

      await _loadResources();
    } catch (e) {
      _showMessage('Unable to save resource: $e');
    }
  }

  Future<void> _deleteResource(
    Map<String, dynamic> resource,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Resource'),
        content: Text(
          'Are you sure you want to delete ${resource['name']}?',
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await DatabaseHelper.instance.deleteResource(
        resource['id'] as int,
      );

      _showMessage('Resource deleted successfully.');
      await _loadResources();
    } catch (e) {
      _showMessage('Unable to delete resource: $e');
    }
  }

  Widget _buildResourceCard(Map<String, dynamic> resource) {
    final bool isVerified = resource['verified'] == 1;
    final bool hasCoordinates =
        _hasValidCoordinates(resource);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.inventory_2,
                  color: Color(0xFF19B6A0),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '${resource['name']}',
                    style: Theme.of(context)
                        .textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  tooltip: 'Edit',
                  icon: const Icon(Icons.edit),
                  onPressed: () {
                    _showResourceForm(resource: resource);
                  },
                ),
                IconButton(
                  tooltip: 'Delete',
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Colors.red,
                  ),
                  onPressed: () {
                    _deleteResource(resource);
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('Type: ${resource['type']}'),
            Text('Location: ${resource['location']}'),
            Text(
              'Capacity: ${resource['capacity'] ?? 'Not specified'}',
            ),
            Text('Occupancy: ${resource['occupancy'] ?? 0}'),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  hasCoordinates
                      ? Icons.location_on
                      : Icons.location_off,
                  size: 18,
                  color: hasCoordinates
                      ? Colors.green
                      : Colors.orange,
                ),
                const SizedBox(width: 6),
                Text(
                  hasCoordinates
                      ? 'Map location selected'
                      : 'Map location not selected',
                  style: TextStyle(
                    color: hasCoordinates
                        ? Colors.green
                        : Colors.orange,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  isVerified
                      ? Icons.verified
                      : Icons.pending_actions,
                  size: 18,
                  color: isVerified
                      ? Colors.green
                      : Colors.orange,
                ),
                const SizedBox(width: 6),
                Text(
                  isVerified ? 'Verified' : 'Unverified',
                  style: TextStyle(
                    color: isVerified
                        ? Colors.green
                        : Colors.orange,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              'Updated by: ${resource['updated_by'] ?? 'Unknown'}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            Text(
              'Last updated: ${resource['updated_at'] ?? 'Unknown'}',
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
        title: const Text('Resource Management'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showResourceForm(),
        icon: const Icon(Icons.add),
        label: const Text('Add Resource'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadResources,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
                children: [
                  Text(
                    'Manage Disaster Relief Resources',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Logged in as ${widget.user['full_name']}',
                  ),
                  const SizedBox(height: 20),
                  if (_resources.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(top: 70),
                      child: Column(
                        children: [
                          Icon(
                            Icons.inventory_2_outlined,
                            size: 60,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 12),
                          Text('No resources added yet.'),
                          Text('Use Add Resource to get started.'),
                        ],
                      ),
                    )
                  else ...[
                    Text(
                      'Total Resources: ${_resources.length}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    ..._resources.map(_buildResourceCard),
                  ],
                ],
              ),
            ),
    );
  }
}

// Resource form for adding and editing resources.

class ResourceFormDialog extends StatefulWidget {
  final Map<String, dynamic>? resource;

  const ResourceFormDialog({
    super.key,
    this.resource,
  });

  @override
  State<ResourceFormDialog> createState() =>
      _ResourceFormDialogState();
}

class _ResourceFormDialogState extends State<ResourceFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _locationController;
  late final TextEditingController _capacityController;
  late final TextEditingController _occupancyController;
  late final TextEditingController _latitudeController;
  late final TextEditingController _longitudeController;

  final List<String> _resourceTypes = [
    'Shelter',
    'Hospital',
    'Food',
    'Water',
    'Medical',
    'Relief Centre',
    'Other',
  ];

  late String _selectedType;
  bool _isPickingLocation = false;

  @override
  void initState() {
    super.initState();

    final resource = widget.resource;

    _nameController = TextEditingController(
      text: resource?['name']?.toString() ?? '',
    );

    _locationController = TextEditingController(
      text: resource?['location']?.toString() ?? '',
    );

    _capacityController = TextEditingController(
      text: resource?['capacity']?.toString() ?? '',
    );

    _occupancyController = TextEditingController(
      text: resource?['occupancy']?.toString() ?? '0',
    );

    _latitudeController = TextEditingController(
      text: resource?['latitude']?.toString() ?? '',
    );

    _longitudeController = TextEditingController(
      text: resource?['longitude']?.toString() ?? '',
    );

    final existingType = resource?['type']?.toString();

    _selectedType = _resourceTypes.contains(existingType)
        ? existingType!
        : 'Shelter';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _capacityController.dispose();
    _occupancyController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    super.dispose();
  }

  bool get _hasValidSelectedLocation {
    final latitude = double.tryParse(
      _latitudeController.text.trim(),
    );

    final longitude = double.tryParse(
      _longitudeController.text.trim(),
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

  Future<void> _pickLocation() async {
    setState(() {
      _isPickingLocation = true;
    });

    try {
      final result = await Navigator.push<Map<String, Object?>>(
        context,
        MaterialPageRoute(
          builder: (_) =>
              const ResourceLocationPickerScreen(),
        ),
      );

      if (!mounted || result == null) return;

      final latitudeValue = result['latitude'];
      final longitudeValue = result['longitude'];

      if (latitudeValue is! num ||
          longitudeValue is! num) {
        throw const FormatException(
          'The map did not return valid coordinates.',
        );
      }

      final latitude = latitudeValue.toDouble();
      final longitude = longitudeValue.toDouble();

      if (!latitude.isFinite ||
          !longitude.isFinite ||
          latitude < -90 ||
          latitude > 90 ||
          longitude < -180 ||
          longitude > 180) {
        throw const FormatException(
          'The selected map location is invalid.',
        );
      }

      setState(() {
        _latitudeController.text =
            latitude.toStringAsFixed(6);
        _longitudeController.text =
            longitude.toStringAsFixed(6);
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Unable to select location: $e'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isPickingLocation = false;
        });
      }
    }
  }

  String? _validateNumber(String? value, String field) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }

    final number = int.tryParse(value.trim());

    if (number == null || number < 0) {
      return 'Enter a valid non-negative number';
    }

    return null;
  }

  void _saveResource() {
    if (!_formKey.currentState!.validate()) return;

    final capacity = _capacityController.text.trim().isEmpty
        ? null
        : int.parse(_capacityController.text.trim());

    final occupancy = _occupancyController.text.trim().isEmpty
        ? 0
        : int.parse(_occupancyController.text.trim());

    if (capacity != null && occupancy > capacity) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Occupancy cannot exceed capacity.',
          ),
        ),
      );
      return;
    }

    if (!_hasValidSelectedLocation) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please select the resource location on the map.',
          ),
        ),
      );
      return;
    }

    final latitude =
        double.parse(_latitudeController.text.trim());

    final longitude =
        double.parse(_longitudeController.text.trim());

    Navigator.pop(context, {
      'name': _nameController.text.trim(),
      'type': _selectedType,
      'location': _locationController.text.trim(),
      'capacity': capacity,
      'occupancy': occupancy,
      'latitude': latitude,
      'longitude': longitude,
    });
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.resource != null;
    final hasLocation = _hasValidSelectedLocation;

    return AlertDialog(
      title: Text(
        isEditing ? 'Edit Resource' : 'Add Resource',
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Resource Name',
                  hintText: 'Example: City Relief Shelter',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter resource name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _selectedType,
                decoration: const InputDecoration(
                  labelText: 'Resource Type',
                ),
                items: _resourceTypes.map((type) {
                  return DropdownMenuItem(
                    value: type,
                    child: Text(type),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedType = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _locationController,
                decoration: const InputDecoration(
                  labelText: 'Location / Address',
                  hintText: 'Enter resource address or area',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter location';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 18),

              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _isPickingLocation
                      ? null
                      : _pickLocation,
                  icon: _isPickingLocation
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.map_outlined),
                  label: Text(
                    _isPickingLocation
                        ? 'Opening Map...'
                        : hasLocation
                            ? 'Change Location on Map'
                            : 'Pick Location on Map',
                  ),
                ),
              ),

              const SizedBox(height: 8),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      hasLocation
                          ? Icons.check_circle
                          : Icons.location_off,
                      color: hasLocation
                          ? Colors.green
                          : Colors.orange,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        hasLocation
                            ? 'Location selected successfully'
                            : 'Location not selected. Please choose a location on the map.',
                        style: TextStyle(
                          color: hasLocation
                              ? Colors.green
                              : Colors.orange,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),
              TextFormField(
                controller: _capacityController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Capacity',
                  hintText: 'Example: 100',
                ),
                validator: (value) =>
                    _validateNumber(value, 'Capacity'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _occupancyController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Current Occupancy',
                  hintText: 'Example: 25',
                ),
                validator: (value) =>
                    _validateNumber(value, 'Occupancy'),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _saveResource,
          child: Text(isEditing ? 'Update' : 'Save'),
        ),
      ],
    );
  }
}
