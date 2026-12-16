
import 'package:material_ui/material_ui.dart';

import '../services/offline_search_service.dart';

class OfflineSearchTestScreen extends StatefulWidget {
  const OfflineSearchTestScreen({super.key});

  @override
  State<OfflineSearchTestScreen> createState() =>
      _OfflineSearchTestScreenState();
}

class _OfflineSearchTestScreenState
    extends State<OfflineSearchTestScreen> {
  final TextEditingController _controller =
      TextEditingController();

  List<Map<String, Object?>> _results = [];

  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initializeDatabase();
  }

  Future<void> _initializeDatabase() async {
    try {
      await OfflineSearchService.instance.initialize();

      if (!mounted) return;

      setState(() {
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  void _search(String value) {
    if (_loading || _error != null) return;

    try {
      final results =
          OfflineSearchService.instance.search(value);

      setState(() {
        _results = results;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Offline Search Test'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              onChanged: _search,
              decoration: const InputDecoration(
                hintText: 'Search Kerala places...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            if (_loading)
              const CircularProgressIndicator(),

            if (_error != null)
              Text(
                _error!,
                style: const TextStyle(color: Colors.red),
              ),

            if (!_loading && _error == null)
              Expanded(
                child: _results.isEmpty
                    ? const Center(
                        child: Text('No results found'),
                      )
                    : ListView.builder(
                        itemCount: _results.length,
                        itemBuilder: (context, index) {
                          final place = _results[index];

                          return ListTile(
                            leading: const Icon(
                              Icons.location_on,
                            ),
                            title: Text(
                              (place['name'] ?? 'Unnamed place')
                                  .toString(),
                            ),
                            subtitle: Text(
                              [
                                place['category'],
                                place['district'],
                              ]
                                  .where((v) =>
                                      v != null &&
                                      v.toString().isNotEmpty)
                                  .join(' • '),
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
