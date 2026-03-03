import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChatroomSuggestionForm extends StatefulWidget {
  const ChatroomSuggestionForm({super.key});

  @override
  State<ChatroomSuggestionForm> createState() => _ChatroomSuggestionFormState();
}

class _ChatroomSuggestionFormState extends State<ChatroomSuggestionForm> {
  final TextEditingController _suggestionController = TextEditingController();

  void _submitSuggestion() async {
    final suggestion = _suggestionController.text.trim();
    final user = FirebaseAuth.instance.currentUser;

    if (suggestion.isNotEmpty && user != null) {
      try {
        await FirebaseFirestore.instance.collection('chatroom_suggestions').add({
          'suggestion': suggestion,
          'timestamp': FieldValue.serverTimestamp(),
          'uid': user.uid,
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Thanks for your suggestion!')),
        );

        _suggestionController.clear();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error submitting suggestion: $e')),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login and enter a suggestion.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Suggest a Chatroom')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Have an idea for a new chatroom? Share it!",
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _suggestionController,
              decoration: const InputDecoration(
                labelText: 'Your suggestion',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            Center(
              child: ElevatedButton(
                onPressed: _submitSuggestion,
                child: const Text("Submit"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
