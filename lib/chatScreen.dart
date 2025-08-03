import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController edtxt = TextEditingController();
  final List<Map<String, String>> chatHistory = [];

  final String apiKey = "AIzaSyBUTipPxPMNZW8XO7w3b4q2gwegM1eYkOQ"; // Replace with your actual key

  void getdata() async {
    final url = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=$apiKey',
    );

    // Add current user message to chat history
    String userMessage = edtxt.text.trim();
    if (userMessage.isEmpty) return;

    setState(() {
      chatHistory.add({"role": "user", "text": userMessage});
      edtxt.clear();
    });

    // Format all chat history for API
    List<Map<String, dynamic>> formattedMessages = chatHistory.map((message) {
      return {
        "role": message["role"],
        "parts": [
          {"text": message["text"]}
        ]
      };
    }).toList();

    Map<String, dynamic> bodyParams = {
      "contents": formattedMessages,
    };

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(bodyParams),
    );

    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);
      String botReply = data['candidates'][0]['content']['parts'][0]['text'];

      setState(() {
        chatHistory.add({"role": "model", "text": botReply});
      });
    } else {
      print("API error: ${response.statusCode}");
      print(response.body);
    }
  }

  Widget buildMessage(String role, String text) {
    return Align(
      alignment:
      role == "user" ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        decoration: BoxDecoration(
          color: role == "user" ? Colors.green[100] : Colors.grey[300],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(text),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ai chatBot'),backgroundColor: Colors.greenAccent,),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: chatHistory.length,
              itemBuilder: (context, index) {
                final message = chatHistory[index];
                return buildMessage(message["role"]!, message["text"]!);
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: edtxt,
                    decoration: InputDecoration(
                      hintText: 'Say something...',
                      filled: true,
                      fillColor: Colors.grey[200],
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: getdata,
                  child: const Text("Send"),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
