
import 'package:flutter/material.dart';

void main() {
  runApp(const MiniChatApp());
}

// Message data model
class ChatMessage {
  final String sender;
  final String english;
  final String telugu;
  final String time;
  bool showTelugu;

  ChatMessage({
    required this.sender,
    required this.english,
    required this.telugu,
    required this.time,
    this.showTelugu = false,
  });

  bool get isMe => sender == 'Me';
}

// Main application
class MiniChatApp extends StatelessWidget {
  const MiniChatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mini Chat',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: ThemeMode.system,
      home: const ChatScreen(),
    );
  }
}

// Chat screen
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController messageController =
      TextEditingController();

  final ScrollController scrollController =
      ScrollController();

  bool isDarkMode = false;

  final List<ChatMessage> messages = [
    ChatMessage(
      sender: 'Ravi',
      english: 'Good morning!',
      telugu: 'శుభోదయం!',
      time: '09:00 AM',
    ),
    ChatMessage(
      sender: 'Me',
      english: 'How are you?',
      telugu: 'మీరు ఎలా ఉన్నారు?',
      time: '09:01 AM',
    ),
    ChatMessage(
      sender: 'Ravi',
      english: 'I am fine, thank you.',
      telugu: 'నేను బాగున్నాను, ధన్యవాదాలు.',
      time: '09:02 AM',
    ),
    ChatMessage(
      sender: 'Ravi',
      english: 'Are you coming to the meeting?',
      telugu: 'మీరు సమావేశానికి వస్తున్నారా?',
      time: '09:03 AM',
    ),
    ChatMessage(
      sender: 'Me',
      english: 'Yes, I will be there at 10.',
      telugu: 'అవును, నేను 10 గంటలకు అక్కడ ఉంటాను.',
      time: '09:04 AM',
    ),
  ];

  // Send message
  void sendMessage() {
    String text = messageController.text.trim();

    if (text.isEmpty) {
      return;
    }

    String currentTime =
        TimeOfDay.now().format(context);

    setState(() {
      messages.add(
        ChatMessage(
          sender: 'Me',
          english: text,
          telugu: '',
          time: currentTime,
        ),
      );

      messageController.clear();
    });

    // Scroll to newest message
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // Switch language
  void translateMessage(ChatMessage message) {
    if (message.telugu.isEmpty) return;

    setState(() {
      message.showTelugu = !message.showTelugu;
    });
  }

  // Toggle dark theme
  void toggleTheme() {
    setState(() {
      isDarkMode = !isDarkMode;
    });
  }

  @override
  void dispose() {
    messageController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: isDarkMode
          ? ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: Colors.blue,
                brightness: Brightness.dark,
              ),
              useMaterial3: true,
            )
          : ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: Colors.blue,
                brightness: Brightness.light,
              ),
              useMaterial3: true,
            ),
      child: Builder(
        builder: (context) {
          return Scaffold(
            appBar: AppBar(
              title: const Text(
                'Mini Chat',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              centerTitle: true,
              actions: [
                IconButton(
                  onPressed: toggleTheme,
                  icon: Icon(
                    isDarkMode
                        ? Icons.light_mode
                        : Icons.dark_mode,
                  ),
                  tooltip: 'Toggle theme',
                ),
              ],
            ),
            body: Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    controller: scrollController,
                    padding: const EdgeInsets.all(12),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      return ChatBubble(
                        message: messages[index],
                        onTranslate: () {
                          translateMessage(messages[index]);
                        },
                      );
                    },
                  ),
                ),

                MessageInput(
                  controller: messageController,
                  onSend: sendMessage,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// Individual chat bubble widget
class ChatBubble extends StatelessWidget {
  final ChatMessage message;
  final VoidCallback onTranslate;

  const ChatBubble({
    super.key,
    required this.message,
    required this.onTranslate,
  });

  @override
  Widget build(BuildContext context) {
    final bool isMe = message.isMe;

    final Color bubbleColor = isMe
        ? Colors.blue
        : Theme.of(context).colorScheme.surfaceContainerHighest;

    final Color textColor = isMe
        ? Colors.white
        : Theme.of(context).colorScheme.onSurface;

    return Align(
      alignment:
          isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 300),
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: bubbleColor,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message.sender,
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 5),

            Text(
              message.showTelugu
                  ? message.telugu
                  : message.english,
              style: TextStyle(
                color: textColor,
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 5),

            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  message.time,
                  style: TextStyle(
                    color: textColor.withValues(alpha: 0.75),
                    fontSize: 11,
                  ),
                ),

                if (message.telugu.isNotEmpty) ...[
                  const SizedBox(width: 10),
                  TextButton(
                    onPressed: onTranslate,
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      tapTargetSize:
                          MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      message.showTelugu
                          ? 'English'
                          : 'Translate',
                      style: TextStyle(
                        color: textColor,
                        fontSize: 12,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// Message input widget
class MessageInput extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSend;

  const MessageInput({
    super.key,
    required this.controller,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => onSend(),
                decoration: InputDecoration(
                  hintText: 'Type a message...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                ),
              ),
            ),

            const SizedBox(width: 8),

            IconButton.filled(
              onPressed: onSend,
              icon: const Icon(Icons.send),
              tooltip: 'Send message',
            ),
          ],
        ),
      ),
    );
  }
}
