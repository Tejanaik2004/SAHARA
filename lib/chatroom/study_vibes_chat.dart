// File: lib/chatroom/study_vibes_chat.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'abusive_words_filters.dart';
import 'messege_bubble.dart';

class StudyVibesChat extends StatefulWidget {
  const StudyVibesChat({super.key});

  @override
  State<StudyVibesChat> createState() => _StudyVibesChatState();
}

class _StudyVibesChatState extends State<StudyVibesChat> {
  final _controller = TextEditingController();
  final _auth = FirebaseAuth.instance;

  void _sendMessage() async {
    final user = _auth.currentUser;
    final messageText = _controller.text.trim();

    if (messageText.isEmpty) return;

    if (AbusiveWordsFilter.containsAbusiveWords(messageText)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Your message contains inappropriate words.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    await FirebaseFirestore.instance.collection('study_vibes_chat').add({
      'text': messageText,
      'sender': user?.email ?? 'Anonymous',
      'timestamp': Timestamp.now(),
    });

    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Study Vibes Chat'),
        backgroundColor: Colors.teal,
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('study_vibes_chat')
                  .orderBy('timestamp', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final messages = snapshot.data!.docs;
                return ListView.builder(
                  reverse: true,
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final msg = messages[index];
                    final currentUser = _auth.currentUser?.email;
                    final isMe = currentUser == msg['sender'];
                    final text = AbusiveWordsFilter.censorAbusiveWords(msg['text']);
                    return MessageBubble(
                      sender: msg['sender'],
                      text: text,
                      isMe: isMe,
                    );
                  },
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            color: Colors.grey[200],
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Enter your message...',
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send, color: Colors.teal),
                  onPressed: _sendMessage,
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}
