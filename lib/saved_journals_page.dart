import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SavedJournalsPage extends StatelessWidget {
  const SavedJournalsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final String? uid = FirebaseAuth.instance.currentUser?.uid;
    print('SavedJournalsPage: current uid = $uid');

    if (uid == null) {
      return const Scaffold(body: Center(child: Text('Please log in')));
    }

    final query = FirebaseFirestore.instance
      .collection('journals')
      .where('uid', isEqualTo: uid); // remove .orderBy(...) for now

    return Scaffold(
      appBar: AppBar(title: const Text('Saved Journals')),
      body: StreamBuilder<QuerySnapshot>(
        stream: query.snapshots(),
        builder: (ctx, snap) {
          if (snap.hasError) {
            return Center(child: Text('Error: ${snap.error}'));
          }
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snap.data?.docs ?? [];
          print('Loaded ${docs.length} journal(s)');

          if (docs.isEmpty) {
            return const Center(child: Text('No entries yet'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (ctx, i) {
              final data = docs[i].data() as Map<String, dynamic>;
              final ts = (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now();
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  title: Text(data['text'] ?? ''),
                  subtitle: Text('${ts.toLocal()}'),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
