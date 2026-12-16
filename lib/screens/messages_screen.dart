import 'package:material_ui/material_ui.dart';
import '../data/demo_data.dart';
import '../models/models.dart';
import '../theme/app_palette.dart';
import '../widgets/screen_header.dart';

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final chats = DemoData.conversations;

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(12, 12, 20, 24),
          children: [
            ScreenHeader(
              title: 'Messages',
              subtitle: 'Peer-to-peer, no internet needed (demo)',
              icon: Icons.forum_rounded,
              color: Palette.purple,
              onBack: () => Navigator.pop(context),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 8, top: 18),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: p.card(),
                child: Row(
                  children: [
                    const Icon(Icons.wifi_tethering_rounded,
                        color: Palette.purple),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${chats.length} nearby devices',
                              style: TextStyle(
                                  color: p.heading,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13)),
                          const SizedBox(height: 3),
                          Text('Wi-Fi Direct and Bluetooth (simulated)',
                              style:
                                  TextStyle(color: p.muted, fontSize: 10)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            for (final c in chats)
              Padding(
                padding: const EdgeInsets.only(left: 8, bottom: 10),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => ChatScreen(chat: c)),
                    );
                    if (mounted) setState(() {});
                  },
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: p.card(radius: 18),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: c.color.withValues(alpha: 0.18),
                          child: Icon(c.icon, color: c.color),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(c.name,
                                  style: TextStyle(
                                      color: p.heading,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13)),
                              const SizedBox(height: 3),
                              Text(c.lastMessage,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                      color: p.muted, fontSize: 11)),
                              const SizedBox(height: 3),
                              Text(c.subtitle,
                                  style: const TextStyle(
                                      color: Palette.teal, fontSize: 9)),
                            ],
                          ),
                        ),
                        Column(
                          children: [
                            Text(c.lastTime,
                                style:
                                    TextStyle(color: p.muted, fontSize: 9)),
                            const SizedBox(height: 6),
                            if (c.unread > 0)
                              CircleAvatar(
                                radius: 9,
                                backgroundColor: Palette.teal,
                                child: Text('${c.unread}',
                                    style: const TextStyle(
                                        color: Colors.white, fontSize: 10)),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class ChatScreen extends StatefulWidget {
  final Conversation chat;
  const ChatScreen({super.key, required this.chat});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _controller = TextEditingController();
  final _scroll = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _scrollDown() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut);
      }
    });
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() => widget.chat.messages
        .add(ChatMessage(text: text, fromMe: true, time: timeNow())));
    _controller.clear();
    _scrollDown();

    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    setState(() => widget.chat.messages.add(ChatMessage(
        text: 'Message received. Stay safe.', fromMe: false, time: timeNow())));
    _scrollDown();
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final chat = widget.chat;

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 20, 8),
              child: ScreenHeader(
                title: chat.name,
                subtitle: chat.subtitle,
                icon: chat.icon,
                color: chat.color,
                onBack: () => Navigator.pop(context),
              ),
            ),
            Divider(color: p.border, height: 1),
            Expanded(
              child: ListView.builder(
                controller: _scroll,
                padding: const EdgeInsets.all(20),
                itemCount: chat.messages.length,
                itemBuilder: (context, i) {
                  final m = chat.messages[i];
                  return Align(
                    alignment: m.fromMe
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      constraints: const BoxConstraints(maxWidth: 300),
                      decoration: BoxDecoration(
                        color: m.fromMe ? Palette.teal : p.cardColor,
                        borderRadius: BorderRadius.circular(14),
                        border:
                            m.fromMe ? null : Border.all(color: p.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(m.text,
                              style: TextStyle(
                                  color: m.fromMe
                                      ? Colors.white
                                      : p.heading,
                                  fontSize: 12.5)),
                          const SizedBox(height: 4),
                          Text(m.time,
                              style: TextStyle(
                                  color: m.fromMe
                                      ? Colors.white70
                                      : p.muted,
                                  fontSize: 9)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      onSubmitted: (_) => _send(),
                      style: TextStyle(color: p.heading, fontSize: 13),
                      decoration: InputDecoration(
                        hintText: 'Type a message',
                        hintStyle: TextStyle(color: p.muted, fontSize: 13),
                        filled: true,
                        fillColor: p.cardColor,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide(color: p.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide(color: p.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: const BorderSide(color: Palette.teal),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  CircleAvatar(
                    backgroundColor: Palette.teal,
                    child: IconButton(
                      onPressed: _send,
                      icon: const Icon(Icons.send_rounded,
                          color: Colors.white, size: 20),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
