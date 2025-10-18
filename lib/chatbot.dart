import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({Key? key}) : super(key: key);

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  TextEditingController messagecontroller = TextEditingController();
  List<Map<String, String>> messagelist = [];
  bool isButtonEnabled = false;

@override
void initState() {
  super.initState();
  messagecontroller.addListener(() {
    setState(() {
      isButtonEnabled = messagecontroller.text.trim().isNotEmpty;
    });
  });
}

  Future<void> sendMessage(String userMessage) async { 
    setState(() {
      messagelist.add({'role': 'user', 'text': userMessage});
    });
    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1/models/gemini-2.0-flash:generateContent?key=AIzaSyChnx4rzLlxZdaQnyrwbWpMWpgr_HfKJ0Y',
    );
    final headers = {'Content-Type': 'application/json'};
    final body = jsonEncode({
      'contents': [
        {
          'parts': [
            {'text': userMessage},
            ],
        },
      ],
    });
    try {
      final response = await http.post(uri, headers: headers, body: body);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final botReply = data['candidates'][0]['content']['parts'][0]['text'];
        setState(() {
          messagelist.add({'role': 'bot', 'text': botReply});
        });
      } else {
        setState(() {
          messagelist.add({
            'role': 'bot',
            'text': 'Something went wrong. Please try again later.',
          });
        });
      }
    } catch (e) {
      setState(() {
        messagelist.add({'role': 'bot', 'text': 'Error: $e'});
      });
    } finally {
      setState(() {
        messagecontroller.clear();
      });
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
    
      backgroundColor: Colors.white,
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
          
              padding: const EdgeInsets.symmetric(vertical: 10),
              itemCount: messagelist.length,
              itemBuilder:
                  (context, index) =>
                    _buildMessage(messagelist.toList()[index]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: messagecontroller,
                      decoration: InputDecoration(
                        hintText: "Type your question...",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(25),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: Colors.grey.shade100,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 14,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
IconButton(
  onPressed: isButtonEnabled
      ? () => sendMessage(messagecontroller.text.trim())
      : null,
  icon: const Icon(Icons.send, color: Colors.green),
),

                ],
              
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessage(Map<String, String> message) {
    bool isUser = message['role'] == 'user';
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
        padding: const EdgeInsets.all(14),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          color: isUser ? const Color(0xFF34C759) : Colors.grey[200],
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(
          message['text'] ?? '',
          style: TextStyle(
            color: isUser ? Colors.white : Colors.black87,
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}