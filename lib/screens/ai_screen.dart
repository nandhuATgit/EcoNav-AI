import 'package:material_ui/material_ui.dart';
import '../data/demo_data.dart';
import '../models/models.dart';
import '../theme/app_palette.dart';
import '../widgets/screen_header.dart';

class AiScreen extends StatefulWidget {
  const AiScreen({super.key});

  @override
  State<AiScreen> createState() => _AiScreenState();
}

class _AiScreenState extends State<AiScreen> {
  final _controller = TextEditingController();
  final _scroll = ScrollController();
  bool _typing = false;

  final List<ChatMessage> _messages = [
    ChatMessage(
      text: 'Hello! I am your emergency assistant. Ask me what to do in a '
          'flood, earthquake, fire or medical emergency.',
      fromMe: false,
      time: timeNow(),
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _scrollDown() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _send(String text) async {
    final question = text.trim();
    if (question.isEmpty || _typing) return;

    setState(() {
      _messages.add(
          ChatMessage(text: question, fromMe: true, time: timeNow()));
      _typing = true;
    });
    _controller.clear();
    _scrollDown();

    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;

    setState(() {
      _messages.add(ChatMessage(
          text: DemoData.aiReply(question), fromMe: false, time: timeNow()));
      _typing = false;
    });
    _scrollDown();
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
              child: ScreenHeader(
                title: 'AI Assistant',
                subtitle: 'Offline emergency guidance (demo)',
                icon: Icons.smart_toy_rounded,
                color: const Color(0xFF60A5FA),
              ),
            ),
            SizedBox(
              height: 38,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                scrollDirection: Axis.horizontal,
                itemCount: DemoData.suggestions.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final s = DemoData.suggestions[i];
                  return InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => _send(s),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 13),
                      alignment: Alignment.center,
                      decoration: p.card(radius: 20),
                      child: Text(s,
                          style: TextStyle(
                              color: Palette.teal,
                              fontSize: 11,
                              fontWeight: FontWeight.w600)),
                    ),
                  );
                },
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: _scroll,
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                itemCount: _messages.length + (_typing ? 1 : 0),
                itemBuilder: (context, i) {
                  if (i == _messages.length) return _typingBubble(p);
                  return _bubble(p, _messages[i]);
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      style: TextStyle(color: p.heading, fontSize: 13),
                      textInputAction: TextInputAction.send,
                      onSubmitted: _send,
                      decoration: InputDecoration(
                        hintText: 'Ask about an emergency...',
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
                      onPressed: () => _send(_controller.text),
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

  Widget _bubble(Palette p, ChatMessage m) {
    final mine = m.fromMe;
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(13),
        constraints: const BoxConstraints(maxWidth: 320),
        decoration: BoxDecoration(
          color: mine ? Palette.teal : p.cardColor,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(mine ? 16 : 4),
            bottomRight: Radius.circular(mine ? 4 : 16),
          ),
          border: mine ? null : Border.all(color: p.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              m.text,
              style: TextStyle(
                color: mine ? Colors.white : p.heading,
                fontSize: 12.5,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 5),
            Text(m.time,
                style: TextStyle(
                    color: mine ? Colors.white70 : p.muted, fontSize: 9)),
          ],
        ),
      ),
    );
  }

  Widget _typingBubble(Palette p) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: p.card(radius: 16),
        child: Text('Assistant is typing...',
            style: TextStyle(color: p.muted, fontSize: 11)),
      ),
    );
  }
}
