import 'package:flutter/material.dart';
import 'study_vibes_chat.dart';
import 'chill_heal_chat.dart';
import 'free_flow_chat.dart';
import 'chatroom_suggestion_form.dart';

class ChatroomMain extends StatelessWidget {
  const ChatroomMain({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chatrooms'),
        backgroundColor: Colors.teal,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ✅ Chatroom Guidelines Card (Aligned with screen)
            Card(
              margin: EdgeInsets.zero, // removes extra margin around the card
              color: Colors.teal[50],
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12), // consistent with chat cards
              ),
              child: Padding(
                padding: const EdgeInsets.all(16), // balanced padding
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      '🔒 Chatroom Guidelines',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text('• Be respectful and kind.'),
                    Text('• Avoid hate speech and spam.'),
                    Text('• Don’t share personal information.'),
                    Text('• Use clean and friendly language.'),
                    Text('• Report inappropriate behavior.'),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // ✅ Chatroom Grid
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.9,
                children: [
                  _buildChatCard(
                    context: context,
                    title: 'Study Vibes 📚',
                    imagePath: 'assets/studyroom.jpg',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const StudyVibesChat(),
                        ),
                      );
                    },
                  ),
                  _buildChatCard(
                    context: context,
                    title: 'Chill & Heal 🌸',
                    imagePath: 'assets/chillheal.jpeg',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ChillHealChat(),
                        ),
                      );
                    },
                  ),
                  _buildChatCard(
                    context: context,
                    title: 'Free Flow 💬',
                    imagePath: 'assets/freeflow.png',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const FreeFlowChat(),
                        ),
                      );
                    },
                  ),
                  _buildChatCard(
                    context: context,
                    title: 'Suggest Chatroom 💡',
                    imagePath: 'assets/suggestion.jpg',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ChatroomSuggestionForm(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ✅ Card Builder
  Widget _buildChatCard({
    required BuildContext context,
    required String title,
    required String imagePath,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(12),
                ),
                child: Image.asset(
                  imagePath,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            ListTile(
              title: Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              trailing: const Icon(
                Icons.arrow_forward_ios_rounded,
                color: Colors.teal,
                size: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
