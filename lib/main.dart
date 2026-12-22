import 'package:flutter/material.dart';

void main() => runApp(const MiniChatApp());

// ---------- App and themes ----------
class MiniChatApp extends StatelessWidget {
  const MiniChatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mini Chat',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.teal),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.dark,
      ),
      themeMode: ThemeMode.system, // follows the device setting
      home: const ChatScreen(),
    );
  }
}

// ---------- Data ----------
class Message {
  Message(this.sender, this.english, this.time, {this.telugu});

  final String sender;
  final String english;
  final String? telugu; // null for messages typed by the user
  final TimeOfDay time;
  bool showTelugu = false;

  bool get isMe => sender == 'Me';
  String get text => showTelugu ? telugu! : english;
}

List<Message> sampleMessages() => [
      Message('Ravi', 'Good morning!', const TimeOfDay(hour: 9, minute: 0),
          telugu: 'శుభోదయం!'),
      Message('Me', 'How are you?', const TimeOfDay(hour: 9, minute: 1),
          telugu: 'మీరు ఎలా ఉన్నారు?'),
      Message('Ravi', 'I am fine, thank you.',
          const TimeOfDay(hour: 9, minute: 2),
          telugu: 'నేను బాగున్నాను, ధన్యవాదాలు.'),
      Message('Ravi', 'Are you coming to the meeting?',
          const TimeOfDay(hour: 9, minute: 3),
          telugu: 'మీరు సమావేశానికి వస్తున్నారా?'),
      Message('Me', 'Yes, I will be there at 10.',
          const TimeOfDay(hour: 9, minute: 4),
          telugu: 'అవును, నేను 10 గంటలకు అక్కడ ఉంటాను.'),
    ];

// ---------- Screen (holds the state) ----------
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final List<Message> _messages = sampleMessages();
  final TextEditingController _input = TextEditingController();
  final ScrollController _scroll = ScrollController();

  void _send() {
    final text = _input.text.trim();
    if (text.isEmpty) return; // blocks empty and spaces-only messages

    setState(() {
      _messages.add(Message('Me', text, TimeOfDay.now()));
    });
    _input.clear();

    // The list is reversed, so offset 0 is the newest message.
    _scroll.animateTo(
      0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  void _toggleTranslation(Message message) {
    setState(() => message.showTelugu = !message.showTelugu);
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mini Chat')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: MessageList(
                messages: _messages,
                controller: _scroll,
                onTranslate: _toggleTranslation,
              ),
            ),
            MessageInput(controller: _input, onSend: _send),
          ],
        ),
      ),
    );
  }
}

// ---------- List ----------
class MessageList extends StatelessWidget {
  const MessageList({
    super.key,
    required this.messages,
    required this.controller,
    required this.onTranslate,
  });

  final List<Message> messages;
  final ScrollController controller;
  final void Function(Message) onTranslate;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      controller: controller,
      reverse: true, // starts at the bottom, like a chat app
      padding: const EdgeInsets.all(12),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final message = messages[messages.length - 1 - index];
        return MessageBubble(
          message: message,
          onTranslate: () => onTranslate(message),
        );
      },
    );
  }
}

// ---------- One bubble ----------
class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.message,
    required this.onTranslate,
  });

  final Message message;
  final VoidCallback onTranslate;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Align(
      alignment: message.isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 300),
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: message.isMe
              ? colors.primaryContainer
              : colors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: message.isMe
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            Text(message.sender,
                style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(message.text),
            Text(message.time.format(context),
                style: Theme.of(context).textTheme.labelSmall),
            TextButton(
              // A null onPressed disables the button: no Telugu data.
              onPressed: message.telugu == null ? null : onTranslate,
              child: const Text('Translate'),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------- Text box and Send button ----------
class MessageInput extends StatelessWidget {
  const MessageInput({
    super.key,
    required this.controller,
    required this.onSend,
  });

  final TextEditingController controller;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              textInputAction: TextInputAction.send,
              onEditingComplete: onSend, // Enter sends and keeps focus
              decoration: const InputDecoration(
                hintText: 'Type a message',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(onPressed: onSend, child: const Text('Send')),
        ],
      ),
    );
  }
}