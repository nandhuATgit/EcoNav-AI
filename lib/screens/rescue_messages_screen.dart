
import 'package:material_ui/material_ui.dart';
import '../database/database_helper.dart';

class RescueMessagesScreen extends StatefulWidget {
  final Map<String, dynamic> user;

  const RescueMessagesScreen({
    super.key,
    required this.user,
  });

  @override
  State<RescueMessagesScreen> createState() =>
      _RescueMessagesScreenState();
}

class _RescueMessagesScreenState
    extends State<RescueMessagesScreen> {
  final DatabaseHelper _db = DatabaseHelper.instance;
  final TextEditingController _messageController =
      TextEditingController();

  List<Map<String, dynamic>> _members = [];
  List<Map<String, dynamic>> _messages = [];

  String? _selectedReceiverId;
  bool _isLoading = true;
  bool _isSending = false;

  String get _myMemberId =>
      widget.user['member_id'].toString();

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
      final users = await _db.getAllRegisteredUsers();

      final approvedMembers = users.where((user) {
        return user['registration_status'] == 'approved' &&
            user['is_active'] == 1 &&
            user['member_id'].toString() != _myMemberId;
      }).toList();

      String? receiver = _selectedReceiverId;

      if (receiver == null ||
          !approvedMembers.any(
            (member) => member['member_id'].toString() == receiver,
          )) {
        receiver = approvedMembers.isNotEmpty
            ? approvedMembers.first['member_id'].toString()
            : null;
      }

      List<Map<String, dynamic>> messages = [];

      if (receiver != null) {
        messages = await _db.getMessagesBetweenMembers(
          memberId1: _myMemberId,
          memberId2: receiver,
        );
      }

      if (!mounted) return;

      setState(() {
        _members = approvedMembers;
        _selectedReceiverId = receiver;
        _messages = messages;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading messages: $e')),
      );
    }
  }

  Future<void> _selectReceiver(String receiverId) async {
    setState(() {
      _selectedReceiverId = receiverId;
      _isLoading = true;
    });

    try {
      final messages = await _db.getMessagesBetweenMembers(
        memberId1: _myMemberId,
        memberId2: receiverId,
      );

      if (!mounted) return;

      setState(() {
        _messages = messages;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading conversation: $e')),
      );
    }
  }

  Future<void> _sendMessage() async {
    final message = _messageController.text.trim();

    if (message.isEmpty || _selectedReceiverId == null) {
      return;
    }

    setState(() {
      _isSending = true;
    });

    try {
      await _db.sendMessage(
        senderId: _myMemberId,
        receiverId: _selectedReceiverId!,
        message: message,
      );

      _messageController.clear();

      await _selectReceiver(_selectedReceiverId!);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to send message: $e')),
      );
    }

    if (mounted) {
      setState(() {
        _isSending = false;
      });
    }
  }

  String _formatTime(dynamic value) {
    final date = DateTime.tryParse(value.toString());

    if (date == null) return '';

    final localDate = date.toLocal();

    final hour = localDate.hour % 12 == 0
        ? 12
        : localDate.hour % 12;

    final minute = localDate.minute.toString().padLeft(2, '0');
    final period = localDate.hour >= 12 ? 'PM' : 'AM';

    return '$hour:$minute $period';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rescue Team Messages'),
        actions: [
          IconButton(
            onPressed: _loadData,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Select Rescue Member',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 10),

                if (_members.isEmpty)
                  const Text(
                    'No other approved rescue members available.',
                  )
                else
                  DropdownButtonFormField<String>(
                    initialValue: _selectedReceiverId,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.person),
                    ),
                    items: _members.map((member) {
                      final id = member['member_id'].toString();
                      final name =
                          member['full_name']?.toString() ?? id;

                      return DropdownMenuItem<String>(
                        value: id,
                        child: Text('$name ($id)'),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        _selectReceiver(value);
                      }
                    },
                  ),
              ],
            ),
          ),

          const Divider(height: 1),

          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : _selectedReceiverId == null
                    ? const Center(
                        child: Text(
                          'No rescue members available to message.',
                        ),
                      )
                    : _messages.isEmpty
                        ? const Center(
                            child: Text(
                              'No messages yet. Start a conversation!',
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: _messages.length,
                            itemBuilder: (context, index) {
                              final message = _messages[index];

                              final isMine =
                                  message['sender_id'].toString() ==
                                      _myMemberId;

                              return Align(
                                alignment: isMine
                                    ? Alignment.centerRight
                                    : Alignment.centerLeft,
                                child: Container(
                                  constraints: BoxConstraints(
                                    maxWidth:
                                        MediaQuery.of(context).size.width *
                                            0.75,
                                  ),
                                  margin: const EdgeInsets.only(
                                    bottom: 12,
                                  ),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: isMine
                                        ? Colors.blue.shade100
                                        : Colors.grey.shade200,
                                    borderRadius:
                                        BorderRadius.circular(14),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.end,
                                    children: [
                                      Align(
                                        alignment: Alignment.centerLeft,
                                        child: Text(
                                          message['message'].toString(),
                                          style: const TextStyle(
                                            fontSize: 15,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 5),
                                      Text(
                                        _formatTime(message['sent_at']),
                                        style: const TextStyle(
                                          fontSize: 10,
                                          color: Colors.black54,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
          ),

          const Divider(height: 1),

          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    enabled: _selectedReceiverId != null &&
                        !_isSending,
                    minLines: 1,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: 'Type a message...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: _isSending ||
                          _selectedReceiverId == null
                      ? null
                      : _sendMessage,
                  icon: const Icon(Icons.send),
                  color: Colors.blue,
                  iconSize: 28,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
